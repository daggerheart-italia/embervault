import 'package:drift/native.dart';
import 'package:embervault/app/app.dart';
import 'package:embervault/core/core_providers.dart';
import 'package:embervault/core/window/app_window_manager.dart';
import 'package:embervault/data/db/app_database.dart';
import 'package:embervault/data/db/database_provider.dart';
import 'package:material_ui/material_ui.dart';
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
    'runs a session: adjust Fear, track a character, add a countdown, end and save a recap note',
    (tester) async {
      await pumpApp(tester);

      // Create a campaign and enter it.
      await tester.tap(find.byTooltip('New campaign'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Name'),
        'Frostreach',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Create'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Frostreach'));
      await tester.pumpAndSettle();

      // Add a character from the Characters entry.
      await tester.tap(find.text('Characters'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('New character'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Name'),
        'Arannis',
      );
      await tester.enterText(find.widgetWithText(TextFormField, 'HP max'), '6');
      await tester.tap(find.widgetWithText(FilledButton, 'Create'));
      await tester.pumpAndSettle();
      expect(find.text('Arannis'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Start the session.
      await tester.tap(find.widgetWithText(FilledButton, 'Start session'));
      await tester.pumpAndSettle();

      expect(find.text('Session 1'), findsOneWidget);

      // Fear starts at 0; bump it twice.
      final fearIncrementButtons = find.descendant(
        of: find.byType(Card).first,
        matching: find.byIcon(Icons.add_circle_outline),
      );
      await tester.tap(fearIncrementButtons.first);
      await tester.tap(fearIncrementButtons.first);
      await tester.pumpAndSettle();
      expect(find.text('2'), findsOneWidget);

      // Damage Arannis: tap the HP decrement button (first "-" under the
      // character card).
      final hpDecrement = find.descendant(
        of: find.widgetWithText(Card, 'Arannis'),
        matching: find.byIcon(Icons.remove_circle_outline),
      );
      await tester.tap(hpDecrement.first);
      await tester.pumpAndSettle();
      expect(find.text('5/6'), findsOneWidget);

      // Add a countdown (scroll it into view first — the test viewport is
      // shorter than the full session screen content).
      await tester.ensureVisible(find.byTooltip('New countdown'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('New countdown'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Name'),
        'The bridge collapses',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Create'));
      await tester.pumpAndSettle();
      expect(find.text('The bridge collapses'), findsOneWidget);

      // Write a scratchpad note.
      await tester.ensureVisible(
        find.byKey(const Key('sessionScratchpadField')),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('sessionScratchpadField')),
        'Marcus revealed the temple entrance.',
      );
      await tester.pump(const Duration(milliseconds: 700));

      // End the session and save the scratchpad as a note.
      await tester.tap(find.text('End session'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save as note'));
      await tester.pumpAndSettle();

      // Back on the campaign overview; the session card now offers "Start"
      // again (no active session), and a new note exists with the recap.
      expect(
        find.widgetWithText(FilledButton, 'Start session'),
        findsOneWidget,
      );

      await tester.ensureVisible(find.text('Notes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Notes'));
      await tester.pumpAndSettle();
      expect(find.text('Session 1 recap'), findsOneWidget);
      await tester.tap(find.text('Session 1 recap'));
      await tester.pumpAndSettle();
      expect(find.text('Marcus revealed the temple entrance.'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
    },
  );
}
