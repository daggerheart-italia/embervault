[English](ADR-005-internationalization.md) | **Italiano**

# ADR-005: Internazionalizzazione tramite `gen-l10n` integrato in Flutter

## Stato
Accettata

## Contesto
L'app doveva supportare più lingue di visualizzazione: inglese per impostazione predefinita,
con un selettore della lingua una tantum al primo avvio e un modo per cambiare
lingua in seguito dalle Impostazioni.

## Decisione
Usare la pipeline di localizzazione first-party di Flutter: `flutter_localizations`
(incluso nell'SDK) + file ARB in `lib/l10n/` + `flutter gen-l10n` (configurato
tramite `l10n.yaml`, `generate: true` in `pubspec.yaml`) per generare la classe
`AppLocalizations`. Nessun pacchetto i18n di terze parti.

- `lib/l10n/app_en.arb` è il template (nonché fonte di verità per le chiavi);
  `lib/l10n/app_it.arb` è la prima traduzione. Aggiungere una lingua significa
  aggiungere un solo file ARB — nessuna modifica al codice altrove.
- `LocaleController` (`features/settings/presentation/locale_controller.dart`)
  è un notifier `@riverpod`: `build()` restituisce `null` se non è ancora stata
  scelta una lingua, oppure il `Locale` salvato in caso contrario. `EmbervaultApp` legge
  direttamente questo valore: `null` mostra `LanguagePickerScreen` al posto del router
  — un blocco rigido, non una route, così non compare mai prima
  un'interfaccia nella lingua sbagliata.
- Impostazioni > Lingua usa lo stesso controller per cambiare la lingua in qualsiasi
  momento.

## Alternative considerate
- **`easy_localization` / altri pacchetti i18n basati su JSON**: scartati —
  dipendenza di terze parti per qualcosa che l'SDK Flutter già fa, senza
  alcun vantaggio evidente per un'app a 2 lingue.
- **Reindirizzamento a una pagina `/language-picker`** invece del blocco al
  widget radice: scartato — mostrerebbe per un frame la shell dell'app (in inglese) nella lingua
  predefinita prima del reindirizzamento e complicherebbe il router con
  una logica valida solo al primo avvio.

## Conseguenze
- Ogni nuova stringa visibile all'utente deve passare da `AppLocalizations` — niente
  `Text('...')` hardcoded nel codice di `presentation/`. I widget test usano
  le stringhe inglesi per impostazione predefinita (`FakeLocalSettingsStore` imposta
  `app.languageCode: en`), a meno che un test non riguardi specificamente il selettore
  della lingua o il cambio di lingua.
- `Intl.defaultLocale` viene mantenuto sincronizzato con il locale scelto (vedi
  `LocaleController`) in modo che le chiamate `DateFormat` di `intl` altrove nell'app
  (ad es. le date di campagne/note) vengano rese nella lingua corretta senza dover
  passare il locale a ogni punto di chiamata.
- Le stringhe tradotte possono essere più lunghe dell'originale inglese (già successo
  una volta: "Toggle fullscreen (F11)" → "Attiva/disattiva schermo intero (F11)"
  andava in overflow in una `Row` a larghezza fissa nelle Impostazioni). Preferire `Wrap`/`Flexible` a
  `Row` a larghezza fissa per qualsiasi layout che contenga testo tradotto.
