import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../data/db/app_database.dart';
import '../../data/db/database_provider.dart';
import '../core_providers.dart';
import '../storage/attachments_directory.dart';
import '../storage/settings_store.dart';

const _dbFileName = 'embervault.sqlite';
const _pendingRestoreFileName = 'pending_restore.sqlite';
const _lastBackupSettingsKey = 'backup.lastAt';
const _maxBackups = 10;

/// Whole-database file backups — simpler and more robust than a logical
/// per-table export (see `CampaignPortabilityService` for that), since a
/// raw file copy can't get a schema or a foreign key wrong. One backup is
/// everything: every campaign, homebrew content, settings-independent data.
///
/// Restoring doesn't happen live: swapping the database file out from under
/// an open Drift connection risks corruption or a stale file handle,
/// especially on Windows (see ARCHITECTURE.md). Instead, `stageRestore`
/// stages the chosen backup and the app must be restarted — see
/// `applyPendingRestoreIfAny`, which runs in `main()` before the database is
/// ever opened.
class BackupService {
  BackupService(
    this._db,
    this._settings, {
    Future<Directory> Function()? documentsDirectory,
    Future<Directory> Function()? attachmentsDirectory,
  }) : _documentsDirectory =
           documentsDirectory ?? getApplicationDocumentsDirectory,
       _attachmentsDirectory =
           attachmentsDirectory ?? defaultAttachmentsDirectory;

  final AppDatabase _db;
  final SettingsStore _settings;

  /// Injectable so tests can point this at a temp directory instead of
  /// going through the real `path_provider` platform channel.
  final Future<Directory> Function() _documentsDirectory;
  final Future<Directory> Function() _attachmentsDirectory;

  Future<void> maybeBackupOnLaunch() async {
    final lastAtRaw = _settings.get<String>(_lastBackupSettingsKey);
    final lastAt = lastAtRaw == null ? null : DateTime.tryParse(lastAtRaw);
    final now = DateTime.now();
    if (lastAt != null && _isSameDay(lastAt, now)) return;
    await backupNow();
  }

  Future<File> backupNow() async {
    // Flush any WAL frames into the main file first, so the copy is a
    // complete, self-contained snapshot rather than missing not-yet
    // checkpointed writes.
    await _db.customStatement('PRAGMA wal_checkpoint(FULL);');

    final dbFile = File(await _dbPath());
    final backupsDir = await _backupsDir();
    await backupsDir.create(recursive: true);
    final timestamp = DateFormat('yyyyMMdd-HHmmss').format(DateTime.now());
    final backupFile = File(
      p.join(backupsDir.path, 'embervault-$timestamp.sqlite'),
    );
    await dbFile.copy(backupFile.path);
    await _mirrorAttachments(backupFile);

    await _settings.set(
      _lastBackupSettingsKey,
      DateTime.now().toIso8601String(),
    );
    await _pruneOldBackups();
    return backupFile;
  }

  Future<List<File>> listBackups() async {
    final dir = await _backupsDir();
    if (!await dir.exists()) return const [];
    final entries = await dir.list().toList();
    final files =
        entries
            .whereType<File>()
            .where((f) => f.path.endsWith('.sqlite'))
            .toList()
          // Filenames are `embervault-yyyyMMdd-HHmmss.sqlite` — sortable as
          // strings, newest first.
          ..sort((a, b) => b.path.compareTo(a.path));
    return files;
  }

  Future<void> deleteBackup(File file) async {
    await file.delete();
    await _deleteManifest(file);
    await _pruneMirror();
  }

  Future<void> stageRestore(File backup) async {
    // Images first and additive: a missing mirror file must not block the
    // database restore, and putting files back is harmless if it is cancelled.
    await _restoreAttachments(backup);
    final dir = await _documentsDirectory();
    await backup.copy(p.join(dir.path, _pendingRestoreFileName));
  }

  Future<void> _pruneOldBackups() async {
    final files = await listBackups();
    for (final file in files.skip(_maxBackups)) {
      await file.delete();
      await _deleteManifest(file);
    }
    await _pruneMirror();
  }

