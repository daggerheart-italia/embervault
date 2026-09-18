import 'package:drift/native.dart';
import 'package:embervault/app/app.dart';
import 'package:embervault/core/core_providers.dart';
import 'package:embervault/core/window/app_window_manager.dart';
import 'package:embervault/data/db/app_database.dart';
import 'package:embervault/data/db/database_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/fake_local_settings_store.dart';

void main() {
  late AppDatabase db;

  tearDown(() => db.close());

  Future<void> pumpApp(WidgetTester tester) async {
    db = AppDatabase(NativeDatabase.memory());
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

  testWidgets(
    'builds an encounter: add adversary, adjust HP, duplicate, mark defeated, '
    'pick environment, run status through prepared/active/completed, delete',
    (tester) async {
      await pumpApp(tester);

      // Create a campaign and enter it (this also marks it active, which the
      // Library's homebrew tabs key off of).
      await tester.tap(find.byTooltip('New campaign'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Name'),
        'Ashfall',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Create'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ashfall'));
      await tester.pumpAndSettle();

      // Add a homebrew adversary from the Library.
      await tester.tap(find.text('Library'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('New adversary'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Name'),
        'Raider',
      );
      await tester.enterText(find.widgetWithText(TextFormField, 'HP max'), '6');
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Stress max'),
        '3',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Create'));
      await tester.pumpAndSettle();
      expect(find.text('Raider'), findsOneWidget);

      // Add a homebrew environment from the Library.
      await tester.tap(find.text('Environments'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('New environment'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Name'),
        'Frozen Pass',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Create'));
      await tester.pumpAndSettle();
      expect(find.text('Frozen Pass'), findsOneWidget);

      // Back to the campaign, into Encounters.
      await tester.tap(find.text('Campaigns'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Encounters'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Encounters'));
      await tester.pumpAndSettle();
      expect(find.text('No encounters yet.'), findsOneWidget);

      // Creating an encounter drops straight into its editor.
      await tester.tap(find.byTooltip('New encounter'));
      await tester.pumpAndSettle();
      final nameField = tester.widget<TextField>(
        find.byKey(const Key('encounterNameField')).first,
      );
      expect(nameField.controller?.text, 'New encounter');

      // Add the Raider from the picker; the dialog stays open for more adds.
      await tester.tap(find.byTooltip('New adversary'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Raider'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(Card, 'Raider'), findsOneWidget);
      expect(find.text('6/6'), findsOneWidget);

      // Damage it by one.
      final hpDecrement = find.descendant(
        of: find.widgetWithText(Card, 'Raider'),
        matching: find.byIcon(Icons.remove_circle_outline),
      );
      await tester.tap(hpDecrement.first);
      await tester.pumpAndSettle();
      expect(find.text('5/6'), findsOneWidget);

      // Duplicate — the clone gets its own numbered name and starts undamaged.
      await tester.tap(find.byTooltip('Duplicate'));
      await tester.pumpAndSettle();
      expect(find.text('Raider #2'), findsOneWidget);
      expect(find.text('6/6'), findsOneWidget);

      // Mark the original defeated.
      await tester.tap(find.widgetWithText(FilterChip, 'Defeated').first);
      await tester.pumpAndSettle();
      final defeatedChip = tester.widget<FilterChip>(
        find.widgetWithText(FilterChip, 'Defeated').first,
      );
      expect(defeatedChip.selected, isTrue);

      // Pick an environment.
      await tester.ensureVisible(find.text('Select'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Select'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Frozen Pass'));
      await tester.pumpAndSettle();
      expect(find.text('Frozen Pass'), findsOneWidget);

      // Walk the status through prepared -> active -> completed -> reopened.
      await tester.tap(find.text('Start encounter'));
      await tester.pumpAndSettle();
      expect(find.text('Complete encounter'), findsOneWidget);
      await tester.tap(find.text('Complete encounter'));
      await tester.pumpAndSettle();
      expect(find.text('Reopen'), findsOneWidget);

      // Delete the encounter and land back on the (now empty) list.
      await tester.tap(find.byTooltip('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();
      expect(find.text('No encounters yet.'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
    },
  );
}
