import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:embervault/app/app.dart';
import 'package:embervault/app/router/app_router.dart';
import 'package:embervault/features/workspace/presentation/workspace_controller.dart';
import 'package:embervault/features/workspace/presentation/workspace_pane.dart';
import 'package:embervault/features/workspace/data/workspace_catalog.dart';
import 'package:embervault/features/notes/presentation/note_editor_screen.dart';
import '../../../tool/redesign_fixture.dart';

final class _Failures extends ProviderObserver {
  final errors = <Object>[];
  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    errors.add(error);
    debugPrint(
      'WORKSPACE PROVIDER ERROR: ${context.provider} $error\n$stackTrace',
    );
  }
}

Future<void> settleLogged(WidgetTester t) async {
  final handler = FlutterError.onError!;
  FlutterError.onError = (details) {
    FlutterError.dumpErrorToConsole(details, forceReport: true);
    handler(details);
  };
  try {
    await t.pumpAndSettle();
  } finally {
    FlutterError.onError = handler;
  }
}

void main() {
  for (final size in [const Size(1600, 1000), const Size(375, 812)]) {
    testWidgets(
      'workspace retains three tabs, editor state and legacy links at $size',
      (tester) async {
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        PackageInfo.setMockInitialValues(
          appName: 'Embervault',
          packageName: 'com.embervault.app',
          version: '1',
          buildNumber: '1',
          buildSignature: '',
        );
        final failures = _Failures();
        final fixture = await RedesignFixture.create(
          observers: [failures],
          retry: (_, _) => null,
        );
        addTearDown(() async {
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(milliseconds: 1));
          await fixture.dispose();
        });
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(size: size),
            child: UncontrolledProviderScope(
              container: fixture.container,
              child: const EmbervaultApp(),
            ),
          ),
        );
        await settleLogged(tester);
        final router = fixture.container.read(appRouterProvider);
        router.go('/campaigns/${fixture.campaignId}/workspace');
        await settleLogged(tester);
        final provider = workspaceControllerProvider(fixture.campaignId);
        expect(
          (await fixture.container.read(
            workspaceCatalogProvider(fixture.campaignId).future,
          )).length,
          greaterThan(3),
        );
        final controller = fixture.container.read(provider.notifier);
        final notes = await fixture.db.select(fixture.db.notes).get();
        for (var i = 0; i < 3; i++) {
          await controller.open(
            '/campaigns/${fixture.campaignId}/notes/${notes[i].id}',
            notes[i].title,
            beside: i > 0,
          );
          await settleLogged(tester);
          expect(tester.takeException(), isNull);
        }
        expect(fixture.container.read(provider).panels.length, 3);
        expect(
          find.byType(WorkspacePane),
          findsNWidgets(size.width > 1000 ? 3 : 1),
        );
        if (size.width > 1000) {
          final before = fixture.container.read(provider).fractions.first;
          await tester.drag(
            find.byKey(const ValueKey('workspaceDivider-0')),
            const Offset(50, 0),
          );
          await settleLogged(tester);
          expect(
            fixture.container.read(provider).fractions.first,
            greaterThan(before),
          );
          await tester.tap(find.byKey(const Key('workspaceNewFolder')));
          await settleLogged(tester);
          await tester.enterText(
            find.widgetWithText(TextFormField, 'Folder name'),
            'Act one',
          );
          await tester.tap(find.widgetWithText(FilledButton, 'Save'));
          await settleLogged(tester);
          expect(
            fixture.container.read(provider).folders.single.name,
            'Act one',
          );
        }
        await tester.tap(find.byKey(const Key('workspaceLauncher')));
        await settleLogged(tester);
        await tester.tap(find.byKey(const ValueKey('workspaceCreate-note')));
        await settleLogged(tester);
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Name'),
          'Recent journal',
        );
        await tester.tap(find.widgetWithText(FilledButton, 'Create'));
        await settleLogged(tester);
        expect(fixture.container.read(provider).recentKinds.first, 'note');
        final firstTab = fixture.container
            .read(provider)
            .tabs
            .firstWhere((tab) => tab.location.endsWith(notes.first.id));
        await controller.activate(firstTab.id);
        await settleLogged(tester);
        final editor = find.descendant(
          of: find.byKey(ValueKey('workspacePane-${firstTab.id}')),
          matching: find.byKey(const Key('noteContentField')),
        );
        await tester.enterText(editor, 'Persistent workspace text');
        await tester.pump(const Duration(milliseconds: 700));
        await settleLogged(tester);
        if (size.width > 1000) {
          final link = find.descendant(
            of: find.byKey(ValueKey('workspacePane-${firstTab.id}')),
            matching: find.widgetWithText(ListTile, notes[1].title),
          );
          await tester.tap(link);
          await settleLogged(tester);
          final target = fixture.container
              .read(provider)
              .tabs
              .firstWhere((tab) => tab.location.endsWith(notes[1].id));
          expect(fixture.container.read(provider).activeTabId, target.id);
          expect(
            find.byWidgetPredicate(
              (w) => w is NoteEditorScreen && w.noteId == notes.first.id,
              skipOffstage: false,
            ),
            findsOneWidget,
          );
        }
        await controller.open(
          '/campaigns/${fixture.campaignId}/graph',
          'Graph',
        );
        await settleLogged(tester);
        await controller.activate(firstTab.id);
        await settleLogged(tester);
        expect(
          tester.widget<TextField>(editor).controller!.text,
          'Persistent workspace text',
        );
        expect(
          router.routeInformationProvider.value.uri.path,
          endsWith('/workspace'),
        );
        await controller.save();
        router.go('/campaigns/${fixture.campaignId}/notes/${notes.first.id}');
        await settleLogged(tester);
        expect(find.byKey(const Key('noteContentField')), findsOneWidget);
        router.go('/campaigns/${fixture.campaignId}/workspace');
        await settleLogged(tester);
        expect(fixture.container.read(provider).panels.length, 3);
        expect(
          fixture.container.read(provider).tabs.length,
          greaterThanOrEqualTo(4),
        );
        expect(tester.takeException(), isNull);
        expect(failures.errors, isEmpty);
      },
    );
  }
}
