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
  late AppDatabase db;
  late BackupService backups;
  late FakeLocalSettingsStore settings;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('embervault_backup_test');
    final dbFile = File(p.join(tempDir.path, 'embervault.sqlite'));
    db = AppDatabase(NativeDatabase(dbFile));
    settings = FakeLocalSettingsStore();
    backups = BackupService(
      db,
      settings,
      documentsDirectory: () async => tempDir,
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
}
