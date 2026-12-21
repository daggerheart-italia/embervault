[English](CHANGELOG.md) | **Italiano**

# Changelog

## 1.0.5 — Lavagna incontri

- Lavagna incontri: una lavagna per ogni incontro con schede avversario
  operative (PF e Stress, duplicazione), servitori tracciati indipendentemente e
  un costruttore di incontri.
- Assistente Battle Points basato sull'SRD (regole verificate su pagina 72
  dell'SRD 1.0 e pagine 93–94 dell'SRD 2.0).
- Le lavagne fanno parte dei backup (formato di backup v9, schema database v15);
  i backup precedenti vengono importati nella lavagna predefinita. Le lavagne
  restano private e sono escluse dagli export pubblici.
- Story Canvas: con lo zoom lontano schede, note adesive e gruppi passano a una
  vista più leggera, e il livello di zoom non viene più letto male sotto il 100%.

## 1.0.4 — redesign R0–R10

- Nuovo design system con temi chiaro e scuro (impostazione sistema/chiaro/
  scuro, opzione per ridurre la trasparenza) e movimento rinnovato.
- Workspace per campagna: tre pannelli ridimensionabili con cronologie di tab
  indipendenti, sidebar ad albero, launcher con recenti e anteprime in sola
  lettura; su mobile diventa uno stack. Le rotte esistenti e i deep link
  continuano a funzionare.
- Proprietà tipizzate e sezioni per PNG, luoghi e fazioni, wikilink e
  relazioni, e ricerca testuale ridisegnata (SQLite FTS5).
- Allegati immagine gestiti con ritaglio; banner della campagna, ritratti.
- Mappe con pin, raggruppamento e collegamento alle card; cronologia con tracce
  ed eventi; Story Canvas con gruppi, immagini, minimappa e annulla/ripristina.
- Cronologia delle note con diff e ripristino, cestino a 30 giorni, sottopagine
  con breadcrumb.
- Export Markdown e wiki HTML in sola lettura con flag "solo GM"; strumenti
  opzionali della dashboard, andamento della Paura, tour iniziale.
- Schema v14; formato campagna v8 (i file precedenti si importano ancora). iOS
  aggiunto al workflow di release come .ipa non firmato.
- Non incluso: Vista Giocatori in finestra separata, audio ambientale, mappe
  annidate.

## Non rilasciato — redesign R2/R3

- Workspace per campagna con schede persistenti, fino a tre pannelli
  ridimensionabili, cartelle, filtri, selezione multipla e launcher con ricerca.
- Anteprime in sola lettura al passaggio del mouse o pressione prolungata;
  rotte individuali per mondo, personaggi e libreria.
- Proprietà tipizzate e sezioni Markdown per il mondo, integrate con tag,
  relazioni, wikilink, grafo, canvas ed esportazione.
- Schema v9 additivo; formato campagna v3 con import dei formati precedenti.
- Ricerca FTS5 su campagna e SRD, aggiornata tramite trigger e con traduzioni
  deduplicate. Nessuna nuova dipendenza runtime.

## Non rilasciato — redesign R0/R1

- Temi pergamena chiaro e inchiostro scuro, titoli serif, colori semantici,
  controlli, card, ricerca e stati vuoti/caricamento condivisi.
- Scelta Sistema/Chiaro/Scuro salvata, riduzione delle trasparenze, galleria
  componenti e transizioni che rispettano il movimento ridotto.
- Navigazione e viste campagne, note, sessione, incontri, SRD, impostazioni,
  grafo e canvas rinnovate; dashboard campagna adattiva.
- Archi del grafo aggiornati al cambio tema, inquadratura iniziale dei nodi e
  collegamenti del canvas che seguono il trascinamento.
- Nome visibile Embervault uniformato nei runner desktop/mobile.
- Nessuna modifica allo schema o all'export, nessuna nuova dipendenza runtime.

## 1.0.2

