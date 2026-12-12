[English](REDESIGN_MILESTONES.md) | **Italiano**

# Embervault — Piano: nuove funzionalità e restyling grafico

> Documento di progettazione e avanzamento. **R0 implementata e verificata;
> R1 implementata, criterio rigido dei 16 ms ancora aperto; R2/R3 implementate
> e verificate su Windows e layout logici telefono (2026-12-09).**
> Data: 2026-12-04. Fonti esplorate in sola lettura: vvd.world (editor demo "Camelot"),
> campaign-book.maxnegro.net (vista pubblica + area GM), repo `daggerheart-italia/campaign-book`,
> e i riferimenti grafici anime.js, Motion, Kokonut UI, Bklit UI.

---

## 1. Obiettivo e perimetro

- **La base di Embervault resta com'è**: Flutter, Riverpod, go_router, Drift/SQLite offline-first, SRD, sessioni, encounter,
  grafo, canvas, export `.dhcampaign`. Niente riscritture di architettura o di modello dati esistente.
- **Si aggiungono solo le funzionalità di vvd.world e campaign-book che oggi mancano** (sezione 3), come estensioni additive.
- **Si cambia la grafica**, prendendo ispirazione da vvd.world, campaign-book, anime.js, Motion, Kokonut UI e Bklit UI
  (sezione 4), puntando alla stessa fluidità.
- **Due temi: chiaro e scuro**, con scelta dell'utente (Sistema / Chiaro / Scuro). Oggi esiste solo `AppTheme.dark()`.
- Il nome è sempre **Embervault** (E maiuscola) nei testi visibili; l'identificativo di pacchetto resta `embervault`
  (minuscolo, imposto da Dart/Android/iOS).

Fuori perimetro: cloud sync (ADR-007), backend, mockup ad alta fedeltà, copia di codice o asset dei siti di riferimento.

## 2. Cosa è stato osservato

### 2.1 vvd.world

Workspace a tab con più pannelli affiancati e ridimensionabili (scheda, mappa, cronologia, canvas); sidebar ad albero con ricerca,
filtri per tipo, ordinamento, cartelle e selezione multipla; schede tipizzate (Personaggio, Luogo, Fazione, Oggetto, Lore, Evento,
Ecologia) con proprietà, immagine e blocchi titolati; link `[[…]]` con **anteprima in hover** (miniatura + titolo); mappa con pin
colorati e raggruppati; cronologia con tracce ed eventi a pillola e cluster "+N"; canvas infinito; pagina "Strumenti" con moduli
attivabili; launcher "Nuova scheda" con ricerca e recenti; wiki pubblicabile con anteprima desktop/tablet/mobile; PWA, radio ambient,
tour guidato. Look: sfondo a immagine sfocata, pannelli "glass", titoli serif, icone line, densità alta.

### 2.2 campaign-book

Laravel/Blade/Alpine/Tailwind, tema scuro "glass", titoli small-caps serif ambra. Wiki con categorie e conteggi, card con "ultima modifica"
e **sottopagine**; **revisioni e cestino**; note di sessione a fisarmonica con ricerca e wikilink; mappa con pin e lista "Luoghi segnati";
**link di condivisione sola lettura**; **esporta Markdown**; ruoli GM/Giocatore e inviti.

### 2.3 Librerie grafiche (tutte web: si usano come ispirazione, non come dipendenza)

| Fonte | Idee da riprendere | Equivalente Flutter |
|---|---|---|
| anime.js | timeline, stagger, draw-on SVG, scroll-linked | `flutter_animate`, `AnimationController`+`Interval`, `CustomPainter`+`PathMetric` |
| Motion | spring, layout animation, gesture, presence | `SpringSimulation`, `Hero`, `AnimatedSwitcher`/`AnimatedList`, pacchetto `animations` |
| Kokonut UI | command palette, dock, drawer, status island, card flip, testo spoiler/typing, sfondi animati | widget propri; sfondi con `CustomPainter`/`FragmentProgram` |
| Bklit UI | line/area/bar/heatmap, sparkline, tooltip, palette multi-tono | `fl_chart` o `CustomPainter` |

Licenze da verificare prima di riusare qualsiasi codice (Bklit è MIT; per le altre confermare sui repository).

## 3. Funzionalità da aggiungere (gap analysis)

