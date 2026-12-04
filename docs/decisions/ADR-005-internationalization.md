**English** | [Italiano](ADR-005-internationalization.it.md)

# ADR-005: Internationalization via Flutter's built-in `gen-l10n`

## Status
Accepted

## Context
The app needed to support multiple display languages: English by default,
with a one-time language picker on first launch and a way to change the
language later from Settings.

## Decision
Use Flutter's first-party localization pipeline: `flutter_localizations`
(SDK-bundled) + ARB files under `lib/l10n/` + `flutter gen-l10n` (configured
via `l10n.yaml`, `generate: true` in `pubspec.yaml`) to generate the
`AppLocalizations` class. No third-party i18n package.

- `lib/l10n/app_en.arb` is the template (also the source of truth for keys);
  `lib/l10n/app_it.arb` is the first translation. Adding a language means
  adding one ARB file — no code changes elsewhere.
- `LocaleController` (`features/settings/presentation/locale_controller.dart`)
  is a `@riverpod` notifier: `build()` returns `null` if no language has
  been chosen yet, or the stored `Locale` otherwise. `EmbervaultApp` reads
  this directly: `null` renders `LanguagePickerScreen` instead of the router
  — a hard gate, not a route, so there's no flash of the wrong-language UI
  first.
- Settings > Language uses the same controller to change the locale at any
  time.

## Alternatives considered
- **`easy_localization` / other JSON-based i18n packages**: rejected —
  third-party dependency for something the Flutter SDK already does, with
  no clear benefit for a 2-language app.
- **Routing to a `/language-picker` page** instead of gating at the root
  widget: rejected — would flash the (English) app shell in the default
  language for a frame before redirecting, and complicates the router with
  first-launch-only logic.

## Consequences
- Every new user-facing string must go through `AppLocalizations` — no
  hardcoded `Text('...')` in `presentation/` code. Widget tests build
  English strings by default (`FakeLocalSettingsStore` seeds
  `app.languageCode: en`) unless a test is specifically about the language
  picker or switching.
- `Intl.defaultLocale` is kept in sync with the chosen locale (see
  `LocaleController`) so `intl`'s `DateFormat` calls elsewhere in the app
  (e.g. campaign/note dates) render in the right language without needing
  the locale threaded through every call site.
- Translated strings can be longer than their English source (already hit
  once: "Toggle fullscreen (F11)" → "Attiva/disattiva schermo intero (F11)"
  overflowed a fixed-width `Row` in Settings). Prefer `Wrap`/`Flexible` over
  fixed-width `Row`s for any layout holding translated text.