- NPC, Luoghi e Fazioni per campagna (schema v8).
- Gli Incontri mostrano ogni abilità di avversari e ambiente.
- "Ascendenze" in italiano rinominato "Origini".
- Correzione: l'eliminazione di un backup generava un errore asincrono di `setState()`.
- Azioni CI portate a versioni compatibili con Node 24 (checkout/upload-artifact v5,
  setup-java v5); tutte le dipendenze aggiornate.

## 1.0.1

- Localizzazione italiana integrata (l10n-experiments), correzioni ai dati SRD.
- Rebrand in `com.daggerheartitalia.it.embervault`, scorciatoie adattate alla
  piattaforma, tema rinnovato.

## Milestone 0 — Fondamenta

- Progetto Flutter creato per Windows/macOS/Linux/Android/iOS.
- Architettura feature-first (`lib/app`, `lib/core`, `lib/shared`,
  `lib/data`, `lib/features`), documentata in `ARCHITECTURE.it.md`.
- Tema fantasy scuro e sobrio (`core/theme`).
- Database Drift con le tabelle `Campaigns`, `Sessions`, `Notes`, `Tags`,
  `EntityTags`, `EntityLinks` e la loro prima migrazione.
- Riverpod per stato/DI; go_router con una shell `StatefulShellRoute`.
- `AppLogger` (nessuna chiamata a `print()` nel codebase).
- Integrazione di `window_manager`: schermo intero/massimizzata/finestra, preset
  di dimensione, persistenza delle dimensioni tra gli avvii, collegata a
  Impostazioni > Finestra e alla scorciatoia F11.
- `AdaptiveShell` responsiva (rail su desktop / rail compatta su tablet /
  navigazione in basso su smartphone) guidata da breakpoint centralizzati.
- Unit test per lo schema/le migrazioni del database e un widget test di smoke.

## Milestone 1 — Campagne

- Feature Campagne con suddivisione `domain`/`data`/`presentation`: un'entità
  di dominio `Campaign` indipendente dalla persistenza (vedi ADR-001), un'interfaccia
  `CampaignRepository` e un'implementazione basata su Drift.
- Dashboard delle campagne (`CampaignsListScreen`): griglia di card con nome,
  descrizione, numero reale di sessioni, data di ultimo aggiornamento;
  creazione/modifica tramite form in un dialog; eliminazione con dialog di
  conferma.
- Schermata di dettaglio della campagna (`/campaigns/:id`) con una sezione
  Panoramica; aprirla imposta la campagna come attiva.
- `ActiveCampaignController` (il primo notifier con codegen `@riverpod` nel
  codebase) persiste quale campagna è stata aperta per ultima — è il "cambio
  campagna" di questa milestone; le milestone successive (Modalità Sessione,
  ecc.) lo leggeranno per sapere su quale campagna stanno operando.
- Test dei repository (creazione/aggiornamento/eliminazione/aggregazione del
  numero di sessioni) e un widget test end-to-end che copre creazione →
  modifica → eliminazione.

## Milestone 2 — Note

- Feature Note (`domain`/`data`/`presentation`) con ambito per campagna:
  creazione/modifica/eliminazione, fissa, preferiti, salvataggio automatico
  (debounce di 600ms).
- Supporto ai `[[Wikilink]]`: parsing (`domain/wikilink.dart`), completamento
  automatico durante la digitazione di un `[[` aperto, navigazione al clic in
  modalità Anteprima (creando al volo la nota di destinazione se non esiste
  ancora, in stile Obsidian) e sincronizzazione automatica dei backlink a ogni
  salvataggio.
- `EntityLinkRepository` e `TagRepository` generici (`features/entity_links`,
  `features/tags`) costruiti sullo schema polimorfico esistente (ADR-003) —
  riutilizzabili così come sono quando esisteranno NPC/Luoghi/ecc., senza
  modifiche allo schema.
- Renderer di anteprima personalizzato leggero (intestazioni, elenchi puntati,
  caselle di controllo, grassetto/corsivo, wikilink cliccabili) — per scelta
  non è un renderer Markdown completo, vedi ARCHITECTURE.it.md.
