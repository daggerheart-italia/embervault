import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:embervault/app/app.dart';
import 'package:embervault/app/router/app_router.dart';
import 'package:embervault/features/world/data/world_providers.dart';
import 'package:embervault/features/world/domain/world_entry.dart';
import 'package:embervault/features/workspace/presentation/workspace_controller.dart';
import 'package:embervault/shared/widgets/entity_peek.dart';
import '../../../tool/redesign_fixture.dart';
import 'package:embervault/l10n/generated/app_localizations.dart';
import 'package:embervault/l10n/app_localization_delegates.dart';

void main() {
  setUpAll(() async {
    if (Platform.environment['EMBERVAULT_SCREENSHOTS'] != '1') return;
    for (final font in [
      ('Segoe UI', 'segoeui.ttf'),
      ('Georgia', 'georgia.ttf'),
    ]) {
      final loader = FontLoader(font.$1);
      loader.addFont(
        Future.value(
          ByteData.sublistView(
            await File('C:/Windows/Fonts/${font.$2}').readAsBytes(),
          ),
        ),
      );
      await loader.load();
    }
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
  });
  for (final dark in [false, true]) {
    for (final size in [const Size(1600, 1000), const Size(375, 812)]) {
      testWidgets(
        'world editing and workspace ${dark ? "dark" : "light"} $size',
        (t) async {
          await t.binding.setSurfaceSize(size);
          addTearDown(() => t.binding.setSurfaceSize(null));
          PackageInfo.setMockInitialValues(
            appName: 'Embervault',
            packageName: 'com.embervault.app',
            version: '1',
            buildNumber: '1',
            buildSignature: '',
          );
          final fixture = await RedesignFixture.create(
            mode: dark ? ThemeMode.dark : ThemeMode.light,
            retry: (_, _) => null,
          );
          addTearDown(() async {
            await t.pumpWidget(const SizedBox.shrink());
            await t.pump();
            await fixture.dispose();
          });
          final repo = fixture.container.read(worldEntryRepositoryProvider);
          final entry = await repo.create(
            campaignId: fixture.campaignId,
            kind: WorldEntryKind.npc,
            name: 'Archivist Mira',
            description: 'Keeper of [[Archive]] and [[Archive]].',
          );
          final captureKey = GlobalKey();
          await t.pumpWidget(
            RepaintBoundary(
              key: captureKey,
              child: MediaQuery(
                data: MediaQueryData(size: size),
                child: UncontrolledProviderScope(
                  container: fixture.container,
                  child: const EmbervaultApp(),
                ),
              ),
            ),
          );
          await t.pumpAndSettle();
          final router = fixture.container.read(appRouterProvider);
          final route =
              '/campaigns/${fixture.campaignId}/world/npc/${entry.id}';
          router.go(route);
          await t.pumpAndSettle();
          await t.tap(find.byKey(const ValueKey('worldAddProperty')));
          await t.pumpAndSettle();
          await t.enterText(
            find.widgetWithText(TextFormField, 'Property name'),
            'Influence',
          );
          await t.tap(find.byType(DropdownButtonFormField<WorldPropertyType>));
          await t.pumpAndSettle();
          await t.tap(find.text('Number').last);
          await t.pumpAndSettle();
          await t.enterText(
            find.widgetWithText(TextFormField, 'Value'),
            'invalid',
          );
          await t.tap(find.widgetWithText(FilledButton, 'Save'));
          await t.pumpAndSettle();
          expect(find.byType(AlertDialog), findsOneWidget);
          await t.enterText(
            find.widgetWithText(TextFormField, 'Value'),
            '12,5',
          );
          await t.tap(find.widgetWithText(FilledButton, 'Save'));
          await t.pumpAndSettle();
          expect(
            (await t.runAsync(
              () => repo.watchById(entry.id).first,
            ))!.properties.single.value,
            12.5,
          );
          final addBlock = find.byKey(const ValueKey('worldAddBlock'));
          await t.ensureVisible(addBlock);
          await t.tap(addBlock);
          await t.pumpAndSettle();
          await t.enterText(
            find.widgetWithText(TextFormField, 'Section title'),
            'Secrets',
          );
          await t.enterText(
            find.widgetWithText(TextFormField, 'Content'),
            'The vault opens at dawn.',
          );
          await t.tap(find.widgetWithText(FilledButton, 'Save'));
          await t.pumpAndSettle();
          expect(
            (await t.runAsync(
              () => repo.watchById(entry.id).first,
            ))!.blocks.single.title,
            'Secrets',
          );
          Future<void> capture(String name) async {
            expect(t.takeException(), isNull);
            if (Platform.environment['EMBERVAULT_SCREENSHOTS'] != '1') return;
            await t.runAsync(() async {
              final image =
                  await (captureKey.currentContext!.findRenderObject()!
                          as RenderRepaintBoundary)
                      .toImage();
              final data = await image.toByteData(
                format: ui.ImageByteFormat.png,
              );
              final file = File(
                'build/redesign/$name-${dark ? "dark" : "light"}-${size.width.toInt()}.png',
              );
              await file.parent.create(recursive: true);
              await file.writeAsBytes(data!.buffer.asUint8List());
              image.dispose();
            });
          }

          await capture('r3-world');
          router.go('/campaigns/${fixture.campaignId}/workspace');
          await t.pumpAndSettle();
          final workspace = fixture.container.read(
            workspaceControllerProvider(fixture.campaignId).notifier,
          );
          await workspace.open(route, entry.name);
          await t.pumpAndSettle();
          await workspace.open(
            '/campaigns/${fixture.campaignId}/notes/${fixture.noteId}',
            'Journal',
            beside: true,
          );
          await t.pumpAndSettle();
          await workspace.open(
            '/campaigns/${fixture.campaignId}/graph',
            'Relationships',
            beside: true,
          );
          await t.pumpAndSettle();
          await capture('r2-workspace');
          router.go(route);
          await t.pumpAndSettle();
          // A live provider preview uses the same lookup as links/graph/canvas.
          await t.pumpWidget(
            UncontrolledProviderScope(
              container: fixture.container,
              child: MaterialApp(
                localizationsDelegates: appLocalizationDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: Scaffold(
                  body: Center(
                    child: EntityPeek(
                      type: 'npc',
                      id: entry.id,
                      child: const Text('Preview anchor'),
                    ),
                  ),
                ),
              ),
            ),
          );
          await t.pumpAndSettle();
          final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
          await mouse.addPointer(location: Offset.zero);
          await mouse.moveTo(t.getCenter(find.text('Preview anchor')));
          await t.pump(const Duration(milliseconds: 400));
          await t.pumpAndSettle();
          expect(find.text('Archivist Mira'), findsOneWidget);
          await mouse.moveTo(Offset.zero);
          await t.pump(const Duration(milliseconds: 200));
          await t.pumpAndSettle();
          expect(find.text('Archivist Mira'), findsNothing);
          await t.longPress(find.text('Preview anchor'));
          await t.pumpAndSettle();
          expect(find.text('Archivist Mira'), findsOneWidget);
          await mouse.removePointer();
        },
      );
    }
  }
}
