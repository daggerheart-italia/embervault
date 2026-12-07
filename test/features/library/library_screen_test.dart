import 'package:drift/native.dart';
import 'package:embervault/app/app.dart';
import 'package:embervault/core/core_providers.dart';
import 'package:embervault/core/window/app_window_manager.dart';
import 'package:embervault/data/db/app_database.dart'
    hide Adversary, Environment, SrdReferenceEntry;
import 'package:embervault/data/db/database_provider.dart';
import 'package:embervault/features/adversaries/data/adversary_repository_drift.dart';
import 'package:embervault/features/adversaries/domain/adversary.dart';
import 'package:embervault/features/environments/data/environment_repository_drift.dart';
import 'package:embervault/features/environments/domain/environment.dart';
import 'package:embervault/features/srd_reference/data/srd_reference_repository_drift.dart';
import 'package:embervault/features/srd_reference/domain/srd_reference_entry.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/fake_local_settings_store.dart';

void main() {
  late AppDatabase db;

  tearDown(() => db.close());

  // Seeds a couple of representative entries directly through the
  // repositories, rather than running the full SrdImportService (that's
  // covered by srd_import_service_test.dart already) — this test is only
  // about whether the Library UI renders what's in the database.
  Future<void> pumpApp(WidgetTester tester) async {
    db = AppDatabase(NativeDatabase.memory());

    await AdversaryRepositoryDrift(db).upsertBuiltin(
      const Adversary(
        id: '',
        campaignId: null,
        name: 'Acid Burrower',
        tier: 1,
        role: 'Solo',
        description:
            'A horse-sized insect with digging claws and acidic blood.',
        motivesAndTactics: 'Burrow, drag away, feed, reposition',
        difficulty: 14,
        thresholds: '8/15',
        hpMax: 8,
        stressMax: 3,
        attackModifier: '+3',
        attackName: 'Claws',
        attackRange: 'Very Close',
        damage: '1d12+2 phy',
        experience: 'Tremor Sense +2',
        feats: [],
        source: AdversarySource.builtin,
        isFavorite: false,
      ),
    );
    await EnvironmentRepositoryDrift(db).upsertBuiltin(
      const Environment(
        id: '',
        campaignId: null,
        name: 'Abandoned Grove',
        tier: 1,
        type: 'Exploration',
        description: 'A former druidic grove lying fallow.',
        impulses: 'Draw in the curious, echo the past',
        difficulty: '11',
        potentialAdversaries: 'Beasts',
        feats: [],
        source: EnvironmentSource.builtin,
        isFavorite: false,
      ),
    );
    await SrdReferenceRepositoryDrift(db).upsert(
      SrdReferenceEntry(
        id: '',
        category: 'weapon',
        locale: 'en',
        name: 'Broadsword',
        tier: 1,
        data: const {'name': 'Broadsword', 'damage': 'd8 phy'},
      ),
    );

    final settings = FakeLocalSettingsStore();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          localSettingsStoreProvider.overrideWithValue(settings),
          appWindowManagerProvider.overrideWithValue(
            AppWindowManager(settings),
          ),
        ],
        child: const EmbervaultApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Library shows adversaries, environments and reference content', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();

    // Adversaries tab (default).
    expect(find.text('Acid Burrower'), findsOneWidget);

    await tester.tap(find.text('Environments'));
    await tester.pumpAndSettle();
    expect(find.text('Abandoned Grove'), findsOneWidget);

    // Every SRD reference category is its own top-level tab now (flat
    // menu, no nested "Reference" sub-tab) — it may start off-screen in
    // the scrollable TabBar.
    await tester.ensureVisible(find.text('Weapons'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Weapons'));
    await tester.pumpAndSettle();
    expect(find.text('Broadsword'), findsOneWidget);

    await tester.ensureVisible(find.text('About'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('About'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Darrington Press'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('expanding an adversary shows its stat block', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Acid Burrower'));
    await tester.tap(find.text('Acid Burrower'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Claws'), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
}