- Ricerca nel titolo/contenuto delle note (SQL `LIKE`, non FTS5 — vedi
  ARCHITECTURE.it.md per sapere quando questo compromesso andrebbe rivisto).
- Sezione backlink ("Collegata da") nell'editor delle note.
- Test dei repository per Note/EntityLinks/Tags, una suite di unit test per il
  parsing dei wikilink e un widget test end-to-end che copre creazione →
  collegamento → seguire il link → backlink → tag → ricerca.

## Internazionalizzazione

- i18n completa tramite `gen-l10n` integrato in Flutter (ADR-005): inglese
  (predefinito) e italiano, ogni stringa visibile all'utente in
  Campagne/Note/Impostazioni spostata in `AppLocalizations`.
- Selettore della lingua al primo avvio (`LanguagePickerScreen`), controllato
  alla radice di `EmbervaultApp` — mostrato una sola volta, prima di qualsiasi
  UI, quando non è ancora stata scelta una lingua.
- `LocaleController` persiste la scelta e permette a Impostazioni > Lingua di
  cambiarla in qualsiasi momento; `Intl.defaultLocale` resta sincronizzato così
  che anche la formattazione delle date segua la lingua scelta.
- Corretto un vero bug di layout emerso da questo lavoro: una `Row` a larghezza
  fissa in Impostazioni andava in overflow quando la stringa italiana era più
  lunga di quella inglese — sostituita con `Wrap`.
- Test: un test dedicato del flusso primo avvio + cambio da Impostazioni, più
  aggiornamenti alle fixture così che i test esistenti usino l'inglese di
  default invece di imbattersi nel selettore.

## Milestone 3 — Sessione GM

- Migrazione dello schema v1 → v2 (la prima vera): `campaigns.fear`,
  `sessions.scratchpad_content` e le nuove tabelle `Characters`, `Countdowns`,
  `FearHistory`. Verificata con un database v1 costruito a mano anziché
  testando solo `onCreate`.
- **Tracker della Paura**: a livello di campagna (persiste tra le sessioni, non
  per sessione), +1/-1/azzera, con uno storico di audit `FearHistory`. Nessun
  tetto specifico delle regole codificato — limitato a un generoso `0..999`,
  indipendente dalle regole.
- **Personaggi**: CRUD del roster (nome/classe/livello/PF/Stress/Armatura max,
  Speranza) più tracciamento in tempo reale di PF/Stress/Armatura/Speranza in
  Modalità Sessione — ogni statistica è a un tocco di distanza da una
  modifica. Le condizioni riutilizzano il sistema di tag generico
  (`EntityTagsEditor`) invece di un modello di condizioni ad hoc.
- **Countdown**: numerici/a segmenti (un tipo `timer` è riservato nello schema
  ma non ancora esposto nella UI — vedi ARCHITECTURE.it.md), +1/-1/
  azzera/completa/fissa.
- **Modalità Sessione** (`/campaigns/:id/session`): tracker della Paura,
  tracker dei personaggi, countdown e un blocco appunti con salvataggio
  automatico, tutto in un'unica schermata. "Termina sessione" offre di
  salvare il blocco appunti come nota permanente (riepilogo della Sessione N)
  o di scartarlo — nessuna IA coinvolta, come da brief.
- La panoramica della campagna ha acquisito le card di accesso "Sessione"
  (avvia/riprendi) e "Personaggi".
- Due veri bug emersi da questo lavoro: (1) usare `.first` di uno stream
  reattivo Drift per quello che doveva essere un controllo one-shot si
  bloccava da solo quando un altro widget teneva già una sottoscrizione attiva
  alla stessa identica query — risolto usando un semplice `getSingleOrNull()`
  one-shot; (2) un altro overflow di stringa tradotta, questa volta nel menu a
  tendina del tipo nel dialog dei countdown — una `Row` a due colonne sostituita
  con una `Column` impilata.
