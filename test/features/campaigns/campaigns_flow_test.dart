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

  testWidgets('create, edit and delete a campaign', (tester) async {
    await pumpApp(tester);

    // Create.
    await tester.tap(find.byTooltip('New campaign'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Name'),
      'Frostreach',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Create'));
    await tester.pumpAndSettle();

    expect(find.text('Frostreach'), findsOneWidget);
    expect(find.text('No campaigns yet'), findsNothing);

    // Open -> detail screen.
    await tester.tap(find.text('Frostreach'));
    await tester.pumpAndSettle();
    expect(find.text('No description yet.'), findsOneWidget);

    // Edit from the detail screen.
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Name'),
      'Frostreach Renewed',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.text('Frostreach Renewed'), findsOneWidget);

    // Back to the list, delete via the card menu.
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('campaignCardMenu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('No campaigns yet'), findsOneWidget);

    // Let Drift's stream-cancellation Timer.zero fire before the tree is
    // torn down, or flutter_test's pending-timer invariant check fails.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
}
