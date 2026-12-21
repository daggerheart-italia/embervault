[English](ARCHITECTURE.md) | **Italiano**

# Architettura

Embervault è un'app Flutter per Windows/macOS/Linux/Android/iOS. Questo
documento descrive la struttura del codice; vedi `docs/decisions/` per le
motivazioni dietro le singole scelte e `ROADMAP.it.md` per cosa viene rilasciato
e quando.

## Workspace e conoscenza

Il workspace aggiuntivo assegna un navigatore indipendente a ogni scheda visitata
e conserva gli editor nascosti. Le impostazioni locali salvano layout e cartelle
per campagna; nelle finestre compatte rimane un pannello attivo. Vedi
[ADR-010](docs/decisions/ADR-010-campaign-workspace.it.md).

Lo schema v9 aggiunge proprietà tipizzate e sezioni alle schede del mondo.
I trigger SQLite aggiornano un indice FTS5 ricostruibile su campagna e SRD.
Il formato campagna v3 esporta i metadati del mondo, escludendo l'indice derivato.
Lookup reattivi alimentano link, etichette di grafo/canvas e anteprime in sola
lettura. Vedi [ADR-011](docs/decisions/ADR-011-world-knowledge-and-search.it.md).

## Livelli

```
Presentation (Flutter widgets, per feature)
        |
Application/Domain (entities, repository interfaces, use cases)
        |
Data (repository implementations, Drift DAOs, file storage)
        |
Infrastructure (window_manager, path_provider, logging)
```

La UI non parla mai direttamente con Drift. Un `ConsumerWidget` legge un
provider Riverpod; il provider (un `Notifier`/`AsyncNotifier` per tutto ciò che
ha un comportamento, un semplice `Provider` per la DI semplice) chiama un
repository; il repository è l'unico componente che importa `data/db`.

## Aspetto e presentazione

I temi pergamena chiaro e inchiostro scuro condividono i colori semantici di
`AppPalette`, spaziature, raggi e animazioni finite in `core/theme`.
`AppearanceController` salva tema e trasparenze nello store esistente.
`shared/widgets/design_system.dart` fornisce workspace, card, pannelli glass,
ricerca, stati vuoti/caricamento e sfondi dei canvas. Solo le viste spaziali
usano tutta la larghezza. Blur limitato ai pannelli desktop; mobile, contrasto
elevato e movimento ridotto usano superfici opache. Vedi
[ADR-009](docs/decisions/ADR-009-design-system-and-appearance.it.md).

I test visivi visitano le route a 375 e 1280 pixel logici in entrambi i temi.
Impostando `EMBERVAULT_SCREENSHOTS=1` prima di `flutter test` si salvano immagini
in `build/redesign`. `flutter run --profile -d windows -t
tool/redesign_profile.dart` misura le transizioni a caldo con un workspace
isolato in memoria e salva i tempi del motore in `build/redesign/profile-desktop.json`.
Con `--dart-define=COMPACT_PREVIEW=true` usa una finestra di dimensione telefono;
non sostituisce una misura su GPU mobile fisica.

## Modello di archiviazione

Un singolo database SQLite (tramite Drift) sostiene l'intera app — non un file
per campagna. Ogni tabella che appartiene a una campagna ha una colonna
`campaignId`. Vedi ADR-002 per il perché, e per la mitigazione che mantiene
possibile una successiva suddivisione per campagna.

Gli allegati (immagini, ritratti, mappe) sono salvati come file nella directory
di supporto dell'app e referenziati per percorso dal DB; non sono salvati come
BLOB.

## Convenzioni sui provider

- `Provider`/`StateProvider` scritti a mano per le dipendenze semplici e senza
  family: il database, il logger, lo store delle impostazioni, il window
  manager. Nessun codegen necessario, nessun beneficio a usarlo.
- `@riverpod` (`riverpod_generator`) per i notifier di feature con un vero
  comportamento — introdotto a partire dalla feature Campagne (Milestone 1).

Non riportare i semplici provider di DI al codegen solo per coerenza; la
divisione è intenzionale.

## Internazionalizzazione

`AppLocalizations` (generata da `lib/l10n/app_*.arb` tramite `flutter
gen-l10n`, vedi ADR-005) è l'unica fonte di stringhe visibili all'utente —
i widget in `presentation/` non devono scrivere direttamente `Text('...')`. Per
aggiungere una stringa: aggiungi la chiave a `lib/l10n/app_en.arb` (con
segnaposto/plurali nella sintassi ICU `{count, plural, ...}` se necessario),
aggiungi la stessa chiave a ogni altro `app_*.arb`, poi esegui `flutter
gen-l10n` (oppure `flutter pub get`, che lo esegue automaticamente). Per
aggiungere una lingua: aggiungi un file `app_<code>.arb` e una voce con il nome
nativo in `nativeLanguageNames`
(`features/settings/presentation/locale_controller.dart`) — nient'altro cambia.

