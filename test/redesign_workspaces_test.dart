import 'dart:io';
import 'dart:ui' as ui;
import 'package:embervault/app/app.dart';
import 'package:embervault/app/router/app_router.dart';
import 'package:embervault/features/settings/presentation/appearance_controller.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../tool/redesign_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    if (Platform.environment['EMBERVAULT_SCREENSHOTS'] == '1' &&
        Platform.isWindows) {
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
      final icons = FontLoader('MaterialIcons');
      icons.addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
      await icons.load();
    }
  });
  for (final dark in [false, true]) {
    for (final config in [
      (const Size(375, 812), 1.0),
      (const Size(1280, 900), 1.0),
      (const Size(375, 812), 2.0),
      (const Size(812, 375), 2.0),
    ]) {
      final size = config.$1;
      final scale = config.$2;
      testWidgets(
        'all workspaces ${dark ? "dark" : "light"} at $size text $scale',
        (tester) async {
          await tester.binding.setSurfaceSize(size);
          addTearDown(() => tester.binding.setSurfaceSize(null));
          PackageInfo.setMockInitialValues(
            appName: 'Embervault',
            packageName: 'com.embervault.app',
            version: '1.0.2',
            buildNumber: '3',
            buildSignature: '',
          );
          final fixture = await RedesignFixture.create(
            mode: dark ? ThemeMode.dark : ThemeMode.light,
          );
          addTearDown(() async {
            await tester.pumpWidget(const SizedBox.shrink());
            await tester.pump(const Duration(milliseconds: 1));
            await fixture.dispose();
          });
          final captureKey = GlobalKey();
          await tester.pumpWidget(
            RepaintBoundary(
              key: captureKey,
              child: MediaQuery(
                data: MediaQueryData(
                  size: size,
                  textScaler: TextScaler.linear(scale),
                  disableAnimations: scale > 1,
                ),
                child: UncontrolledProviderScope(
                  container: fixture.container,
                  child: const EmbervaultApp(),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final router = fixture.container.read(appRouterProvider);
          for (final route in fixture.routes.entries) {
            router.go(route.value);
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: route.key);
            if (Platform.environment['EMBERVAULT_SCREENSHOTS'] == '1') {
              await tester.runAsync(() async {
                final boundary =
                    captureKey.currentContext!.findRenderObject()!
                        as RenderRepaintBoundary;
                final image = await boundary.toImage();
                final bytes = await image.toByteData(
                  format: ui.ImageByteFormat.png,
                );
                final file = File(
                  'build/redesign/${route.key}-${dark ? "dark" : "light"}-${size.width.toInt()}-${scale.toInt()}x.png',
                );
                await file.parent.create(recursive: true);
                await file.writeAsBytes(bytes!.buffer.asUint8List());
                image.dispose();
              });
            }
            // Inspect lazily built content too, including lower dashboard cards
            // and settings sections at 200% text size.
            final scrollStates = find
                .byType(Scrollable)
                .evaluate()
                .map((element) => (element as StatefulElement).state)
                .whereType<ScrollableState>()
                .toList();
            for (final state in scrollStates) {
              if (!state.mounted ||
                  state.widget.axisDirection == AxisDirection.left ||
                  state.widget.axisDirection == AxisDirection.right) {
                continue;
              }
              for (var step = 0; step < 40 && state.mounted; step++) {
                final position = state.position;
                if (!position.hasContentDimensions ||
                    position.pixels >= position.maxScrollExtent - 1) {
                  break;
                }
                final next =
                    (position.pixels + position.viewportDimension * 0.75).clamp(
                      position.minScrollExtent,
                      position.maxScrollExtent,
                    );
                position.jumpTo(next);
                await tester.pumpAndSettle();
                expect(
                  tester.takeException(),
                  isNull,
                  reason: '${route.key} scrolling',
                );
              }
            }
          }
          // A live theme change keeps the current route and existing note data.
          router.go('/campaigns/${fixture.campaignId}/notes/${fixture.noteId}');
          await tester.pumpAndSettle();
          await fixture.container
              .read(appearanceControllerProvider.notifier)
              .setMode(dark ? ThemeMode.light : ThemeMode.dark);
          await tester.pumpAndSettle();
          expect(
            router.routeInformationProvider.value.uri.path,
            contains(fixture.noteId),
          );
          expect(find.byKey(const Key('noteContentField')), findsOneWidget);
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(milliseconds: 1));
        },
      );
    }
  }
}