Legenda: **Nuovo** = assente · **Esteso** = esiste in forma base in Embervault.

| # | Funzionalità | Fonte | Stato in Embervault | Note |
|---|---|---|---|---|
| F1 | Workspace a tab + pannelli affiancati | vvd | Nuovo | Shell attuale a pagine singole; da aggiungere senza rimuovere le route esistenti |
| F2 | Sidebar ad albero con filtri, cartelle, multi-selezione | vvd | Nuovo | Unifica l'accesso a note, world, encounter, mappe |
| F3 | Launcher "Nuova scheda" con ricerca e recenti | vvd | Esteso | Esistono dashboard e command palette |
| F4 | Anteprima (peek card) dei link in hover/long-press | vvd | Nuovo | |
| F5 | Proprietà tipizzate e blocchi titolati sulle schede world | vvd | Esteso | NPC/Luoghi/Fazioni hanno CRUD base; estensione additiva (migrazione) |
| F6 | World completo: link, tag, grafo, ricerca, export | vvd/ROADMAP | Esteso | Già nei gap del ROADMAP |
| F7 | Immagini e allegati (avatar, banner, galleria) | entrambi | Nuovo | Campi `bannerImagePath`/`portraitPath` già nello schema, senza UI |
| F8 | Mappe con pin collegati alle schede | entrambi | Nuovo | |
| F9 | Cronologia (timeline) | vvd | Nuovo | |
| F10 | Canvas: parità (immagini, gruppi, minimap, undo/redo) | vvd | Esteso | Esiste Story Canvas |
| F11 | Revisioni e cestino | campaign-book | Nuovo | |
| F12 | Sottopagine e breadcrumb, categorie con conteggi | campaign-book | Nuovo | |
| F13 | Esporta Markdown e wiki HTML in sola lettura | entrambi | Esteso | Esiste export `.dhcampaign` |
| F14 | Vista giocatori su finestra separata, con segreti GM esclusi | vvd/campaign-book | Esteso | Groundwork ADR-007 |
| F15 | Ricerca globale FTS5 inclusa libreria SRD | — | Esteso | Gap del ROADMAP |
| F16 | Strumenti opzionali (albero relazioni, radar, dizionario) | vvd | Nuovo | Opzionale |
| F17 | Audio ambient, tour guidato di onboarding | vvd | Nuovo | Opzionale |

Escluso perché fuori scopo: multiutente online, inviti, ruoli (richiedono backend).

## 4. Restyling grafico e temi

### 4.1 Sistema di temi (chiaro + scuro)
- `AppTheme.light()` accanto a `AppTheme.dark()` in `lib/core/theme`, costruiti dagli **stessi design token** (colori semantici, raggi,
  ombre, blur, spaziature, tipografia): nessun colore hardcoded nelle schermate.
- Impostazione "Aspetto": **Sistema / Chiaro / Scuro** in Settings, persistita; cambio a caldo con transizione cross-fade.
- Scuro: blu-nero con accento ambra/oro "brace", pannelli glass semitrasparenti. Chiaro: carta/pergamena calda, stesso accento,
  glass chiaro. Contrasto AA verificato in entrambi.
- Immagini, mappe, grafici e canvas leggibili in entrambi i temi (palette multi-tono per serie, versione chiara e scura).
- Fallback opaco al posto di `BackdropFilter` su dispositivi lenti o con "riduci trasparenze".

### 4.2 Linguaggio visivo
- Titoli serif, UI sans densa, icone line, badge/chip, card con bordo morbido e ombra leggera, banner campagna sfocato come sfondo.
- Componenti nuovi o rifatti: `GlassPanel`, bottoni (con hover/magnet), chip, campo ricerca, tab, dock/drawer, toast/status island,
  stati vuoti illustrati, skeleton di caricamento.

### 4.3 Motion
- Durate 150–300 ms, curve coerenti, **spring** per drag/resize; transizioni condivise lista → scheda; riordino animato; stagger
  d'ingresso sulle card; peek card con fade+scale; draw-on per i tracciati.
- Rispetto di `MediaQuery.disableAnimations`; sfondi animati opzionali e disattivabili.

## 5. Milestone

Ogni milestone deve compilare, passare `flutter analyze` e i test, ed essere verificata su desktop + un form factor mobile
(regola del `ROADMAP.md`). Dimensioni indicative: S ≤3, M 4–8, L 9–15 giorni-uomo.

