import 'package:drift/native.dart';
import 'package:embervault/app/app.dart';
import 'package:embervault/core/backup/backup_service.dart';
import 'package:embervault/core/core_providers.dart';
import 'package:embervault/core/window/app_window_manager.dart';
import 'package:embervault/data/db/app_database.dart';
import 'package:embervault/data/db/database_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../test_utils/fake_backup_service.dart';
import '../../test_utils/fake_local_settings_store.dart';

void main() {
  late AppDatabase db;

  tearDown(() => db.close());

  Future<void> pumpApp(
    WidgetTester tester, {
    Map<String, dynamic>? initialSettings,
  }) async {
    PackageInfo.setMockInitialValues(
      appName: 'Embervault',
      packageName: 'com.embervault.app',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
    db = AppDatabase(NativeDatabase.memory());
    final settings = FakeLocalSettingsStore(initialValues: initialSettings);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          localSettingsStoreProvider.overrideWithValue(settings),
          appWindowManagerProvider.overrideWithValue(
            AppWindowManager(settings),
          ),
          backupServiceProvider.overrideWithValue(
            FakeBackupService(db, settings),
          ),
        ],
        child: const EmbervaultApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('first launch shows the language picker before the app', (
    tester,
  ) async {
    await pumpApp(tester, initialSettings: {});

    expect(find.text('Choose your language'), findsOneWidget);
    expect(find.text('Campaigns'), findsNothing);

    await tester.tap(find.text('Italiano'));
    await tester.pumpAndSettle();

    // Picked once, the app opens directly in Italian — no picker again.
    // ("Campagne" legitimately appears twice: the AppBar title and the nav
    // rail destination label.)
    expect(find.text('Choose your language'), findsNothing);
    expect(find.text('Campagne'), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('Settings > Language switches the running app language', (
    tester,
  ) async {
    await pumpApp(tester); // defaults to English already chosen

    expect(find.text('Campaigns'), findsWidgets);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsWidgets);

    await tester.tap(find.text('Italiano'));
    await tester.pumpAndSettle();

    expect(find.text('Impostazioni'), findsWidgets);

    await tester.tap(find.text('Campagne'));
    await tester.pumpAndSettle();
    expect(find.text('Campagne'), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
}
