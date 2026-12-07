import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/design_system.dart';
import '../../../l10n/generated/app_localizations_en.dart';
import 'locale_controller.dart';
import 'appearance_controller.dart';
import '../../../core/theme/app_theme.dart';

/// Shown once, on first launch, before any locale preference exists. See
/// `EmbervaultApp` for how this gates the rest of the app.
///
/// Always shown in English, on purpose: at this point no language has been
/// chosen yet, so there's no locale to render it in. Uses `AppLocalizationsEn`
/// directly (not `AppLocalizations.of(context)`, which needs a `Locale`
/// already set up above it) so these two strings still come from the ARB
/// files instead of being duplicated here.
class LanguagePickerScreen extends ConsumerWidget {
  const LanguagePickerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizationsEn();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Embervault',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ref.watch(appearanceControllerProvider).mode,
      themeAnimationDuration: AppMotion.durationOf(context),
      home: AppScaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/branding/embervault_icon.png',
                      width: 96,
                      height: 96,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.chooseLanguageTitle,
                      style: const TextStyle(fontSize: 22),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.chooseLanguageSubtitle,
                      style: const TextStyle(fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    for (final locale in LocaleController.supportedLocales)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () => ref
                                .read(localeControllerProvider.notifier)
                                .setLocale(locale),
                            child: Text(
                              nativeLanguageNames[locale.languageCode] ??
                                  locale.languageCode,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