- Test dei repository per Characters/Sessions/Countdowns/Fear, il test di
  migrazione v1→v2 e un widget test end-to-end che copre l'intero ciclo di
  sessione (avvio → regolazione Paura/PF → aggiunta countdown → fine → salvataggio
  della nota di riepilogo).

## Milestone 4 (parte 1) — Libreria SRD

- Incluso il Daggerheart System Reference Document sotto la Darrington Press Community
  Gaming License — vedi ADR-006 per la base legale e l'attribuzione richiesta
  nell'app (Libreria > Informazioni).
- Schema v2 → v3: tabelle `Adversaries`/`Environments` di prima classe
  (builtin globali + homebrew per campagna), più una tabella generica
  `SrdReferenceEntries` che copre classi, sottoclassi, domini, ascendenze,
  comunità, abilità, armi, armature, oggetti, consumabili, trasformazioni e
  potenziamenti motherboard.
- `SrdImportService`: popolamento idempotente e vincolato alla versione dagli
  asset inclusi al primo avvio; non sovrascrive mai l'homebrew.
- Nuova sezione **Libreria** (navigazione di primo livello): un'unica barra di
  schede piatta e scorrevole — Avversari, Ambienti, ogni categoria di
  riferimento SRD (Classi, Sottoclassi, Domini, Origini, Comunità, Abilità,
  Armi, Armature, Oggetti, Consumabili, Trasformazioni, Potenziamenti
  Motherboard), infine Informazioni — invece di annidare un selettore di
  categoria dentro un'unica scheda "Riferimento".
- Avversari/Ambienti homebrew con ambito sulla campagna attiva, mostrati
  insieme alla libreria SRD globale nello stesso elenco.
- Passata di rifinitura della UI dopo la prima revisione: corretto
  l'allineamento al centro predefinito di `ExpansionTile` (le schede stat
  venivano rese centrate invece che come una vera scheda stat), sostituita la
  riga di `ChoiceChip` delle categorie con una `TabBar` uniforme (niente più
  segno di spunta che rendeva diverso il chip selezionato), e tradotte le
  etichette generiche dei campi di riferimento ("Descrizione", "Dominio 1",
  "Abiti", ecc.) così che seguano la lingua dell'app invece di mostrare sempre
  una cornice in inglese attorno a contenuti già tradotti.
- Altri due veri bug trovati e risolti: (1) eseguire l'intero import SRD
  (~migliaia di query sequenziali) dentro il corpo di un `testWidgets` si
  bloccava indefinitamente (confermato dal tempo CPU quasi nullo) — i widget
  test ora popolano direttamente un paio di voci rappresentative, con il
  percorso di import completo coperto da un semplice `test()` in
  `srd_import_service_test.dart`; (2) dopo aver appiattito il selettore di
  categoria in ~15 schede di primo livello, la costruzione eager predefinita
  di `TabBarView` faceva sì che ~14 schede aprissero ciascuna una propria
  query Drift attiva contemporaneamente al primo frame — un test che durava
  ~1s superava i 10 minuti. Risolto con un piccolo wrapper di schede lazy che
  costruisce il contenuto di una scheda solo quando viene effettivamente
  selezionata.
- Test dei repository per Adversaries/Environments/SrdReference, un test
  dell'importer sugli asset reali inclusi e un widget test end-to-end della
  Libreria.

## Milestone 4 (parte 2) — Costruttore di Incontri, dashboard dell'Incontro attivo

- Schema v3 → v4: tabella `Encounters` (nome, descrizione, tier, ambiente,
  obiettivi, note, ricompense, stato: preparato/attivo/completato) e
  `EncounterAdversaries` (una riga per ogni istanza di avversario in un
  incontro — nome personalizzato, PF/Stress correnti, flag sconfitto, ordine —
  dato che un incontro può contenere più copie, danneggiate in modo
  indipendente, dello stesso template di avversario).
- Nuova voce **Incontri** nella schermata di dettaglio della campagna, che
  elenca lo stato di un incontro e porta direttamente al suo editor alla
  creazione — nessun dialog intermedio per il nome.