### R0 — Design system e temi chiaro/scuro (M)
Token, `AppTheme.light()`/`dark()`, impostazione Aspetto con persistenza, audit del nome **Embervault** in stringhe/ARB/finestra/store,
libreria widget base, costanti di motion, gallery interna dei componenti. Nuove dipendenze valutate (`flutter_animate`, `animations`, `fl_chart`).
**Accettazione:** ogni schermata esistente funziona in entrambi i temi, senza colori hardcoded; contrasto AA; cambio tema istantaneo e salvato.

### R1 — Restyling delle schermate esistenti (L)
Applicazione del nuovo linguaggio visivo a campagne, note, sessione, encounter, libreria SRD, impostazioni, grafo e canvas; transizioni
e microinterazioni di base. Nessun cambio funzionale.
**Accettazione:** nessuna regressione nei test; nessun frame > 16 ms nelle transizioni principali (DevTools).

### R2 — Workspace a tab e pannelli, sidebar, launcher (L)
F1, F2, F3. Tab persistenti, pannelli affiancati ridimensionabili con layout salvato per campagna, sidebar ad albero, launcher con recenti;
su mobile stack/bottom-sheet. Le route esistenti restano valide (deep link).
**Accettazione:** 3 pannelli affiancati fluidi; stato ripristinato al riavvio.

Implementati: cronologia indipendente per scheda, tre pannelli ridimensionabili,
pannello attivo nelle finestre compatte, layout salvato per campagna, cartelle
locali, filtri, selezione multipla, launcher e tipi creati di recente. Vedi
[ADR-010](decisions/ADR-010-campaign-workspace.it.md).

### R3 — Peek card, world completo, ricerca (M)
F4, F5, F6, F15. Anteprime sui link, proprietà e blocchi sulle schede world (migrazione additiva), integrazione di world in link/tag/grafo/
ricerca/export, FTS5 con libreria SRD.
**Accettazione:** nessuna perdita dati in migrazione; ricerca < 100 ms su 10k record.

Implementati: anteprime mouse/touch in sola lettura, proprietà tipizzate e
sezioni, migrazione schema v9, tag/link/grafo/canvas per il mondo, formato
campagna v3, FTS5 incluso SRD e deduplicazione delle traduzioni. Vedi
[ADR-011](decisions/ADR-011-world-knowledge-and-search.it.md) e il
[registro di verifica](REDESIGN_VALIDATION.it.md).

