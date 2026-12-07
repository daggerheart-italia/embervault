import 'dart:io';
import 'dart:ui' as ui;
import 'dart:typed_data';

import 'package:embervault/core/core_providers.dart';
import 'package:embervault/core/theme/app_theme.dart';
import 'package:embervault/features/settings/presentation/appearance_controller.dart';
import 'package:embervault/features/settings/presentation/component_gallery_screen.dart';
import 'package:embervault/l10n/app_localization_delegates.dart';
import 'package:embervault/l10n/generated/app_localizations.dart';
import 'package:embervault/shared/widgets/design_system.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_utils/fake_local_settings_store.dart';

double contrast(Color a, Color b) {
  final first = a.computeLuminance();
  final second = b.computeLuminance();
  return ((first > second ? first : second) + 0.05) /
      ((first < second ? first : second) + 0.05);
}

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
  test(
    'semantic text and functional color pairs meet WCAG AA in both modes',
    () {
      for (final theme in [AppTheme.light(), AppTheme.dark()]) {
        final p = theme.extension<AppPalette>()!;
        for (final surface in [p.background, p.panel, p.raised]) {
          for (final text in [
            p.text,
            p.muted,
            p.ember,
            p.arcane,
            p.hope,
            p.fear,
          ]) {
            expect(
              contrast(text, surface),
              greaterThanOrEqualTo(4.5),
              reason: '${theme.brightness}: $text on $surface',
            );
          }
        }
        for (final pair in [
          (p.onEmber, p.ember),
          (p.onEmberContainer, p.emberContainer),
          (p.onFear, p.fear),
          (p.text, p.arcaneContainer),
          (p.text, p.hopeContainer),
          (p.text, p.fearContainer),
        ]) {
          expect(contrast(pair.$1, pair.$2), greaterThanOrEqualTo(4.5));
        }
        expect(contrast(p.border, p.raised), greaterThanOrEqualTo(3));
      }
    },
  );

  test(
    'appearance survives provider recreation and unknown modes fall back to system',
    () async {
      final settings = FakeLocalSettingsStore(
        initialValues: {AppearanceController.modeKey: 'obsolete'},
      );
      ProviderContainer container() => ProviderContainer(
        overrides: [localSettingsStoreProvider.overrideWithValue(settings)],
      );
      final first = container();
      expect(first.read(appearanceControllerProvider).mode, ThemeMode.system);
      await first
          .read(appearanceControllerProvider.notifier)
          .setMode(ThemeMode.dark);
      await first
          .read(appearanceControllerProvider.notifier)
          .setReduceTransparency(true);
      first.dispose();
      final second = container();
      addTearDown(second.dispose);
      expect(second.read(appearanceControllerProvider).mode, ThemeMode.dark);
      expect(
        second.read(appearanceControllerProvider).reduceTransparency,
        isTrue,
      );
    },
  );

  for (final dark in [false, true]) {
    for (final size in [const Size(375, 812), const Size(1280, 900)]) {
      testWidgets('gallery ${dark ? "dark" : "light"} at $size', (
        tester,
      ) async {
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final key = GlobalKey();
        await tester.pumpWidget(
          MaterialApp(
            theme: dark ? AppTheme.dark() : AppTheme.light(),
            localizationsDelegates: appLocalizationDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: RepaintBoundary(
              key: key,
              child: const ComponentGalleryScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        if (Platform.environment['EMBERVAULT_SCREENSHOTS'] == '1') {
          await tester.runAsync(() async {
            final boundary =
                key.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary;
            final image = await boundary.toImage();
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            final file = File(
              'build/redesign/gallery-${dark ? "dark" : "light"}-${size.width.toInt()}.png',
            );
            await file.parent.create(recursive: true);
            await file.writeAsBytes(bytes!.buffer.asUint8List());
            image.dispose();
          });
        }
      });
    }
  }

  testWidgets(
    'reduced motion and large text use opaque, stationary components',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(375, 812));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(375, 812),
              disableAnimations: true,
              textScaler: TextScaler.linear(2),
            ),
            child: const Scaffold(
              body: SingleChildScrollView(
                child: FadeSlideIn(
                  child: GlassPanel(
                    child: AppEmptyState(
                      icon: Icons.book_outlined,
                      title: 'Embervault',
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(BackdropFilter), findsNothing);
      expect(find.byType(TweenAnimationBuilder<double>), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