- `EncounterEditorScreen` combina preparazione e gioco dal vivo in un'unica
  schermata: i campi di preparazione si salvano in automatico (debounce di
  600ms, stesso schema delle Note), un selettore di ambiente (a selezione
  singola, con un'azione "Rimuovi selezione"), un selettore di avversari
  (resta aperto per aggiungerne diversi in un solo passaggio) e un unico
  pulsante di stato che percorre preparato → attivo → completato → riaperto.
- Tracciamento dal vivo per avversario: stepper di PF/Stress (limitati al
  massimo del template), un'azione "Duplica" che numera i cloni ("Predone #2")
  e ne azzera le statistiche invece di copiare il danno, un interruttore
  "Sconfitto" e le condizioni tramite lo stesso sistema di tag generico usato
  per le condizioni dei Personaggi.
- Test dei repository (9, che coprono transizioni di stato, limiti delle
  statistiche, numerazione/azzeramento dei duplicati, impostazione/rimozione
  dell'ambiente, eliminazione a cascata), un test di migrazione esteso fino
  alla v4 e un widget test end-to-end dell'intero flusso (crea incontro →
  aggiungi avversario → danno → duplica → segna sconfitto → scegli ambiente →
  percorri gli stati → elimina).
- Impostazioni > Dati > "Aggiorna contenuti SRD": permette di reimportare su
  richiesta i file SRD inclusi (ad es. dopo aver modificato un JSON di
  traduzione) invece di attendere un aggiornamento dell'app — `forceReimport`
  rilegge a prescindere dalla versione di import memorizzata, senza mai
  toccare l'homebrew.

## Milestone 5 — Produttività

- **Palette comandi + ricerca globale** (Ctrl+K / Cmd+K, o l'icona di ricerca
  in Campagne/Libreria/Impostazioni): una sola schermata, come la palette di
  VS Code — vuota mostra i comandi globali (vai a Libreria/Impostazioni,
  attiva schermo intero), digitando cerca in Campagne/Note/Personaggi/Incontri
  di ogni campagna e salta direttamente al risultato. La Libreria non viene
  indicizzata una seconda volta qui, dato che ha già una propria ricerca per
  scheda.
- **Scorciatoie personalizzabili** (Impostazioni > Scorciatoie): riassegna le
  scorciatoie della palette comandi e dello schermo intero, con rilevamento dei
  conflitti e un'azione di ripristino ai valori predefiniti, persistite
  indipendentemente dal ciclo di aggiornamento dell'app.
- **Drag & drop**: riordina gli avversari all'interno di un Incontro attivo per
  tracciare l'ordine di turno/iniziativa.
- **Menu contestuali** (clic destro / pressione prolungata) su Campagne, Note,
  Personaggi, Incontri e Avversari/Ambienti homebrew — un secondo percorso,
  più rapido, verso azioni che esistevano già come pulsanti espliciti. Le Note
  hanno guadagnato fissa/preferiti/elimina senza aprire la nota come effetto
  collaterale.
- Nuovi test: codifica/decodifica delle scorciatoie + rilevamento dei
  conflitti, ricerca globale tra i tipi di entità, riordino degli avversari
  negli incontri e un widget test end-to-end della palette comandi — 114 test
  superati in totale.

## Milestone 6 — Sistema di conoscenza

- Schema v4 → v5: tabella `CanvasNodes` per lo Story Canvas.
- **Backlink/link generalizzati**: `EntityLinkRepository` ha acquisito query
  per link in uscita, a livello di campagna e di aggiunta/rimozione, accanto
  alla query dei backlink esistente. `replaceLinksFrom` ora è delimitato da
  `relationLabel` così che i `[[wikilink]]` derivati automaticamente (Note) e
  i link aggiunti manualmente possano coesistere senza che uno cancelli l'altro
  alla risincronizzazione.
- Nuova `EntityLinksSection` generica ("Collegamenti a" + "Collegata da", con
  un selettore "Collega a...") integrata in Note (al posto del vecchio widget
  di backlink solo per le Note) e Incontri.
- **Grafo della Conoscenza** (globale + locale): un layout force-directed realizzato a
  mano per il grafo di conoscenza dell'intera campagna e un layout radiale
  centrato su una singola entità per le sue connessioni dirette — nessun
  pacchetto di grafi di terze parti, vedi ARCHITECTURE.it.md. Raggiungibile
  dalla voce "Grafo della Conoscenza" di una campagna o dall'azione "Vedi nel
  grafo" di un'entità.
- **Story Canvas**: una bacheca libera, con pan e zoom, per disporre entità e
  post-it liberi; le connessioni tra due entità posizionate sono disegnate
  dallo stesso grafo `EntityLinks` usato dal Grafo della Conoscenza.
- `GlobalSearchRepository.search` ha acquisito un ambito opzionale
  `campaignId` e la copertura di Avversari/Ambienti, riutilizzati sia dal nuovo
  selettore "Collega a..."/"Aggiungi alla canvas" sia (invariata) dalla palette
  comandi.
- Nuovi test: estensioni del repository dei link tra entità (in uscita/tutti
  per campagna/aggiunta/rimozione/sostituzione delimitata da relationLabel),
  funzioni pure per dati e layout del grafo, il repository della canvas e un
  flusso end-to-end che collega un Incontro a una Nota e segue quella
  connessione attraverso il pannello dei backlink, il Grafo della Conoscenza e lo Story
  Canvas.

## Milestone 7 — Portabilità dei dati

- **Esportazione/importazione delle campagne**: esporta qualsiasi campagna in
  un file `.dhcampaign` (uno zip contenente ogni riga che le appartiene) e
  importala su un'altra installazione — raggiungibile dall'azione "Esporta
  campagna..." della card di una campagna e dal pulsante "Importa campagna..."
  della schermata Campagne. I riferimenti agli Avversari/Ambienti SRD
  *builtin* vengono risolti di nuovo per nome rispetto all'installazione di
  destinazione invece di essere copiati per id, dato che gli id dei builtin non
  sono stabili tra installazioni (vedi ARCHITECTURE.it.md).
- **Backup locali automatici**: uno snapshot completo del file del database, al
  massimo una volta al giorno all'avvio, conservando i 10 più recenti —
  Impostazioni > Backup li elenca con "Esegui backup ora"/"Ripristina"/elimina.
  Il ripristino predispone il backup scelto e richiede il riavvio dell'app, per
  evitare di sostituire il file del database in uso sotto una connessione
  aperta.
- Nuovi test: esportazione/importazione delle campagne (inclusa la
  risoluzione dei riferimenti builtin e la protezione "già importata") e il
  servizio di backup (backup/elenco/pulizia/ripristino).

## Milestone 8 — Architettura di sincronizzazione (fondamenta)

- Punto di innesto **`SyncService`** con una sola implementazione,
  `LocalOnlySyncService` (riporta sempre "Solo locale"; `connect()` lancia
  un'eccezione — non c'è alcun backend a cui connettersi). Impostazioni >
  Sincronizzazione mostra lo stato con una spiegazione, così l'app è onesta sul
  fatto di non sincronizzare da nessuna parte invece di tacerne.
- **Player View**: una vera schermata in sola lettura che elenca i personaggi di
  una campagna (PF/Stress/Armatura/Speranza, nessun controllo di modifica,
  nessun campo riservato al GM) — utilizzabile già oggi su un secondo monitor
  senza alcuna rete, e la forma che riutilizzerebbe una futura Player View in
  rete. Vedi ADR-007 per ciò che è deliberatamente rimandato (sincronizzazione
  reale, colonne `updatedAt` per tabella, una finestra del sistema operativo
  separata) e perché.
- Icona dell'app: sostituita ovunque l'icona Flutter predefinita
  (Windows/macOS/Android/iOS) con l'emblema di Embervault, e aggiunta alla
  schermata del selettore della lingua al primo avvio.
