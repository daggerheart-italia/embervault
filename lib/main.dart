import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/backup/backup_service.dart';
import 'core/core_providers.dart';
import 'core/logging/app_logger.dart';
import 'core/storage/local_settings_store.dart';
import 'core/window/app_window_manager.dart';
import 'features/srd_import/srd_import_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Must run before the database is ever opened — see BackupService.
  await applyPendingRestoreIfAny();

  final settings = await LocalSettingsStore.load();

  final windowManager = AppWindowManager(settings);
  await windowManager.init();

  FlutterError.onError = (details) {
    AppLogger.instance.e(
      'Uncaught Flutter error',
      details.exception,
      details.stack,
    );
  };

  final container = ProviderContainer(
    overrides: [
      localSettingsStoreProvider.overrideWithValue(settings),
      appWindowManagerProvider.overrideWithValue(windowManager),
    ],
  );

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const EmbervaultApp(),
    ),
  );

  // Fire-and-forget: seeds the bundled SRD content (ADR-006) on first
  // launch, or after a bundled-data version bump. Runs against the exact
  // same AppDatabase instance the UI uses, after the first frame is up, so
  // it never blocks startup — the reactive Library screens just populate
  // as rows land.
  unawaited(container.read(srdImportServiceProvider).importIfNeeded(settings));

  // Fire-and-forget: at most once per day, snapshot the whole database file
  // for disaster recovery (see BackupService) — never blocks startup.
  unawaited(container.read(backupServiceProvider).maybeBackupOnLaunch());
}
