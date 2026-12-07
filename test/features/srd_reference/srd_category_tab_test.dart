import 'package:drift/native.dart';
import 'package:embervault/core/core_providers.dart';
import 'package:embervault/data/db/app_database.dart' hide SrdReferenceEntry;
import 'package:embervault/data/db/database_provider.dart';
import 'package:embervault/features/srd_reference/data/srd_reference_repository_drift.dart';
import 'package:embervault/features/srd_reference/domain/srd_reference_entry.dart';
import 'package:embervault/features/srd_reference/presentation/srd_category_tab.dart';
import 'package:embervault/l10n/generated/app_localizations.dart';
import 'package:embervault/l10n/app_localization_delegates.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/fake_local_settings_store.dart';

void main() {
  testWidgets('SrdCategoryTab searches by original name and shows the alias', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final repository = SrdReferenceRepositoryDrift(db);
    await repository.upsert(
      const SrdReferenceEntry(
        id: '',
        category: 'weapon',
        locale: 'en',
        name: 'Broadsword',
        tier: 1,
        data: {'name': 'Broadsword', 'damage': 'd8 phy'},
      ),
    );
    await repository.upsert(
      const SrdReferenceEntry(
        id: '',
        category: 'weapon',
        locale: 'it',
        name: 'Spadone',
        tier: 1,
        data: {'name': 'Spadone', 'original': 'Broadsword', 'damage': 'd8 phy'},
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          localSettingsStoreProvider.overrideWithValue(
            FakeLocalSettingsStore(initialValues: {'app.languageCode': 'it'}),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('it'),
          localizationsDelegates: appLocalizationDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: SrdCategoryTab(category: 'weapon')),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Spadone'), findsOneWidget);
    expect(find.text('ing. Broadsword'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'broadsword');
    await tester.pumpAndSettle();

    expect(find.text('Spadone'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
}
