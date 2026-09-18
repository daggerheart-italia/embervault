import 'dart:io';

import 'package:embervault/core/backup/backup_service.dart';

/// `BackupsSettingsCard` calls `listBackups()` as soon as it's built, which
/// hits real `dart:io` file operations via `path_provider` — those don't
/// reliably resolve inside `testWidgets`'s fake-async zone (the same class
/// of issue as running a real SRD import in a widget test), so any test
/// that renders the Settings screen should override `backupServiceProvider`
/// with this instead.
class FakeBackupService extends BackupService {
  FakeBackupService(super.db, super.settings);

  @override
  Future<List<File>> listBackups() async => const [];
}