### R4 — Immagini e allegati (M)
F7. Picker, copia gestita nello storage, miniature, ritaglio, sfondo banner, export/import con allegati, pulizia orfani.
**Accettazione:** round-trip `.dhcampaign` identico, immagini incluse.
**Stato (2026-12-11):** picker, ritaglio, storage gestito, schema v10, pulizia orfani ed export v4 implementati e testati; sfondo banner implementato (card e dettaglio, velo con opacità da 0.80 a 0.92 verificato per leggibilità su un'immagine nel caso peggiore, in chiaro/scuro a 360 e 900 px di larghezza); dialog di ritaglio e migrazione v9 → v10 testati; il selettore file nativo non è stato provato e resta aperta una prova su telefono reale. Vedi [ADR-012](decisions/ADR-012-managed-attachments.it.md).

### R5 — Mappe con pin (L)
F8. Immagine base, pan/zoom, pin con icona/colore/etichetta, collegamento a schede con peek card, clustering, lista luoghi, mappe annidate.
**Accettazione:** 200 pin a 60 fps.
**Stato (2026-12-11):** implementata tranne mappe annidate, trascinamento dei pin e backlink delle mappe: schema v11, livello pin con painter e clustering, editor dei pin con card collegata e peek, export v5; testata (costo del clustering per 200 pin, repository, round trip, migrazione, flusso widget). Il valore di 60 fps non è stato misurato su un dispositivo. Vedi [ADR-013](decisions/ADR-013-maps-with-pins.it.md).

### R6 — Cronologia e Canvas evoluto (L)
F9, F10. Tracce colorate, eventi a pillola, cluster "+N", zoom/fit; canvas con immagini, gruppi, minimap, undo/redo.
**Accettazione:** canvas con 500 nodi fluido.
**Stato (2026-12-11):** implementata: schema v12, culling sulla vista, gruppi, immagini, ridimensionamento, minimappa, adatta vista, annulla/ripristina, cronologia con tracce, pillole, gruppi "+N", zoom/adatta, export v6; testata (storia, costo del layout per 5000 eventi, culling a 500 nodi, migrazione, round trip, widget cronologia). La fluidità non è stata misurata su un dispositivo e cronologia e canvas non sono stati provati a mano. Vedi [ADR-014](decisions/ADR-014-timeline-and-canvas.it.md).

### R7 — Revisioni, cestino, sottopagine (M)
F11, F12. Storico con diff e ripristino, soft-delete, gerarchia con breadcrumb, conteggi per categoria.
**Accettazione:** ripristino idempotente; migrazione testata.
**Stato (2026-12-11):** implementata: schema v13, revisioni con diff e ripristino, cestino con eliminazione dopo 30 giorni, sottopagine con breadcrumb, export v7; testata (finestra di fusione, limite di 50 revisioni, ripristino idempotente, cestino in elenchi e ricerca, eliminazione a cascata, regole di profondità e cicli, migrazione, round trip, import manomesso). I conteggi per categoria escludono gli elementi nel cestino. Le revisioni coprono solo note e voci del mondo; le schermate non sono state provate a mano. Vedi [ADR-015](decisions/ADR-015-revisions-trash-subpages.it.md).

### R8 — Condivisione ed export (M)
F13, F14. Export Markdown e wiki HTML read-only (hero, griglia, filtri, ricerca), contrassegno "solo GM", Vista Giocatori su finestra OS separata.
**Accettazione:** nessun contenuto "solo GM" negli export.
**Stato (2026-12-12):** zip Markdown, wiki HTML in sola lettura, flag solo GM, schema v14 ed export v8 implementati; i test verificano che contenuti solo GM e nel cestino non compaiano in nessun file prodotto. Vista Giocatori in finestra separata non fatta. Vedi [ADR-016](decisions/ADR-016-publishing-and-gm-only.it.md).

### R9 — Opzionali (M)
F16, F17. Pagina Strumenti con moduli attivabili, audio ambient locale, tour di onboarding, sparkline/heatmap Bklit-style per HP/Stress/Fear.
**Stato (2026-12-12):** moduli attivabili, tour iniziale e sparkline della Paura implementati e testati; audio ambient, heatmap PF/Stress e strumenti opzionali albero delle relazioni/radar/dizionario non fatti. Vedi [ADR-017](decisions/ADR-017-optional-tools-and-onboarding.it.md).

### R10 — Qualità e rilascio (M)
Accessibilità, golden test in entrambi i temi, profilo prestazioni su mobile basso, aggiornamento README/ARCHITECTURE/CHANGELOG IT+EN,
nuovi ADR (workspace a pannelli, sistema di temi), versione 2.0.
**Stato (2026-12-12):** README, ARCHITECTURE e CHANGELOG (EN+IT) aggiornati, ADR-009..017 scritti, rilascio 1.0.4 invece di 2.0. Golden test con confronto di pixel e profilo su mobile basso non fatti (vedi ADR-017); l'accessibilità è coperta solo dalle convenzioni esistenti di tooltip/semantica, non verificata con un audit.

## 6. Ordine e dipendenze

```
R0 ─► R1 ─► R2 ─► R3 ─► R4 ─► R5 ─► R6
                  │            └► R8
                  └► R7 ;  R2..R8 ─► R9 ─► R10
```
Primo rilascio utile: **R0 + R1** (nuova grafica e due temi, nessun rischio sui dati), poi R2 + R3.

## 7. Rischi

| Tema | Rischio / mitigazione |
|---|---|
| Doppio tema | Colori hardcoded sparsi nel codice: audit in R0, regola di lint/review "solo token". |
| Performance glass/blur | Costoso su mobile: fallback opaco e test su dispositivi bassi. |
| Tiling su schermi piccoli | Sotto ~700 px comportamento a stack. |
| Migrazioni Drift | Solo additive, con test di migrazione; formato `.dhcampaign` versionato. |
| Licenze | Nessuna copia di asset/codice dei siti di riferimento; verificare le licenze delle librerie. |
| Dipendenze | Ogni pacchetto valutato per manutenzione e peso. |
| Cloud sync | Fuori scopo; i nuovi dati avranno `updatedAt` per non precluderlo. |
