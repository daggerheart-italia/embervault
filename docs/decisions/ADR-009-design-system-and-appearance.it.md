# ADR-009: Design system condiviso e aspetto

Stato: accettato. Data: 2026-12-07. Ambito: redesign R0/R1.

I temi condividono le specifiche dei componenti. `AppPalette`, una
`ThemeExtension` interpolabile, definisce superfici inchiostro/pergamena,
azioni ambra e colori semantici speranza/paura/arcano. `AppSpacing`, `AppRadii`
e `AppMotion` centralizzano spaziature, raggi e movimento. Le schermate leggono
i colori dal tema attivo. I titoli usano font serif locali, i controlli font
sans di sistema: nessun download di font, per mantenere l'uso offline.

`AppearanceController` salva `app.themeMode` (system/light/dark) e
`app.reduceTransparency` nello store esistente. Valori di tema sconosciuti
ricadono su Sistema. Il cambio tema mantiene router e database. Anche la scelta
iniziale della lingua usa gli stessi temi.

`GlassPanel` attiva il blur ritagliato solo su finestre desktop. Finestre piccole,
contrasto elevato, movimento ridotto e l'impostazione di riduzione delle
trasparenze usano superfici opache. Le card comuni restano opache; l'hover
modifica la resa senza spostare il layout. Animazioni finite di 150/240/300 ms,
con rispetto del movimento ridotto. Galleria da Impostazioni > Aspetto.

Nessuna nuova dipendenza per R0/R1: `flutter_animate` e `animations` non servono
per dissolvenze finite e transizioni Material standard; `fl_chart` è rimandato
alla milestone che introduce grafici. Nessun codice o asset dei siti di
riferimento viene riutilizzato.

Verifiche: coppie di testo WCAG AA, bordi funzionali, rilettura preferenze,
rendering chiaro/scuro su telefono e desktop, testo grande e movimento ridotto.
I tempi dei frame si misurano in profile: debug e widget test non dimostrano
il criterio di accettazione delle transizioni entro 16 ms.
