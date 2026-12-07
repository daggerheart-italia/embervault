import 'package:embervault/core/core_providers.dart';
import 'package:embervault/core/theme/app_theme.dart';
import 'package:embervault/features/settings/presentation/appearance_controller.dart';
import 'package:embervault/features/settings/presentation/appearance_settings_card.dart';
import 'package:embervault/l10n/app_localization_delegates.dart';
import 'package:embervault/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import '../../test_utils/fake_local_settings_store.dart';

void main() {
  testWidgets(
    'appearance controls switch live, follow the system and preserve a route',
    (tester) async {
      final settings = FakeLocalSettingsStore();
      tester.binding.platformDispatcher.platformBrightnessTestValue =
          Brightness.dark;
      addTearDown(
        tester.binding.platformDispatcher.clearPlatformBrightnessTestValue,
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [localSettingsStoreProvider.overrideWithValue(settings)],
          child: Consumer(
            builder: (context, ref, _) => MaterialApp(
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              themeMode: ref.watch(appearanceControllerProvider).mode,
              localizationsDelegates: appLocalizationDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const Scaffold(
                body: SingleChildScrollView(child: AppearanceSettingsCard()),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      Brightness activeBrightness() => Theme.of(
        tester.element(find.byType(AppearanceSettingsCard)),
      ).brightness;
      expect(activeBrightness(), Brightness.dark);
      await tester.tap(find.byKey(const ValueKey('theme-light')));
      await tester.pumpAndSettle();
      expect(activeBrightness(), Brightness.light);
      expect(settings.get<String>(AppearanceController.modeKey), 'light');
      await tester.tap(find.byKey(const ValueKey('theme-dark')));
      await tester.pumpAndSettle();
      expect(activeBrightness(), Brightness.dark);
      await tester.tap(find.byKey(const ValueKey('theme-system')));
      await tester.pumpAndSettle();
      tester.binding.platformDispatcher.platformBrightnessTestValue =
          Brightness.light;
      await tester.pumpAndSettle();
      expect(activeBrightness(), Brightness.light);
      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();
      expect(settings.get<bool>(AppearanceController.transparencyKey), isTrue);
      await tester.tap(find.text('Component gallery'));
      await tester.pumpAndSettle();
      expect(find.text('Embervault'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(AppearanceSettingsCard), findsOneWidget);
    },
  );
}