`LocaleController` (`features/settings/presentation/locale_controller.dart`)
mantiene il `Locale` scelto (`null` finché l'utente non ne ha scelto uno).
`EmbervaultApp` mostra `LanguagePickerScreen` al posto del router finché è
`null` — solo al primo avvio, bloccato alla radice anziché raggiunto tramite
routing. Impostazioni > Lingua richiama poi lo stesso controller.

## Navigazione

`go_router` con un unico `StatefulShellRoute.indexedStack` al livello
principale, così lo stato dei rami (posizione di scorrimento, stato dei form)
sopravvive al cambio di sezione. La shell stessa è `AdaptiveShell`
(`lib/shared/widgets/adaptive_shell.dart`), che mostra uno di tre layout in
base a `Breakpoints.formFactorOf`:

- **desktop** (>=1024px): `NavigationRail` esteso + area di lavoro
- **tablet** (600-1024px): `NavigationRail` con sole icone + area di lavoro
- **telefono** (<600px): `NavigationBar` in basso + area di lavoro a schermo
  intero

Aggiungere una nuova sezione di primo livello significa aggiungere uno
`StatefulShellBranch` e un `AdaptiveDestination`; la shell stessa non cambia.

## Struttura delle cartelle

```
lib/
  app/                # MaterialApp.router, router config
  core/                # theme, logging, window management, constants, storage
  shared/              # cross-feature widgets, hotkeys
  data/db/             # Drift database, tables, migrations
  features/
    campaigns/
      data/            # repository impl, DAOs (added when the feature needs them)
      domain/          # entities, repository interfaces
      presentation/    # screens, widgets
    settings/
    ...
```

Una feature ottiene solo le sotto-cartelle di cui ha effettivamente bisogno — una
schermata segnaposto non ha bisogno di una cartella `domain/`.

## Il grafo polimorfico delle entità

`EntityLink` (source_type, source_id, target_type, target_id) è il modo in cui
PNG, luoghi, fazioni, note, sessioni, incontri, ecc. si referenziano a vicenda,
ed è la base per i backlink e per la futuro Grafo della Conoscenza. `EntityTag` segue la
stessa forma per i tag. Le stringhe dei tipi sono fissate in
`core/constants/entity_types.dart` (vedi ADR-003) — non scriverle mai a mano
direttamente nel codice.

## Funzionalità trasversali: EntityLink e Tag

`features/entity_links` e `features/tags` contengono repository generici
(`EntityLinkRepository`, `TagRepository`) che operano su coppie `(entityType,
entityId)` anziché sulle tabelle di una feature specifica. Le Note sono il
primo consumatore, ma nulla qui è specifico delle Note — PNG, Luoghi, Incontri
ecc. chiameranno esattamente gli stessi repository una volta che esisteranno,
senza alcuna modifica allo schema o ai repository. Non duplicare questa logica
dentro una nuova feature; importa invece questi repository.

## Note: compromessi su ricerca e rendering

- La **ricerca nell'elenco note** mantiene `LIKE` SQL su titolo/contenuto in
  `NoteRepositoryDrift.watchSearch`. La ricerca globale usa l'indice FTS5
  introdotto in R3, incluse voci del mondo e libreria SRD.
- Il **rendering dell'anteprima** (`features/notes/presentation/note_preview.dart`)
  è un piccolo renderer artigianale riga per riga (titoli, elenchi puntati,
  caselle di controllo, grassetto/corsivo, `[[wikilinks]]` cliccabili), non un
  motore Markdown completo. È stata una scelta di perimetro deliberata: la
  milestone Note del brief riguarda la cattura rapida e il collegamento, non il
  rendering WYSIWYG avanzato. Se un supporto Markdown più ricco diventasse una
  richiesta reale, sostituisci questo renderer senza toccare l'editor,
  l'autosalvataggio, la sincronizzazione dei wikilink o la logica di
  tag/backlink che lo circonda.

## Sessione GM: Paura, Personaggi, Conti alla rovescia

- La **Paura** vive in `Campaigns.fear` (a livello di campagna, persiste tra le
  sessioni — la Paura di Daggerheart è una risorsa del GM, non per sessione),
  con una traccia di audit `FearHistory`. Nessun limite specifico delle regole
  è scritto nel codice; `CampaignRepository.adjustFear` limita a un generoso
  `0..999` unicamente per mantenere sensata la UI, non per codificare una
  regola ufficiale.
- Le **condizioni dei personaggi** riutilizzano il sistema generico di tag
  (`EntityTagsEditor` rispetto a `EntityTypes.character`) anziché un modello di
  condizioni su misura — stesso ragionamento della nota trasversale su
  EntityLink/Tag qui sopra.
- Lo schema dei **Conti alla rovescia** include un `CountdownType` `timer` per
  un futuro conto alla rovescia in tempo reale, ma la UI di creazione offre
  oggi solo `numeric`/`segmented` — un vero timer a orologio richiede un
  ticking consapevole del ciclo di vita dell'app che non valeva il rischio per
  questa milestone. Aggiungerlo in seguito tocca solo la feature dei conti alla
  rovescia, non lo schema.
- **Query one-shot vs. stream reattivo**: `SessionRepository.start` verifica
  l'esistenza di una sessione attiva con un semplice `getSingleOrNull()`, non
  con `watchActiveForCampaign(...).first`. Quest'ultimo sembrava equivalente ma
  non lo è: quando un widget detiene già una sottoscrizione `ref.watch` attiva
  alla stessa identica query, prendere `.first` su una seconda istanza di quella
  stessa query reattiva, in pratica, la lasciava senza un valore. Regola
  pratica: usa una query one-shot per un controllo puntuale nel tempo; riserva
  `.watch()` ai valori a cui un widget deve rimanere sottoscritto.

## Libreria: contenuti SRD inclusi

Vedi ADR-006 per la base giuridica (Darrington Press Community Gaming
License). Dal punto di vista architetturale:

- `Adversaries` ed `Environments` sono tabelle di prima classe (`campaignId`
  nullable: `null` = libreria globale, valorizzato = homebrew di campagna)
  perché portano uno stato di runtime attivo una volta che esistono gli
  Incontri. Tutto il resto del materiale incluso (classi, sottoclassi, domini,
  origini, comunità, abilità, armi, armature, oggetti, consumabili,
  trasformazioni, potenziamenti motherboard) vive in un'unica tabella generica
  `SrdReferenceEntries` (`category`/`locale`/`name`/`dataJson`) mostrata
  tramite la vista generica chiave/valore di `SrdReferenceDetail` — oggi nulla
  di programmatico legge singolarmente quei campi, quindi una tabella su misura
  per ogni categoria sarebbe struttura senza un consumatore.
- `SrdImportService` popola entrambe da `assets/srd/*.json` al primo avvio
  (tracciato tramite l'impostazione `srd.importedVersion`, così non viene
  rieseguito inutilmente, e rieseguirlo non duplica mai le righe né tocca
  l'homebrew — le scritture builtin sono upsert con chiave sul nome, e le righe
  di riferimento la cui voce è stata rinominata o rimossa dal JSON incluso
  vengono eliminate dopo la scrittura di ogni categoria). Impostazioni > Dati >
  "Aggiorna contenuti SRD" richiama `forceReimport`, che rilegge i file inclusi
  indipendentemente dalla versione memorizzata — per recepire un file di
  traduzione modificato senza attendere un aumento di versione. `main.dart` e
  il pulsante nelle Impostazioni costruiscono il servizio tramite lo stesso
  `srdImportServiceProvider` (`features/srd_import/srd_import_providers.dart`).
- **Gli avversari/ambienti builtin usano id canonici deterministici**
  (`srd:adversary:<slug>` / `srd:environment:<slug>`, ADR-008 §2), così un
  incontro può referenziare un avversario SRD tra installazioni diverse senza
  una ricerca di id per singola installazione. Le righe homebrew mantengono un
  UUID casuale.
- **La garbage collection avviene dentro la transazione di importazione**
  (ADR-008 §4). Dopo aver scritto il dataset, `SrdImportService` riconcilia le
  righe builtin che non sono più nel JSON incluso a tre livelli: uno slug
  elencato nella mappa degli alias (`slugAliases`, vuota di default e
  iniettabile per i test) ha ogni riferimento migrato al nuovo id e viene poi
  eliminato definitivamente; un orfano non referenziato viene eliminato
  definitivamente; un orfano ancora referenziato viene **ritirato
  logicamente** — marcato `is_archived` (schema v7) in modo che scompaia dalla
  libreria ma sopravviva per gli incontri salvati. Le righe che tornano nel
  dataset vengono riattivate. Le query di libreria/selettore/ricerca globale
  filtrano `is_archived = 0`; `watchById` resta non filtrato, così gli
  incontri esistenti risolvono ancora un avversario ritirato. L'azione separata
  "Pulisci voci SRD duplicate" nelle Impostazioni
  (`findLegacyDuplicates`/`reconcileLegacyDuplicates`) è ciò che migra e
  rimuove i duplicati legacy con UUID casuale lasciati dall'importatore
  precedente ad ADR-008. Nessun badge "Legacy" viene ancora mostrato — la riga
  continua semplicemente a funzionare e resta fuori dalla libreria.
- **Ancora un tranello nei test**: un widget test che tocca il pulsante
  "Aggiorna contenuti SRD" e prova ad attendere la *vera* importazione (migliaia di
  query sequenziali) tramite `pumpAndSettle`/`pump()` temporizzati/`runAsync`
  non ha mai osservato il completamento in modo affidabile — il pulsante mostra
  anche un `CircularProgressIndicator` indeterminato mentre è in esecuzione, il
  che da solo rende inutilizzabile `pumpAndSettle` (non smette mai di
  pianificare frame). Il test sostituisce invece `srdImportServiceProvider` con
  una sottoclasse il cui `forceReimport` è un no-op, verificando solo che il
  pulsante lo chiami e reagisca al risultato. La *correttezza* dell'importazione
  resta coperta dai test semplici (non widget) in
  `srd_import_service_test.dart`.
- La schermata Libreria (navigazione di primo livello, non limitata a una
  specifica route di campagna) unisce le voci globali con la campagna
  attualmente attiva (`activeCampaignControllerProvider`). Senza ancora alcuna
  campagna attiva, passa `''` come id di campagna — sicuro, perché nessuna
  campagna reale ha un id vuoto, quindi la metà homebrew della query non trova
  nulla e compaiono solo le voci globali.
- **Un'unica barra di tab piatta e scorrevole** — Avversari, Ambienti, ogni
  categoria di riferimento SRD, Info — non una tab "Riferimento" che
  annida un proprio selettore di categoria. Un GM che cerca "Armi" o "Domini"
  non dovrebbe passare prima da un sotto-menu.
- **I corpi delle tab vengono costruiti in modo lazy** (`_LazyTab` in
  `library_screen.dart`). `TabBarView` di norma costruisce subito tutti i
  figli; con ~15 tab che aprono ciascuna una propria query Drift attiva, ciò
  significava ~14 query reattive che partivano tutte insieme al primo frame —
  un widget test che girava in ~1s prima dell'esistenza di questa schermata ha
  impiegato **oltre 10 minuti** dopo (confermato, non stimato). `_LazyTab`
  costruisce il contenuto di una tab solo la prima volta che viene selezionata,
  poi lo mantiene vivo (tramite `AutomaticKeepAliveClientMixin`) così tornando
  indietro non si perde lo stato di scorrimento/ricerca. Regola pratica: non
  lasciare mai che un `TabBarView`/`PageView` costruisca subito molti fratelli
  che aprono ciascuno un proprio stream Drift — usa la costruzione lazy se il
  numero di tab supera una manciata.
- **Tranello nei test**: eseguire `SrdImportService.importAll()` (migliaia di
  query one-shot sequenziali) dentro il corpo di un `testWidgets` — soprattutto
  prima del primo `pumpWidget` — si è bloccato indefinitamente in pratica
  (confermato dal tempo CPU quasi nullo del processo bloccato, non solo
  lentezza). I widget test che necessitano di dati di libreria popolano invece
  un paio di voci rappresentative direttamente tramite i repository; il
  percorso di importazione completo è coperto da un `test()` semplice (non
  widget) in `srd_import_service_test.dart`, dove gira in circa un secondo.

## Incontri: builder e dashboard dell'Incontro attivo

- Due tabelle: `Encounters` (campi di preparazione — nome, descrizione, tier,
  ambiente, obiettivi, note, ricompense, stato) ed `EncounterAdversaries` (una
  riga per *istanza* di avversario in un incontro: quale template, un nome
  personalizzato opzionale per i duplicati numerati, PF/Stress correnti, flag
  sconfitto, ordine). La tabella delle istanze esiste perché un incontro può
  contenere più copie dello stesso template di avversario, ciascuna danneggiata
  indipendentemente — cosa che non si può rappresentare con la sola chiave
  esterna.
- `EncounterAdversaryView` (livello domain) è un join in sola lettura di una
  riga di `EncounterAdversaries` con il suo template di `Adversaries`, calcolato
  in `EncounterRepositoryDrift.watchAdversaries` tramite un `innerJoin` — il
  livello di presentazione non ha mai bisogno di sapere che la divisione esiste.
- `duplicateAdversary` numera i cloni a partire dal conteggio esistente per quel
  template ("Raider", "Raider #2", ...) e riporta PF/Stress al massimo del
  template — un clone parte da zero, non eredita il danno dell'originale.
- Le condizioni su un'istanza di avversario attiva riutilizzano il sistema
  generico di tag (`EntityTagsEditor` rispetto a
  `EntityTypes.encounterAdversary`), lo stesso schema delle condizioni dei
  Personaggi — vedi la nota trasversale su EntityLink/Tag qui sopra.
  `encounterAdversary` è un tipo di entità distinto da `adversary` (il
  template) proprio perché le condizioni etichettano l'istanza attiva, non il
  template da cui è stata copiata.
- `setEnvironment` è un metodo di repository separato da `update`, che accetta
  un id nullable, perché i parametri opzionali di `update` non possono
  distinguere "lascia invariato" da "svuota il campo" — l'azione "Clear
  selection" del selettore dell'ambiente ha bisogno della seconda.
- L'editor dell'incontro (`EncounterEditorScreen`) combina i campi di
  preparazione e il tracciamento degli avversari attivi in un'unica schermata
  anziché dividere "builder" e "dashboard" in route separate — un GM che passa
  dalla preparazione alla conduzione dello scontro non dovrebbe dover navigare
  da nessuna parte, basta toccare "Start".
- **Tranello nei test**: un widget test che verificava il nome dell'incontro
  tramite `find.widgetWithText(TextField, 'New encounter')` falliva con "found 2
  widgets" — entrambi i candidati riportavano la stessa identica istanza di
  `TextEditingController` e `State`, quindi sembra una stranezza di un
  `SliverAppBar` con `pinned: true` anziché un vero campo duplicato. Risolto
  assegnando una `Key` (`encounterNameField`) al campo titolo e leggendo
  direttamente il testo del suo controller invece di cercare per contenuto
  testuale — una regola generale per qualsiasi campo che si trovi nel titolo di
  un `SliverAppBar` fissato.


## Produttività: tavolozza comandi, ricerca globale, scorciatoie, drag & drop, menu contestuali

- **La tavolozza comandi e la ricerca globale sono la stessa schermata**
  (`shared/command_palette/command_palette.dart`, aperta tramite
  `showCommandPalette`), seguendo il modello di VS Code invece di costruire
  due UI separate per quella che in fondo è un'unica azione "trova e vai":
  con la query vuota mostra un breve elenco di comandi globali (navigare in
  Libreria/Impostazioni, attivare il schermo intero), digitando invece cerca.
- **La ricerca globale è limitata a Campagne/Note/Personaggi/Incontri**
  (`features/global_search`) — le entità a cui un GM salta davvero durante
  la sessione. Deliberatamente non cerca anche nella Libreria
  (Avversari/Ambienti/riferimento SRD), che ha già una propria ricerca per
  scheda; indicizzarla una seconda volta qui non valeva l'ampliamento di
  ambito. `GlobalSearchRepositoryDrift` esegue una query `LIKE` per ogni
  tipo di entità e aggiunge il nome della campagna di appartenenza come
  sottotitolo, così un risultato di una campagna in cui il GM non si trova
  al momento resta comunque chiaro.
- **La personalizzazione delle scorciatoie è deliberatamente limitata alle
  azioni indipendenti dal contesto** (`AppShortcutId.commandPalette`,
  `.toggleFullscreen`) — una scorciatoia come "nuova nota" dovrebbe sapere
  quale campagna/schermata è attiva, cosa che il wrapper globale
  `Shortcuts`/`Actions` in `AppShortcuts` non sa ancora esprimere. Le
  associazioni sono risolte da `ShortcutSettingsController` (predefinite,
  salvo override in `LocalSettingsStore` sotto `shortcuts.v1`) e modificate
  da Impostazioni > Scorciatoie.
  - **Insidia**: `SingleActivator` non fa l'override di `==`/`hashCode` (lo
    fa solo `KeySet`, nel sorgente dell'SDK Flutter) — due activator
    strutturalmente identici costruiti separatamente (ad es. uno decodificato
    dalle impostazioni, uno appena catturato dal dialog di riassegnazione)
    non sono mai `==`. Sia il rilevamento dei conflitti sia i test hanno
    bisogno dell'helper `activatorsMatch` di `shortcut_codec.dart` al posto
    dell'operatore integrato. Un test scritto direttamente su `==` può
    comunque passare per caso, perché Dart canonicalizza le espressioni
    `const` identiche nella stessa istanza — scrivi il test con un activator
    appena costruito (non const, non riutilizzato) per esercitare davvero il
    confronto strutturale.
  - Mostrare un dialog (la tavolozza) da un'azione da tastiera globale richiede
    un `BuildContext` *discendente* del `Navigator` del router —
    il `context` di `AppShortcuts` non lo è, perché il `builder` di
    `MaterialApp.router` lo avvolge *attorno* al router.
    `core/navigation/root_navigator_key.dart` esiste unicamente per dare a
    quell'azione un context valido tramite `rootNavigatorKey.currentContext`.
- Il **drag & drop** è limitato al riordino degli avversari all'interno di un
  Incontro attivo (ordine di turno/iniziativa) — l'unica lista dell'app in
  cui l'ordinamento manuale è davvero stato di gioco significativo, non solo
  cosmetico. `EncounterRepository.reorderAdversaries` riscrive `sortOrder`
  secondo l'ordine di id fornito in un'unica scrittura batch. La lista usa
  `ReorderableListView` (non `ReorderableListView.builder`) con
  `shrinkWrap: true` e `NeverScrollableScrollPhysics`, incorporata come un
  singolo elemento nel `CustomScrollView` dell'editor — una sezione
  riordinabile fissa e non scorrevole dentro una pagina scorrevole più lunga.
  Usa il più recente callback `onReorderItem` (non il deprecato
  `onReorder`): a differenza di `onReorder`, adegua già `newIndex`
  all'elemento rimosso in `oldIndex`, quindi non serve alcuna correzione
  manuale dell'off-by-one.
- I **menu contestuali** (`shared/widgets/context_menu_region.dart`)
  avvolgono gli elementi di lista esistenti (Campagne, Note, Personaggi,
  Incontri, Avversari/Ambienti homebrew) con un menu attivabile col clic
  destro (desktop) e la pressione prolungata (touch). Sono deliberatamente un
  sottile wrapper attorno a `showMenu` che espone azioni che *esistono già*
  come pulsanti espliciti altrove — un secondo percorso più rapido verso lo
  stesso comportamento, non nuova logica di business. Per le Note in
  particolare, è il primo punto in cui fissare/preferiti/elimina sono
  raggiungibili senza aprire la nota.
  - **Insidia nei test**: aggiungere una sezione al `ListView` di una
    schermata può spingere il contenuto successivo oltre l'intervallo di
    costruzione lazy della sliver list alla dimensione di viewport del test —
    `ensureVisible` non può scorrere fino a un elemento non ancora costruito e
    fallisce con "Bad state: No element" (non con un timeout). Usa invece
    `WidgetController.scrollUntilVisible`, che scorre in modo incrementale e
    ricontrolla dopo ogni passo.

## Sistema di conoscenza: backlink, Grafo della Conoscenza, Story Canvas

- **`EntityLinkRepository` è cresciuto da "backlink + sostituzione totale" a
  una piccola API completa** (`watchOutgoingLinks`, `watchAllForCampaign`,
  `addLink`, `removeLink`) invece di un repository parallelo — vedi
  "Funzionalità trasversali" sopra; sia il Grafo della Conoscenza sia lo Story Canvas
  richiedono il grafo dei link dell'intera campagna, non solo i backlink di
  una singola entità.
- **`replaceLinksFrom` è delimitato da `relationLabel`.** I wikilink
  (`[[Title]]`, solo Note) sono derivati automaticamente e risincronizzati
  in blocco a ogni salvataggio tramite
  `replaceLinksFrom(..., relationLabel: 'wikilink')`; i link aggiunti
  manualmente (il selettore "Collega a...", `relationLabel: 'manual'`) hanno
  un'etichetta distinta e non vengono mai toccati da quella risincronizzazione.
  Senza questa separazione, aggiungere un link manuale a una Nota e poi
  modificarne il corpo cancellerebbe silenziosamente il link manuale al
  salvataggio automatico successivo.
- **UI generica di backlink/link** (`EntityLinksSection`,
  `features/entity_links/presentation`) mostra entrambe le direzioni —
  "Collegamenti a" (in uscita, con aggiunta/rimozione) e "Collegata da"
  (backlink, sola lettura) — per qualsiasi coppia `(entityType, entityId)`.
  Integrata in Note (al posto del vecchio widget di backlink solo per le Note)
  e Incontri. **Deliberatamente non** integrata in Personaggi (editor solo
  dialog, senza una schermata persistente che la ospiti) né nelle card della
  Libreria di Avversari/Ambienti (aggiungerebbe un'azione "Aggiungi link" a
  potenzialmente centinaia di voci SRD di sola lettura) — il Grafo della Conoscenza mostra
  comunque le connessioni da/verso queste entità, dato che legge la stessa
  tabella `EntityLinks`.
- **`EntityLookupRepositoryDrift`** (livello dati) è l'unico punto che sa
  risolvere qualsiasi `(entityType, entityId)` in un nome da visualizzare —
  una query diretta one-shot per tipo, selezionata sulla stringa del tipo.
  Esiste affinché l'elenco dei backlink / Grafo della Conoscenza / Story Canvas non
  debbano importare ciascuno il repository di ogni feature solo per
  mostrare un'etichetta. I tipi senza ancora una tabella (`npc`, `location`,
  `faction`, `session`, `countdown`, `encounterAdversary`) si risolvono in
  `null` e semplicemente non possono essere cercati — oggi nulla vi si
  collega.
