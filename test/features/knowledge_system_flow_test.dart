import 'package:drift/native.dart';
import 'package:embervault/app/app.dart';
import 'package:embervault/core/core_providers.dart';
import 'package:embervault/core/window/app_window_manager.dart';
import 'package:embervault/data/db/app_database.dart';
import 'package:embervault/data/db/database_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_utils/fake_local_settings_store.dart';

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
    'links an Encounter to a Note, sees the backlink, then the connection '
    'in Graph View and on the Story Canvas',
    (tester) async {
      await pumpApp(tester);

      // Campaign.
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

      // A note, then back to the campaign overview.
      await tester.tap(find.text('Notes'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('New note'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('noteTitleField')),
        'Ambush plans',
      );
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();

      // An encounter, created straight into its editor.
      await tester.ensureVisible(find.text('Encounters'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Encounters'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('New encounter'));
      await tester.pumpAndSettle();

      // Link the encounter to the note via the "Add link" picker. The
      // editor's content is a lazily-built sliver list, so the section can be
      // beyond the initial build range at the test viewport size —
      // `ensureVisible` can't scroll to something that isn't built yet, but
      // `scrollUntilVisible` scrolls incrementally and re-checks after each
      // step (same fix as the Settings > Shortcuts regression).
      await tester.scrollUntilVisible(
        find.byTooltip('Add link'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Add link'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        ),
        'Ambush plans',
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'Ambush plans'));
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(ListTile, 'Ambush plans'),
        findsOneWidget,
        reason: 'the encounter now links to the note',
      );

      // Back to the campaign, into the note: it shows the encounter as a
      // backlink.
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Notes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Notes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ambush plans'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Linked from'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(ListTile, 'New encounter'), findsOneWidget);

      // Graph View (local, focused on the note) shows both entities.
      await tester.tap(find.byTooltip('View in graph'));
      await tester.pumpAndSettle();
      expect(find.text('Ambush plans'), findsOneWidget);
      expect(find.text('New encounter'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Story Canvas: add a sticky note and an entity card.
      await tester.scrollUntilVisible(
        find.text('Story Canvas'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Story Canvas'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Add sticky note'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'Remember the ambush');
      await tester.pumpAndSettle();
      expect(find.text('Remember the ambush'), findsOneWidget);

      await tester.tap(find.byTooltip('Add entity'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        ),
        'Ambush plans',
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'Ambush plans'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(Card, 'Ambush plans'), findsOneWidget);

      // Remove the sticky note specifically (canvas node order isn't
      // specified by the DB query, so don't rely on `.first`).
      final stickyCard = find.ancestor(
        of: find.text('Remember the ambush'),
        matching: find.byType(Card),
      );
      await tester.tap(
        find.descendant(
          of: stickyCard,
          matching: find.byTooltip('Remove from canvas'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Remember the ambush'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
    },
  );
}
