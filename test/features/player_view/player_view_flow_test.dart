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

import '../../test_utils/fake_backup_service.dart';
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
          backupServiceProvider.overrideWithValue(
            FakeBackupService(db, settings),
          ),
        ],
        child: const EmbervaultApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Player View shows character stats read-only, no edit controls', (
    tester,
  ) async {
    await pumpApp(tester);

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
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Player View'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Player View'));
    await tester.pumpAndSettle();

    expect(find.text('Arannis'), findsOneWidget);
    expect(find.text('6/6'), findsOneWidget);

    // Read-only: no way to create/edit/delete a character from this screen.
    expect(find.byTooltip('New character'), findsNothing);
    expect(find.byIcon(Icons.edit_outlined), findsNothing);
    expect(find.byIcon(Icons.delete_outline), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
}
