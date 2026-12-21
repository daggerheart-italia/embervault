import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:embervault/core/backup/backup_service.dart';
import 'package:embervault/data/db/app_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../../test_utils/fake_local_settings_store.dart';

void main() {
  late Directory tempDir;
  late Directory live; // stands in for the managed attachments directory
  late AppDatabase db;
  late BackupService backups;
  late FakeLocalSettingsStore settings;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('embervault_backup_test');
    final dbFile = File(p.join(tempDir.path, 'embervault.sqlite'));
    db = AppDatabase(NativeDatabase(dbFile));
    settings = FakeLocalSettingsStore();
    live = Directory(p.join(tempDir.path, 'live_attachments'));
    backups = BackupService(
      db,
      settings,
      documentsDirectory: () async => tempDir,
      attachmentsDirectory: () async => live,
    );
  });

  tearDown(() async {
    await db.close();
    await tempDir.delete(recursive: true);
  });

  test('backupNow copies the live database file into backups/', () async {
    final backupFile = await backups.backupNow();

    expect(await backupFile.exists(), isTrue);
    expect(p.dirname(backupFile.path), p.join(tempDir.path, 'backups'));
    expect(await backupFile.length(), greaterThan(0));
  });

  test('listBackups returns newest first', () async {
    final first = await backups.backupNow();
    await Future<void>.delayed(const Duration(seconds: 1));
    final second = await backups.backupNow();

    final list = await backups.listBackups();

    expect(list.map((f) => f.path).toList(), [second.path, first.path]);
  });

  test('deleteBackup removes the file', () async {
    final backupFile = await backups.backupNow();

    await backups.deleteBackup(backupFile);

    expect(await backupFile.exists(), isFalse);
    expect(await backups.listBackups(), isEmpty);
  });

  test('maybeBackupOnLaunch only backs up once per day', () async {
    await backups.maybeBackupOnLaunch();
    expect(await backups.listBackups(), hasLength(1));

    await backups.maybeBackupOnLaunch();
    expect(
      await backups.listBackups(),
      hasLength(1),
      reason: 'a second call the same day should be a no-op',
    );
  });

  test(
    'stageRestore then applyPendingRestoreIfAny replaces the live file',
    () async {
      // Seed the "live" database with something identifiable, then back it up.
      await db
          .into(db.campaigns)
          .insert(
            CampaignsCompanion.insert(
              id: const Value('original'),
              name: 'Original',
            ),
          );
      final backupFile = await backups.backupNow();

      // Mutate the live database after the backup was taken.
      await (db.update(db.campaigns)..where((t) => t.id.equals('original')))
          .write(const CampaignsCompanion(name: Value('Mutated')));
      await db.close();

      await backups.stageRestore(backupFile);
      await applyPendingRestoreIfAny(documentsDirectory: () async => tempDir);

      final restoredDb = AppDatabase(
        NativeDatabase(File(p.join(tempDir.path, 'embervault.sqlite'))),
      );
      addTearDown(restoredDb.close);
      final campaign = await (restoredDb.select(
        restoredDb.campaigns,
      )..where((t) => t.id.equals('original'))).getSingle();
      expect(
        campaign.name,
        'Original',
        reason: 'restored file should have the pre-mutation state',
      );

      expect(
        await File(p.join(tempDir.path, 'pending_restore.sqlite')).exists(),
        isFalse,
        reason: 'the staged file should be consumed, not left behind',
      );
    },
  );

  test('applyPendingRestoreIfAny is a no-op when nothing is staged', () async {
    await expectLater(
      applyPendingRestoreIfAny(documentsDirectory: () async => tempDir),
      completes,
    );
  });

  group('attachments', () {
    Future<void> image(String name, List<int> bytes) async {
      await live.create(recursive: true);
      await File(p.join(live.path, name)).writeAsBytes(bytes);
    }

    Directory mirror() =>
        Directory(p.join(tempDir.path, 'backups', 'attachments'));
    File manifest(File backup) =>
        File('${p.withoutExtension(backup.path)}.attachments.txt');
    List<String> names(Directory d) =>
        d.listSync().map((e) => p.basename(e.path)).toList()..sort();

    test(
      'backupNow mirrors images once and lists them in a manifest',
      () async {
        await image('a.png', [1, 2, 3]);
        await image('b.png', [4, 5]);

        final first = await backups.backupNow();
        await Future<void>.delayed(const Duration(seconds: 1));
        final second = await backups.backupNow();

        expect(names(mirror()), ['a.png', 'b.png']);
        expect(await manifest(first).readAsLines(), ['a.png', 'b.png']);
        expect(await manifest(second).readAsLines(), ['a.png', 'b.png']);
        expect(
          await backups.listBackups(),
          hasLength(2),
          reason: 'manifests and the mirror are not backups',
        );
      },
    );

    test('stageRestore puts back an image deleted after the backup', () async {
      await image('a.png', [1, 2, 3]);
      final backup = await backups.backupNow();
      await File(p.join(live.path, 'a.png')).delete();

      await backups.stageRestore(backup);

      expect(await File(p.join(live.path, 'a.png')).readAsBytes(), [1, 2, 3]);
    });

    test('deleteBackup drops mirror files no other backup needs', () async {
      await image('a.png', [1]);
      final first = await backups.backupNow();
      await File(p.join(live.path, 'a.png')).delete();
      await image('b.png', [2]);
      await Future<void>.delayed(const Duration(seconds: 1));
      await backups.backupNow();
      expect(names(mirror()), ['a.png', 'b.png']);

      await backups.deleteBackup(first);

      expect(names(mirror()), ['b.png']);
      expect(await manifest(first).exists(), isFalse);
    });

    test('a backup without a manifest restores the database only', () async {
      await image('a.png', [1]);
      final backup = await backups.backupNow();
      await manifest(backup).delete();
      await File(p.join(live.path, 'a.png')).delete();

      await backups.stageRestore(backup);

      expect(await File(p.join(live.path, 'a.png')).exists(), isFalse);
      expect(
        await File(p.join(tempDir.path, 'pending_restore.sqlite')).exists(),
        isTrue,
      );
    });

    test('manifest names that are not plain file names are ignored', () async {
      await image('a.png', [1]);
      final backup = await backups.backupNow();
      await File(p.join(tempDir.path, 'evil.png')).writeAsBytes([9]);
      await manifest(backup).writeAsString('../../evil.png\n..\na.png');
      await File(p.join(live.path, 'a.png')).delete();

      await backups.stageRestore(backup);

      expect(names(live), ['a.png']);
      expect(
        await File(p.join(tempDir.parent.path, 'evil.png')).exists(),
        isFalse,
        reason: 'a manifest must not write outside the attachments directory',
      );
    });
  });
}