- **`GlobalSearchRepository.search` ha acquisito un parametro opzionale
  `campaignId`** e ora copre anche Avversari/Ambienti — ma *solo* quando
  `campaignId` è fornito. La ricerca cross-campagna della tavolozza comandi
  (`campaignId: null`) continua deliberatamente a escludere la Libreria (che
  ha una propria ricerca); il selettore "Collega a..." / "Aggiungi alla
  canvas" limitato alla campagna ha bisogno della Libreria, perché collegare
  una nota alla "scheda del Lupo del Gelo" è un caso d'uso reale. Un metodo,
  due punti di chiamata, nessuna logica di query duplicata.
- **Non è stato aggiunto alcun pacchetto di visualizzazione di grafi.**
  `graphview` e simili esistono su pub.dev, ma i layout necessari qui sono
  abbastanza semplici (~150 righe in totale) da far preferire la
  realizzazione a mano, evitando di introdurre una dipendenza poco nota in un
  progetto giovane: `graph_layout.dart` contiene un classico layout
  force-directed in stile Fruchterman-Reingold (Grafo della Conoscenza globale,
  deterministico per seed) e un semplice layout radiale (Grafo Locale —
  l'entità in focus fissa al centro, i vicini equidistanti su un cerchio;
  nessuna simulazione necessaria perché c'è sempre un centro naturale).
  `GraphCanvas` (`InteractiveViewer` + `CustomPaint` per gli archi + chip dei
  nodi posizionati) è il rendering condiviso usato da entrambe le modalità.
- **Il Grafo della Conoscenza mostra solo le entità con almeno un link.** Un'entità non
  collegata non compare — a questo servono le schermate di elenco di ciascuna
  feature. La modalità globale calcola il layout force-directed dell'intera
  campagna; la modalità locale (raggiunta dal pulsante "Vedi nel grafo" di
  `EntityLinksSection`, che passa `focusType`/`focusId` come query param del
  router) mostra un'entità e i suoi vicini diretti in modo radiale, con
  un'azione "Mostra grafo completo" per passare alla modalità globale. Non esiste
  "tocca un vicino per ricentrare localmente" — un taglio di ambito
  deliberato della v1; toccare un nodo porta sempre alla schermata propria
  di quell'entità.
- **Lo Story Canvas persiste le posizioni, non un modello di connessioni
  parallelo.** `CanvasNodes` (schema v5) memorizza `campaignId`,
  `entityType`/`entityId` opzionali (null per un post-it libero, che usa
  invece `stickyText` — nota che la colonna non si chiama `text`, che
  collide con il metodo builder di colonne `text()` di Drift e mandava in
  errore l'analyzer di `drift_dev` con un criptico errore di cast), e `x`/`y`.
  Gli archi tra due nodi della canvas legati a entità sono disegnati
  incrociando `EntityLinks` al momento del rendering — la canvas è una vista
  disposta manualmente dello *stesso* grafo mostrato dal Grafo della Conoscenza, non un
  grafo separato. Trascinare un nodo aggiorna un override locale
  `Map<String, Offset>` durante il gesto e scrive sul database solo in
  `onPanEnd`, così un trascinamento non martella SQLite a ogni frame.
- **Il dialog di selezione entità è condiviso, non duplicato.**
  `showEntityPickerDialog` (casella di ricerca + debounce + elenco risultati)
  accetta un callback `onSelected(WidgetRef, SearchResult)`;
  `showEntityLinkPickerDialog` e l'azione "Aggiungi entità" dello Story Canvas
  sono entrambi sottili wrapper attorno a esso con un callback diverso,
  invece di due dialog quasi identici.

## Funzionalità del redesign (R4-R9)

- **Allegati** (ADR-012): un'immagine gestita per proprietario/ruolo, file nella cartella di supporto dell'app; banner della campagna, ritratti, immagini di mappe e canvas.
- **Mappe, cronologia, canvas** (ADR-013/014): livelli disegnati con painter, raggruppamento a griglia e culling sulla vista; posizioni normalizzate o in unità del canvas.
- **Cestino, revisioni, sottopagine** (ADR-015): eliminazione logica con `deletedAt`, esclusa da ogni elenco, trigger FTS e lookup; cronologia in `revisions`.
- **Pubblicazione** (ADR-016): un unico snapshot filtrato (senza cestino e senza solo GM) alimenta sia l'output Markdown sia quello HTML.
- **Strumenti opzionali** (ADR-017): elenco dei moduli disattivati nel file delle impostazioni locali; rotte e dati non cambiano.

## Portabilità dei dati: esportazione/importazione delle campagne, backup

- **`CampaignPortabilityService`** esporta le righe di una campagna (ogni
  tabella, filtrata per `campaignId`) in un file `.dhcampaign` — uno zip con
  un solo `data.json`, prodotto con `package:archive`. L'importazione inserisce
  ogni tabella nell'ordine delle dipendenze di chiave esterna (prima i padri,
  poi i figli — ad es. Note prima di Sessions, dato che `Sessions.recapNoteId`
  fa riferimento a Notes) all'interno di un'unica transazione.
- **Gli id delle righe sono preservati alla lettera, non rimappati, in
  importazione.** Rimappare ogni chiave esterna su una dozzina di tabelle è
  stato valutato rispetto al rischio reale: due installazioni indipendenti che
  generano per caso lo stesso UUID è praticamente impossibile, quindi l'unica
  collisione realistica è reimportare due volte la stessa identica
  esportazione — cosa che `CampaignAlreadyExistsException` intercetta
  direttamente (id campagna esistente trovato → rifiuto) invece di richiedere
  un intero passaggio di rimappatura per proteggersene.
- **I riferimenti ai builtin sono risolti di nuovo per nome, non copiati per
  id.** L'`environmentId` di un Incontro e l'`adversaryId` di un
  `EncounterAdversary` possono puntare a una riga *builtin* (SRD). Dall'ADR-008
  quelle righe usano id canonici deterministici (`srd:adversary:...`) uguali su
  ogni installazione, ma le esportazioni portano comunque un campo nome in
  chiaro aggiuntivo (`builtinEnvironmentName`/`builtinAdversaryName`) e
  l'importazione risolve di nuovo rispetto ai dati SRD di *questa*
  installazione — questo mantiene importabili le esportazioni v1 (builtin con
  UUID casuali) su installazioni canoniche. Quando più righe condividono un
  nome (un duplicato legacy con UUID più la riga canonica prima della
  pulizia), il resolver preferisce l'id canonico `srd:...` invece di lanciare
  un'eccezione sulla corrispondenza ambigua. Se il builtin indicato non esiste
  più nella destinazione (SRD rinominato, o semplicemente non importato lì), il
  riferimento viene azzerato a `null` (Incontro) oppure la riga viene saltata
  del tutto (EncounterAdversary) invece di restare pendente. Il file esportato
  è versionato tramite `manifest.formatVersion` (attualmente 2); i file più
  vecchi sono accettati e quelli più nuovi rifiutati con
  `UnsupportedCampaignFormatException`.
- **Gli allegati non sono inclusi.** `Campaigns.bannerImagePath` e
  `Characters.portraitPath` esistono nello schema ma nulla li imposta ancora
  (non è stata rilasciata alcuna funzione di selezione immagini) — al momento
  non c'è nulla da includere. Da rivedere quando quella funzione esisterà.
- **I backup su file dell'intero database sono un meccanismo separato e più
  semplice** (`BackupService`) rispetto all'esportazione/importazione delle
  campagne — una copia grezza del file `embervault.sqlite` non può sbagliare
  uno schema o una chiave esterna come potrebbe fare un'esportazione logica
  scritta a mano. Prima viene eseguito `PRAGMA wal_checkpoint(FULL)` così la
  copia è uno snapshot completo, senza frame ancora presenti nel file WAL.
  Automatico, al massimo una volta al giorno, all'avvio; conserva i 10 più
  recenti.
- **I backup includono le immagini gestite.** Le immagini sono file fuori dal
  database (`attachments/` nella directory di supporto dell'applicazione),
  quindi la sola copia `.sqlite` lascerebbe mappe e immagini senza file. I file
  immagine sono immutabili per id (sostituire un'immagine crea un nuovo id),
  perciò tutti i backup condividono un'unica copia, `backups/attachments/`,
  dove ogni file viene copiato una sola volta. Ogni backup scrive
  `embervault-<timestamp>.attachments.txt`, l'elenco dei file che gli servono.
  Il ripristino ricopia quei file nella directory attiva (prima di predisporre
  il database; un file mancante nella copia viene saltato, non è bloccante);
  la pulizia elimina i file della copia che nessun elenco rimasto richiede. I
  backup precedenti non hanno l'elenco e ripristinano solo il database.
- **Il ripristino di un backup richiede un riavvio — è predisposto, non
  immediato.** Sostituire il file del database sotto una connessione Drift
  aperta rischia corruzione o un handle di file obsoleto, specialmente su
  Windows (questo codebase ha già incontrato veri problemi di file locking di
  SQLite su Windows, negli strumenti di test). `stageRestore` copia il backup
  scelto in `pending_restore.sqlite`; `applyPendingRestoreIfAny` (chiamata in
  `main()` *prima* che il database venga mai aperto) lo sostituisce e rimuove
  gli eventuali file `-wal`/`-shm` obsoleti della sessione precedente.
- **La risoluzione della directory di `BackupService` è iniettabile**
  (parametri di costruttore `documentsDirectory` e `attachmentsDirectory`, che
  di default usano `getApplicationDocumentsDirectory` di `path_provider` e
  `defaultAttachmentsDirectory()`) unicamente per testabilità — vedi l'insidia dei widget test qui sotto.
- **Insidia dei widget test**: qualsiasi widget test che renderizza la
  schermata Impostazioni ora richiede l'override di `backupServiceProvider`
  con un fake (vedi `test/test_utils/fake_backup_service.dart`).
  `BackupsSettingsCard` chiama `listBackups()` — vere operazioni su file
  `dart:io` — non appena viene costruita, e queste non si risolvono in modo
  affidabile nella zona fake-async di `testWidgets` (confermato:
  `pumpAndSettle` è andato in timeout con un `LinearProgressIndicator`
  bloccato per sempre, anche se le stesse identiche operazioni su file reali
  si completano istantaneamente in un semplice `test()` non-widget). È la
  stessa classe di problema dell'insidia preesistente "non eseguire un vero
  import SRD dentro `testWidgets`" nella sezione Libreria sopra — il lavoro
  asincrono reale e lento a stabilizzarsi va dietro un fake nei widget test,
  `tester.runAsync()` non è una via di fuga abbastanza affidabile, e questo
  rafforza la cosa come regola generale anziché come caso isolato.

## Architettura di sincronizzazione e Player View (solo fondamenta)

Vedi ADR-007 per il ragionamento completo — in sintesi: `SyncService` è un
punto di innesto con una sola implementazione (`LocalOnlySyncService`, che
riporta sempre `localOnly`, con `connect()` che lancia un'eccezione), esposto
in Impostazioni > Sincronizzazione così che "i miei dati vanno da qualche
parte?" abbia una risposta onesta. La Player View
(`features/player_view/presentation/player_view_screen.dart`) è un vero
elenco di personaggi in sola lettura funzionante (nessun controllo di
modifica, nessun campo riservato al GM), utile già oggi su un secondo monitor
— deliberatamente una route nella stessa finestra, non una finestra del
sistema operativo separata (nessun pacchetto multi-finestra aggiunto). Non
sono state aggiunte colonne `updatedAt` in via speculativa; ciò è rimandato
alla futura milestone che costruirà davvero la sincronizzazione, tabella per
tabella, secondo necessità.

## Lavagna incontri e Battle Points

Dettagli: [ADR-018](docs/decisions/ADR-018-encounter-board-and-battle-points.it.md),
[contratto delle regole](docs/ENCOUNTER_BOARD_RULES.it.md),
[piano di rilascio](docs/ENCOUNTER_BOARD_RELEASE_PLAN.it.md).

- I nodi del canvas appartengono a una lavagna (`story:<campaignId>` per lo
  Story Canvas predefinito, `encounter:<encounterId>` per ogni incontro); il
  posizionamento è unico per `(boardId, entityType, entityId)`. Coordinate e
  dimensioni sono validate come finite e limitate prima di arrivare al database.
- Una scheda operativa punta all'ID dell'**istanza** avversario nell'incontro.
  I nodi conservano solo layout e preferenze di visualizzazione; PF, Stress,
  condizioni e stato sconfitto restano nei repository degli incontri, unico
  percorso di scrittura del combattimento.
- `EncounterBoardService` apre/crea le lavagne, posiziona le istanze non
  posizionate e duplica-e-posiziona; `EncounterComposerService` crea incontro,
  istanze, gruppi di servitori e posizionamenti in un'unica transazione sicura
  in caso di ripetizione.
- `battle_points.dart` è un modulo puro e versionato
  (`daggerheart-srd-battle-points-v1`) basato su codici canonici dei ruoli,
  mai sui nomi tradotti.
- L'eliminazione di un modello avversario ancora referenziato da istanze è
  rifiutata (`AdversaryInUseException`); i modelli archiviati restano risolvibili.
- Schema v15 e formato di backup v9: lavagne, bozze e posizionamenti fanno il
  round-trip; i formati precedenti (incluso v8) vengono importati nella lavagna
  predefinita. Le lavagne sono private ed escluse da pubblicazione/export pubblici.

## Migrazioni del database

Le modifiche allo schema incrementano `AppDatabase.schemaVersion` e aggiungono
un ramo a `onUpgrade` (vedi `app_database.dart`) — mai modificare una
migrazione già rilasciata.

A partire dallo schema v6 (ADR-008), gli snapshot ufficiali dello schema Drift
sono esportati in `drift_schemas/drift_schema_v<version>.json` tramite:
```bash
dart run drift_dev schema dump lib/data/db/app_database.dart drift_schemas/drift_schema_v<version>.json
```
Il test delle migrazioni combina due approcci complementari:
- **Test di preservazione dei dati** (`test/data/db/app_database_migration_test.dart`):
  costruiscono a mano stati legacy del database con SQL grezzo (pacchetto
  `sqlite3`) e verificano che i dati utente (campagne, sessioni, note,
  statistiche dei personaggi e traduzioni) siano preservati e trasformati
  correttamente senza perdite.
- **Verifica strutturale del DDL**: usa gli strumenti di esportazione dello
  schema di `drift_dev` sotto `drift_schemas/` come checkpoint formali per
  garantire che i database migrati e quelli appena creati producano schemi
  identici nei futuri aggiornamenti di versione (v6 -> v7+).

Lo schema v7 (ADR-008 §4) aggiunge `adversaries.is_archived` e
`environments.is_archived` (booleano, default 0) per le righe builtin
ritirate in modo soft. Il ramo di migrazione è protetto da `if (from >= 3)`
così che un database v1 — in cui le tabelle `adversaries`/`environments` sono
create da zero con la colonna già presente — non tenti di aggiungerla due
volte; il test di preservazione dei dati v1 -> corrente copre esattamente quel
percorso.

## Cosa Milestone 0 deliberatamente non include

CRUD di Campagne/NPC/Note, tavolozza comandi, personalizzazione delle
scorciatoie, drag & drop, Canvas e Grafo della Conoscenza sono fuori ambito qui —
arrivano nelle milestone successive secondo `ROADMAP.it.md`. Milestone 0
dimostra soltanto che le fondamenta compilano, passano l'analisi pulita, i
test passano, e l'app si avvia in una shell responsiva con un window manager
funzionante su desktop.