  // Images are immutable per id (a replaced image gets a new id), so every
  // backup shares one mirror and lists, in a manifest, the files it needs.
  Future<Directory> _mirrorDir() async =>
      Directory(p.join((await _backupsDir()).path, 'attachments'));

  File _manifestOf(File backup) =>
      File('${p.withoutExtension(backup.path)}.attachments.txt');

  /// Manifest names come from a file the user can edit: plain file names only.
  Future<List<String>> _readManifest(File backup) async {
    final manifest = _manifestOf(backup);
    if (!await manifest.exists()) return const [];
    return [
      for (final line in await manifest.readAsLines())
        if (line.isNotEmpty && p.basename(line) == line && line != '..') line,
    ];
  }

  Future<void> _deleteManifest(File backup) async {
    final manifest = _manifestOf(backup);
    if (await manifest.exists()) await manifest.delete();
  }

  Future<void> _mirrorAttachments(File backup) async {
    final live = await _attachmentsDirectory();
    final names = <String>[];
    if (await live.exists()) {
      final mirror = await _mirrorDir();
      await mirror.create(recursive: true);
      await for (final entry in live.list()) {
        if (entry is! File) continue;
        final name = p.basename(entry.path);
        try {
          await _copyIfDifferent(entry, File(p.join(mirror.path, name)));
        } on FileSystemException {
          if (await entry.exists()) rethrow;
          continue; // deleted while the backup was running
        }
        names.add(name);
      }
    }
    await _manifestOf(backup).writeAsString(names.join('\n'), flush: true);
  }

  Future<void> _restoreAttachments(File backup) async {
    final names = await _readManifest(backup);
    if (names.isEmpty) return;
    final mirror = await _mirrorDir();
    final live = await _attachmentsDirectory();
    await live.create(recursive: true);
    for (final name in names) {
      final source = File(p.join(mirror.path, name));
      if (await source.exists()) {
        await _copyIfDifferent(source, File(p.join(live.path, name)));
      }
    }
  }

  Future<void> _copyIfDifferent(File source, File target) async {
    if (!await target.exists() ||
        await target.length() != await source.length()) {
      await source.copy(target.path);
    }
  }

  /// Drops mirror files no remaining backup lists. Best effort: a failure here
  /// loses nothing and the next backup retries.
  Future<void> _pruneMirror() async {
    try {
      final mirror = await _mirrorDir();
      if (!await mirror.exists()) return;
      final needed = <String>{};
      for (final backup in await listBackups()) {
        needed.addAll(await _readManifest(backup));
      }
      await for (final entry in mirror.list()) {
        if (entry is File && !needed.contains(p.basename(entry.path))) {
          await entry.delete();
        }
      }
    } on FileSystemException {
      return;
    }
  }

  Future<String> _dbPath() async {
    final dir = await _documentsDirectory();
    return p.join(dir.path, _dbFileName);
  }

  Future<Directory> _backupsDir() async {
    final dir = await _documentsDirectory();
    return Directory(p.join(dir.path, 'backups'));
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupService(
    ref.watch(appDatabaseProvider),
    ref.watch(localSettingsStoreProvider),
  );
});

/// Runs before the database is opened — if a restore was staged last
/// session, replace the live database file with it now, while nothing has
/// a connection open on it.
Future<void> applyPendingRestoreIfAny({
  Future<Directory> Function() documentsDirectory =
      getApplicationDocumentsDirectory,
}) async {
  final dir = await documentsDirectory();
  final pending = File(p.join(dir.path, _pendingRestoreFileName));
  if (!await pending.exists()) return;

  final dbFile = File(p.join(dir.path, _dbFileName));
  await pending.copy(dbFile.path);
  await pending.delete();

  // Drop any leftover WAL/SHM files from the previous session — otherwise
  // SQLite would replay them against the just-restored file.
  for (final suffix in ['-wal', '-shm']) {
    final sideFile = File('${dbFile.path}$suffix');
    if (await sideFile.exists()) await sideFile.delete();
  }
}
