import 'package:drift/native.dart';
import 'package:embervault/app/app.dart';
import 'package:embervault/core/backup/backup_service.dart';
import 'package:embervault/core/core_providers.dart';
import 'package:embervault/core/storage/settings_store.dart';
import 'package:embervault/core/window/app_window_manager.dart';
import 'package:embervault/data/db/app_database.dart';
import 'package:embervault/data/db/database_provider.dart';
import 'package:embervault/features/adversaries/data/adversary_repository_drift.dart';
import 'package:embervault/features/environments/data/environment_repository_drift.dart';
import 'package:embervault/features/srd_import/srd_import_providers.dart';
import 'package:embervault/features/srd_import/srd_import_service.dart';
import 'package:embervault/features/srd_reference/data/srd_reference_repository_drift.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../test_utils/fake_backup_service.dart';
import '../../test_utils/fake_local_settings_store.dart';

/// The real `forceReimport` re-reads the *entire* bundled SRD dataset
/// (thousands of sequential queries) — correctness of that is already
/// covered by `srd_import_service_test.dart`'s plain (non-widget) tests.
/// This fake stands in for it here so the widget test only has to verify
/// the Settings button actually calls it and reacts to the result — not
/// wait out a multi-second real import under `flutter_test`'s pumping
/// model, which is exactly the kind of thing ARCHITECTURE.md's "Library"
/// section already warns doesn't mix well with `testWidgets`.
class _FakeSrdImportService extends SrdImportService {
  _FakeSrdImportService(AppDatabase db)
    : super(
        database: db,
        adversaryRepository: AdversaryRepositoryDrift(db),
        environmentRepository: EnvironmentRepositoryDrift(db),
        srdReferenceRepository: SrdReferenceRepositoryDrift(db),
      );

  bool wasCalled = false;

  @override
  Future<void> forceReimport(SettingsStore settings) async {
    wasCalled = true;
  }
}

void main() {
  late AppDatabase db;

  tearDown(() => db.close());

  Future<_FakeSrdImportService> pumpApp(WidgetTester tester) async {
    PackageInfo.setMockInitialValues(
      appName: 'Embervault',
      packageName: 'com.embervault.app',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
    db = AppDatabase(NativeDatabase.memory());
    final fakeImportService = _FakeSrdImportService(db);
    final settings = FakeLocalSettingsStore();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          localSettingsStoreProvider.overrideWithValue(settings),
          appWindowManagerProvider.overrideWithValue(
            AppWindowManager(settings),
          ),
          srdImportServiceProvider.overrideWithValue(fakeImportService),
          backupServiceProvider.overrideWithValue(
            FakeBackupService(db, settings),
          ),
        ],
        child: const EmbervaultApp(),
      ),
    );
    await tester.pumpAndSettle();
    return fakeImportService;
  }

  testWidgets(
    'Settings > Data > Refresh SRD content calls the import service',
    (tester) async {
      final fakeImportService = await pumpApp(tester);

      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();

      // The Settings list is long enough now (Language/Window/Shortcuts/Data)
      // that the Data section isn't built yet by the lazy sliver list at the
      // default test viewport — `ensureVisible` can't scroll to an element
      // that doesn't exist yet, so scroll incrementally until it does.
      await tester.scrollUntilVisible(
        find.text('Refresh SRD content'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Refresh SRD content'));
      await tester.pumpAndSettle();

      expect(fakeImportService.wasCalled, isTrue);
      expect(find.text('SRD content refreshed.'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
    },
  );
}
