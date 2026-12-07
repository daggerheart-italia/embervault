import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import '../features/settings/presentation/language_picker_screen.dart';
import '../features/settings/presentation/locale_controller.dart';
import '../features/settings/presentation/appearance_controller.dart';
import '../shared/widgets/design_system.dart';
import '../l10n/generated/app_localizations.dart';
import '../l10n/app_localization_delegates.dart';
import '../shared/hotkeys/app_shortcuts.dart';
import 'router/app_router.dart';

class EmbervaultApp extends ConsumerWidget {
  const EmbervaultApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeControllerProvider);
    final appearance = ref.watch(appearanceControllerProvider);

    // First launch: no language chosen yet. Gate the whole app behind a
    // one-time picker instead of routing to it, so there's no flash of the
    // real UI (in the wrong language) before the choice is made.
    if (locale == null) {
      return const LanguagePickerScreen();
    }

    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Embervault',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: appearance.mode,
      themeAnimationDuration: AppMotion.durationOf(context),
      themeAnimationCurve: AppMotion.curve,
      locale: locale,
      localizationsDelegates: appLocalizationDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
      builder: (context, child) => AppVisualEffects(
        reduceTransparency: appearance.reduceTransparency,
        child: AppShortcuts(child: child!),
      ),
    );
  }
}
