import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../data/db/app_database.dart';
import '../../data/db/database_provider.dart';
import '../core_providers.dart';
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
  }) : _documentsDirectory =
           documentsDirectory ?? getApplicationDocumentsDirectory;

  final AppDatabase _db;
  final SettingsStore _settings;

  /// Injectable so tests can point this at a temp directory instead of
  /// going through the real `path_provider` platform channel.
  final Future<Directory> Function() _documentsDirectory;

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

  Future<void> deleteBackup(File file) => file.delete();

  Future<void> stageRestore(File backup) async {
    final dir = await _documentsDirectory();
    await backup.copy(p.join(dir.path, _pendingRestoreFileName));
  }

  Future<void> _pruneOldBackups() async {
    final files = await listBackups();
    for (final file in files.skip(_maxBackups)) {
      await file.delete();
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
