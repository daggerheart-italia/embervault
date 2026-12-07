import 'package:drift/native.dart';
import 'package:embervault/app/app.dart';
import 'package:embervault/core/core_providers.dart';
import 'package:embervault/core/window/app_window_manager.dart';
import 'package:embervault/data/db/app_database.dart';
import 'package:embervault/data/db/database_provider.dart';
import 'package:flutter/gestures.dart';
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

  Future<void> renameNote(WidgetTester tester, String title) async {
    await tester.enterText(find.byKey(const Key('noteTitleField')), title);
    await tester.pump(const Duration(milliseconds: 700));
  }

  // Tapping a `[[wikilink]]` span can't be done via `tester.tap(find.text(...))`:
  // the whole line is one Text.rich widget, so `find.text` only matches the
  // full concatenated line, and a tap at its center won't reliably land on
  // one specific inline span. Invoke the span's recognizer directly instead.
  void tapWikilink(WidgetTester tester, String title) {
    TapGestureRecognizer? recognizer;
    void visit(InlineSpan span) {
      if (span is TextSpan) {
        if (span.text == title && span.recognizer is TapGestureRecognizer) {
          recognizer = span.recognizer as TapGestureRecognizer;
        }
        span.children?.forEach(visit);
      }
    }

    for (final element in find.byType(Text).evaluate()) {
      final widget = element.widget as Text;
      final textSpan = widget.textSpan;
      if (textSpan != null && textSpan.toPlainText().contains(title)) {
        visit(textSpan);
      }
    }

    expect(
      recognizer,
      isNotNull,
      reason: 'no wikilink span found for "$title"',
    );
    recognizer!.onTap!();
  }

  testWidgets('link, tag and search notes end to end', (tester) async {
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

    // Open Notes from the campaign overview.
    await tester.tap(find.text('Notes'));
    await tester.pumpAndSettle();

    // Create "Silas" first, so the wikilink in the next note resolves.
    await tester.tap(find.byTooltip('New note'));
    await tester.pumpAndSettle();
    await renameNote(tester, 'Silas');
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Create "Session 1", linking to Silas.
    await tester.tap(find.byTooltip('New note'));
    await tester.pumpAndSettle();
    await renameNote(tester, 'Session 1');
    await tester.enterText(
      find.byKey(const Key('noteContentField')),
      'The party met [[Silas]] at the inn.',
    );
    await tester.pump(const Duration(milliseconds: 700));

    // Switch to preview and follow the link to Silas.
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pumpAndSettle();
    tapWikilink(tester, 'Silas');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('noteTitleField')), findsOneWidget);
    expect(
      (tester.widget(find.byKey(const Key('noteTitleField'))) as TextField)
          .controller!
          .text,
      'Silas',
    );

    // Silas should show the backlink from Session 1.
    expect(find.text('Linked from'), findsOneWidget);
    expect(find.text('Session 1'), findsOneWidget);

    // Tag the Silas note.
    await tester.tap(find.text('Add tag'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('tagInputField')), 'npc');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('npc'), findsOneWidget);

    // Back to the notes list (pop past the Session 1 editor too, since we
    // arrived at Silas by following a link from Session 1). Search for
    // "Session" — unlike "Silas" (which Session 1's content also mentions
    // via the wikilink, so it would legitimately match both notes), this
    // term only appears in Session 1's title, so it proves the search
    // actually narrows the list rather than always showing everything.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Session');
    await tester.pumpAndSettle();

    // Use ListTile scoping here since the search field itself now also
    // contains the query text, which `find.text` would otherwise match too.
    expect(find.widgetWithText(ListTile, 'Session 1'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Silas'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
}
