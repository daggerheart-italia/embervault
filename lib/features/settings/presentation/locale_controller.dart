import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/core_providers.dart';
import '../../../l10n/generated/app_localizations.dart';

part 'locale_controller.g.dart';

const _localeSettingKey = 'app.languageCode';

/// Native display name for each supported locale — conventionally shown in
/// the language itself (e.g. "Italiano", not "Italian"), so it is not run
/// through AppLocalizations.
const Map<String, String> nativeLanguageNames = {
  'en': 'English',
  'it': 'Italiano',
};

/// The app's display language. `null` means the user hasn't chosen one yet
/// — that's the signal the root widget uses to show the first-launch
/// language picker instead of the app itself (see `EmbervaultApp`).
@riverpod
class LocaleController extends _$LocaleController {
  @override
  Locale? build() {
    final code = ref
        .watch(localSettingsStoreProvider)
        .get<String>(_localeSettingKey);
    if (code == null) return null;
    final locale = Locale(code);
    Intl.defaultLocale = locale.toLanguageTag();
    return locale;
  }

  Future<void> setLocale(Locale locale) async {
    await ref
        .read(localSettingsStoreProvider)
        .set(_localeSettingKey, locale.languageCode);
    Intl.defaultLocale = locale.toLanguageTag();
    state = locale;
  }

  static const Locale fallback = Locale('en');

  static List<Locale> get supportedLocales => AppLocalizations.supportedLocales;
}

/// The active UI locale as a plain language code (`'en'`, `'it'`), falling
/// back to [LocaleController.fallback] before the user picks one. Data
/// providers watch this to resolve translations (ADR-008).
final activeLocaleCodeProvider = Provider<String>((ref) {
  return ref.watch(localeControllerProvider)?.languageCode ??
      LocaleController.fallback.languageCode;
});
