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
    'command palette: static commands navigate, search jumps to a campaign',
    (tester) async {
      await pumpApp(tester);

      // Create a campaign to search for later.
      await tester.tap(find.byTooltip('New campaign'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Name'),
        'Ashfall',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Create'));
      await tester.pumpAndSettle();

      // Open the palette from the Campaigns AppBar and jump to Library via a
      // static command.
      await tester.tap(find.byTooltip('Command palette (Ctrl+K)'));
      await tester.pumpAndSettle();
      expect(find.text('Go to Library'), findsOneWidget);
      await tester.tap(find.text('Go to Library'));
      await tester.pumpAndSettle();
      expect(find.text('Adversaries'), findsWidgets);

      // Back to Campaigns, open the palette again and search for the
      // campaign created above.
      await tester.tap(find.text('Campaigns'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Command palette (Ctrl+K)'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Ashfall');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      // Two matches for "Ashfall" now: the search field's own entered text,
      // and the result's ListTile title — target the result specifically.
      expect(find.widgetWithText(ListTile, 'Ashfall'), findsOneWidget);

      await tester.tap(find.widgetWithText(ListTile, 'Ashfall'));
      await tester.pumpAndSettle();

      // Landed on the campaign's own detail screen (its Overview section).
      expect(find.text('Overview'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
    },
  );
}
