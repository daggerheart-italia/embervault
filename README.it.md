[English](README.md) | **Italiano**

# Embervault

Un compagno veloce per il GM nelle campagne di **Daggerheart**: preparazione
delle sessioni, strumenti per il gioco dal vivo e gestione della conoscenza
della campagna. Non è un tavolo virtuale (VTT).

Embervault è un'app Flutter per Windows, macOS, Android, iOS (e Linux con
supporto "best effort"). È pensata per funzionare offline: tutto vive in un
database SQLite locale e non serve alcuna connessione di rete.

## Indice

- [Funzionalità](#funzionalità)
- [Contenuti SRD e crediti](#contenuti-srd-e-crediti)
- [Per iniziare](#per-iniziare)
- [Sviluppo](#sviluppo)
- [Architettura](#architettura)
- [Decisioni di progetto](#decisioni-di-progetto)
- [Roadmap e lacune note](#roadmap-e-lacune-note)
- [Piattaforme supportate e download](#piattaforme-supportate-e-download)
- [Indice della documentazione](#indice-della-documentazione)
- [Licenza](#licenza)

## Funzionalità

- **Workspace campagna**: schede salvate, fino a tre pannelli ridimensionabili,
  cartelle, filtri e launcher con ricerca. Nelle finestre compatte compare il
  pannello attivo. Si apre dalla barra della panoramica campagna.
- **Conoscenza del mondo**: proprietà tipizzate, sezioni Markdown, tag, relazioni,
  anteprime mouse/touch e ricerca FTS5 anche nell'SRD. L'export comprende schede
  e metadati del mondo; l'organizzazione del workspace resta sul dispositivo.
- **Campagne**: crea, cambia e gestisci più campagne, ciascuna con la propria
  dashboard.
- **Note**: note in Markdown con `[[link interni]]`, tag e ricerca.
- **Modalità Sessione GM**: tracker della Paura, tracker PF/Stress/Speranza
  per ogni giocatore, blocco appunti di sessione, conti alla rovescia.
- **Libreria e Incontri**: librerie di Avversari e Ambienti (contenuti SRD
  inclusi più il tuo homebrew), costruttore di Incontri e dashboard
  dell'Incontro attivo. Nella Libreria puoi consultare il resto dell'SRD
  (classi, domini, origini, armi, armature, …).
- **Produttività**: palette comandi, scorciatoie personalizzabili,
  drag & drop, menu contestuali, ricerca globale.
- **Sistema di conoscenza**: backlink, Vista a grafo (globale e locale) e
  Story Canvas, costruiti su un grafo polimorfico di collegamenti tra entità.
- **Voci del mondo**: PNG, Luoghi e Fazioni per campagna.
- **Portabilità dei dati**: esportazione/importazione delle campagne (zip
  `.dhcampaign`) e backup locali automatici del database.
- **Vista Giocatori**: vista in sola lettura dei personaggi di una campagna,
  pensata per un secondo schermo.
- **Interfaccia in inglese e italiano**, modificabile in qualsiasi momento da
  Impostazioni > Lingua.
- **Temi chiaro e scuro**, con scelta Sistema/Chiaro/Scuro salvata in
  Impostazioni > Aspetto, riduzione delle trasparenze e galleria dei componenti.

## Contenuti SRD e crediti

Embervault include il **Daggerheart System Reference Document** (Avversari,
Ambienti, Classi, Sottoclassi, Domini, Origini, Comunità, Abilità, Armi,
Armature, Oggetti, Consumabili, Trasformazioni, Potenziamenti Motherboard), in
inglese e italiano, sotto la **Darrington Press Community Gaming License
(DPCGL)**.

Attribuzione obbligatoria (mostrata anche nell'app in Libreria > Informazioni;
il testo è volutamente in inglese, perché è la formulazione richiesta dalla
licenza):

> This product includes materials from the Daggerheart System Reference
> Document, © Critical Role, LLC, under the terms of the Darrington Press
> Community Gaming License. More information at www.daggerheart.com.

Tutto ciò che va oltre l'SRD (il manuale completo, l'artwork ufficiale, gli
homebrew di terze parti) non viene mai incluso: aggiungi invece i tuoi
Avversari/Ambienti homebrew per ciascuna campagna. Embervault non è affiliato
né approvato da Darrington Press o Critical Role.

## Per iniziare

Richiede Flutter 3.47+ (canale stable).

```
flutter pub get
dart run build_runner build -d   # rigenera il codice Drift/Riverpod
flutter run -d windows           # oppure macos / linux / chrome / un dispositivo collegato
```

## Sviluppo

```
flutter analyze
flutter test
```

Esegui `dart run build_runner watch -d` mentre modifichi `lib/data/db/**` o
qualsiasi file annotato con `@riverpod`, così il codice generato resta
sincronizzato. Dopo aver modificato `lib/l10n/*.arb`, esegui
`flutter gen-l10n`.

## Architettura

Dettagli completi: [`ARCHITECTURE.it.md`](ARCHITECTURE.it.md). In sintesi:

- **Livelli**: Presentazione (widget Flutter, per feature) →
  Applicazione/Dominio (entità, interfacce dei repository) → Dati
  (implementazioni dei repository, DAO Drift, storage su file) →
  Infrastruttura (window_manager, path_provider, logging). Il codice è
  organizzato per feature: `lib/app`, `lib/core`, `lib/shared`,
  `lib/features/<feature>/{domain,data,presentation}`.
- **Stato**: Riverpod. Provider scritti a mano per la semplice dependency
  injection; codegen `@riverpod` per i notifier delle feature con logica vera.
- **Navigazione**: go_router (`StatefulShellRoute.indexedStack`) con un
  `AdaptiveShell` scritto a mano (rail su desktop/tablet, navigazione in basso
  su telefono).
- **Persistenza**: un unico database Drift/SQLite, schema versionato con
  migrazioni e test di migrazione (`drift_schemas/`).
- **Grafo delle entità**: le tabelle generiche `EntityLink` ed `EntityTag`
  collegano qualsiasi entità a qualsiasi altra; alimentano backlink e Vista a
  grafo.
- **Ricerca**: semplice `LIKE` SQL, limitata per feature (la ricerca globale
  copre Campagne, Note, Personaggi e Incontri).

## Decisioni di progetto

Le motivazioni delle principali scelte tecniche sono registrate come
Architecture Decision Record in [`docs/decisions/`](docs/decisions/). Sintesi
di ciascuna:

| ADR | Decisione | Perché |
| --- | --- | --- |
| [001](docs/decisions/ADR-001-persistence.it.md) | **Drift (SQLite)** per la persistenza. | Storage relazionale offline-first su tutte e cinque le piattaforme, con migrazioni di prima classe. Scartati Isar (release stabile ferma da 3 anni), ObjectBox (poco adatto alle query relazionali sul grafo) e sqflite grezzo (nessuno strumento di migrazione). Richiede il codegen `build_runner`. |
| [002](docs/decisions/ADR-002-single-shared-database.it.md) | **Un solo database condiviso**; ogni tabella legata a una campagna ha un `campaignId`. | Un solo file da salvare, ricerca tra campagne banale, foreign key e cascade normali. L'export per campagna è un filtro su `campaignId`. Costo: una futura sync dovrà lavorare a livello di riga e ogni nuova tabella di campagna deve ricordarsi il `campaignId`. |
| [003](docs/decisions/ADR-003-polymorphic-entity-graph.it.md) | **`EntityLink`/`EntityTag` polimorfici** invece di tabelle di join per ogni coppia. | Qualsiasi entità può riferirsi a qualsiasi altra senza un'esplosione combinatoria di tabelle; è la base di backlink e Vista a grafo. Costo: nessuna foreign key a livello di database tra tipi diversi (l'integrità è garantita da repository e test); `entity_types.dart` è di fatto append-only. |
| [004](docs/decisions/ADR-004-state-management-and-window.it.md) | **Riverpod, go_router, window_manager**; shell adattiva scritta a mano. | DI sicura a compile-time che si sposa con gli stream di Drift; routing ufficiale adatto alla navigazione multi-sezione persistente; stato della finestra desktop e supporto multi-monitor. Scartati Bloc/GetX e `flutter_adaptive_scaffold` (discontinuato). Lezione: verificare lo stato di manutenzione di ogni dipendenza su pub.dev prima di aggiungerla. |
| [005](docs/decisions/ADR-005-internationalization.it.md) | **`gen-l10n` di Flutter** con file ARB (`app_en.arb` come template, `app_it.arb`). | Soluzione ufficiale, nessuna dipendenza extra; aggiungere una lingua significa aggiungere un file ARB. Al primo avvio un selettore di lingua blocca l'app al livello del widget radice (nessun lampo nella lingua sbagliata). Ogni stringa visibile deve passare da `AppLocalizations`; i layout devono tollerare traduzioni più lunghe. |
| [006](docs/decisions/ADR-006-bundling-daggerheart-srd.it.md) | **Includere il dataset JSON dell'SRD** come asset in `assets/srd/`, importato al primo avvio. | La DPCGL consente espressamente di riprodurre meccaniche e statistiche dell'SRD in strumenti di terze parti, con attribuzione e senza "Daggerheart" nel titolo dell'app (da qui "Embervault"). Avversari e Ambienti hanno tabelle vere (`source = builtin`/`homebrew`); tutto il resto va in un'unica tabella generica `SrdReferenceEntries`. L'importatore è idempotente e non sovrascrive mai l'homebrew. Manuali a pagamento, artwork ufficiale e homebrew di terzi non vengono mai usati. |
| [007](docs/decisions/ADR-007-sync-and-player-view-groundwork.it.md) | **Solo le fondamenta della sync**: un'interfaccia `SyncService` con `LocalOnlySyncService`, più una Vista Giocatori in sola lettura. | Stato onesto in Impostazioni > Sync invece di un backend giocattolo da buttare. Volutamente *non* fatto: nessuna colonna `updatedAt` su tutte le tabelle, nessuna sync di rete, nessuna finestra OS separata per la Vista Giocatori. |
| [008](docs/decisions/ADR-008-i18n-adversaries-environments.it.md) | **Separare meccanica e testo localizzato** per dati SRD, Avversari, Ambienti e homebrew. | Cambiare lingua non deve mai toccare un incontro preparato o in corso (PF, Stress, condizioni e nomi personalizzati restano). ID canonici deterministici per l'SRD, import ETL idempotente in due passaggi con versioning, garbage collection che protegge gli incontri salvati, ricerca bilingue con alias inglesi e formato di export campagna v2 che ricollega i contenuti builtin tramite ID canonico. Implementato come schema v6 + v7. |
| [009](docs/decisions/ADR-009-design-system-and-appearance.it.md) | **Un solo design system per entrambi i temi**: estensione di tema `AppPalette` più token di spaziatura/raggi/movimento; `AppearanceController` salva la modalità del tema. | Chiaro e scuro condividono le stesse specifiche dei componenti; niente font di rete (offline), niente `flutter_animate`/`animations`/`fl_chart` finché non servono. Sfocatura solo su finestre desktop; rispettate le preferenze di movimento ridotto e trasparenza. |
| [010](docs/decisions/ADR-010-campaign-workspace.it.md) | **Workspace per campagna additivo**, con schede e fino a tre pannelli ridimensionabili, salvato per campagna. | Le route esistenti restano valide; ogni scheda mantiene il proprio stato di navigazione. Le cartelle sono un'organizzazione locale per dispositivo e non toccano gli export. |
| [011](docs/decisions/ADR-011-world-knowledge-and-search.it.md) | **Metadati del mondo (schema v9) e ricerca FTS5 derivata** su contenuti di campagna e SRD. | Le voci del mondo entrano in tag, collegamenti, grafo ed export (formato campagna v3, i precedenti restano leggibili). L'indice FTS è ricostruibile, escluso dagli export, e il testo utente non può iniettare sintassi FTS. |

## Roadmap e lacune note

Vedi [`ROADMAP.it.md`](ROADMAP.it.md). Le milestone originali (0–8) sono
completate, ma questo non significa che l'app sia completa. Lacune note:

- **Immagini delle carte** (carte dominio, sottoclassi, origini, comunità,
  trasformazioni): non ancora disponibili. Restano aperte le questioni
  "incluse nell'app o scaricate" e i termini di ridistribuzione di Darrington
  Press.
- **Nessuna sync cloud.** Esiste solo l'interfaccia `SyncService`; i dati non
  lasciano mai il dispositivo. Un vero backend richiede anche colonne
  `updatedAt` sulla maggior parte delle tabelle e un progetto di risoluzione
  dei conflitti.
- **Vista Giocatori**: sola lettura, solo personaggi, nella stessa finestra
  (nessuna finestra OS separata, nessuna rete).
- **Nessuna immagine/allegato**: `Campaigns.bannerImagePath` e
  `Characters.portraitPath` esistono nello schema ma nessuna funzione li
  imposta, quindi l'export delle campagne non include allegati.
- **Copertura SRD**: riflette l'SRD 1.x; l'SRD 2.0 non è incluso.

## Piattaforme supportate e download

Windows, macOS, Android e iOS sono target di prima classe. Linux è supportato
con approccio "best effort", in linea con l'attuale maturità degli strumenti
desktop Linux di Flutter.

I binari precompilati per ogni piattaforma sono allegati alle
[GitHub Releases](../../releases).

## Indice della documentazione

Ogni documento è disponibile in inglese e in italiano.

| Documento | English | Italiano |
| --- | --- | --- |
| Readme | [README.md](README.md) | [README.it.md](README.it.md) |
| Architettura | [ARCHITECTURE.md](ARCHITECTURE.md) | [ARCHITECTURE.it.md](ARCHITECTURE.it.md) |
| Roadmap | [ROADMAP.md](ROADMAP.md) | [ROADMAP.it.md](ROADMAP.it.md) |
| Piano di redesign | [REDESIGN_MILESTONES.md](docs/REDESIGN_MILESTONES.md) | [REDESIGN_MILESTONES.it.md](docs/REDESIGN_MILESTONES.it.md) |
| Validazione del redesign | [REDESIGN_VALIDATION.md](docs/REDESIGN_VALIDATION.md) | [REDESIGN_VALIDATION.it.md](docs/REDESIGN_VALIDATION.it.md) |
| Piano di rilascio della lavagna incontri | [ENCOUNTER_BOARD_RELEASE_PLAN.md](docs/ENCOUNTER_BOARD_RELEASE_PLAN.md) | [ENCOUNTER_BOARD_RELEASE_PLAN.it.md](docs/ENCOUNTER_BOARD_RELEASE_PLAN.it.md) |
| Changelog | [CHANGELOG.md](CHANGELOG.md) | [CHANGELOG.it.md](CHANGELOG.it.md) |
| Note di terze parti | [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) | [THIRD_PARTY_NOTICES.it.md](THIRD_PARTY_NOTICES.it.md) |
| ADR-001 Persistenza | [en](docs/decisions/ADR-001-persistence.md) | [it](docs/decisions/ADR-001-persistence.it.md) |
| ADR-002 Database unico condiviso | [en](docs/decisions/ADR-002-single-shared-database.md) | [it](docs/decisions/ADR-002-single-shared-database.it.md) |
| ADR-003 Grafo polimorfico delle entità | [en](docs/decisions/ADR-003-polymorphic-entity-graph.md) | [it](docs/decisions/ADR-003-polymorphic-entity-graph.it.md) |
| ADR-004 Gestione dello stato e finestra | [en](docs/decisions/ADR-004-state-management-and-window.md) | [it](docs/decisions/ADR-004-state-management-and-window.it.md) |
| ADR-005 Internazionalizzazione | [en](docs/decisions/ADR-005-internationalization.md) | [it](docs/decisions/ADR-005-internationalization.it.md) |
| ADR-006 Inclusione dell'SRD | [en](docs/decisions/ADR-006-bundling-daggerheart-srd.md) | [it](docs/decisions/ADR-006-bundling-daggerheart-srd.it.md) |
| ADR-007 Sync e Vista Giocatori | [en](docs/decisions/ADR-007-sync-and-player-view-groundwork.md) | [it](docs/decisions/ADR-007-sync-and-player-view-groundwork.it.md) |
| ADR-008 i18n dei dati SRD | [en](docs/decisions/ADR-008-i18n-adversaries-environments.md) | [it](docs/decisions/ADR-008-i18n-adversaries-environments.it.md) |
| ADR-009 Design system e aspetto | [en](docs/decisions/ADR-009-design-system-and-appearance.md) | [it](docs/decisions/ADR-009-design-system-and-appearance.it.md) |
| ADR-010 Workspace per campagna | [en](docs/decisions/ADR-010-campaign-workspace.md) | [it](docs/decisions/ADR-010-campaign-workspace.it.md) |
| ADR-011 Conoscenza del mondo e ricerca | [en](docs/decisions/ADR-011-world-knowledge-and-search.md) | [it](docs/decisions/ADR-011-world-knowledge-and-search.it.md) |
| ADR-012 Allegati gestiti | [en](docs/decisions/ADR-012-managed-attachments.md) | [it](docs/decisions/ADR-012-managed-attachments.it.md) |
| ADR-013 Mappe con pin | [en](docs/decisions/ADR-013-maps-with-pins.md) | [it](docs/decisions/ADR-013-maps-with-pins.it.md) |
| ADR-014 Cronologia e canvas | [en](docs/decisions/ADR-014-timeline-and-canvas.md) | [it](docs/decisions/ADR-014-timeline-and-canvas.it.md) |
| ADR-015 Revisioni, cestino, sottopagine | [en](docs/decisions/ADR-015-revisions-trash-subpages.md) | [it](docs/decisions/ADR-015-revisions-trash-subpages.it.md) |
| ADR-016 Pubblicazione e solo GM | [en](docs/decisions/ADR-016-publishing-and-gm-only.md) | [it](docs/decisions/ADR-016-publishing-and-gm-only.it.md) |
| ADR-017 Strumenti opzionali e tour | [en](docs/decisions/ADR-017-optional-tools-and-onboarding.md) | [it](docs/decisions/ADR-017-optional-tools-and-onboarding.it.md) |

## Licenza

Il codice sorgente di Embervault è [sotto licenza MIT](LICENSE). I contenuti
dell'SRD di Daggerheart inclusi (DPCGL), il nome e il
logo di Embervault e le dipendenze di terze parti sono coperti separatamente:
vedi [`THIRD_PARTY_NOTICES.it.md`](THIRD_PARTY_NOTICES.it.md).
