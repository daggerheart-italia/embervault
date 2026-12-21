[English](ENCOUNTER_BOARD_RELEASE_PLAN.md) | **Italiano**

# Lavagna incontri — piano di implementazione e rilascio

Data: 2026-12-15. Aggiornamento: 2026-12-16. Stato: implementazione completata e testata (analisi e 343 test); misure di prestazioni, pacchetti e prove su dispositivo da completare, vedi [registro di verifica](REDESIGN_VALIDATION.it.md).
Codice esaminato: `75e8f74`, app 1.0.4+4, schema database v14, formato backup campagna v8.
Rilascio scelto dall'utente: **1.0.5+5**. La base sopra è storica.
Regole e politica di eliminazione della Fase 0 sono nel [contratto delle regole verificate](ENCOUNTER_BOARD_RULES.it.md)
e nell'[ADR-018](decisions/ADR-018-encounter-board-and-battle-points.it.md).

## Obiettivo principale

Il GM può preparare e gestire un incontro di Daggerheart interamente offline
su una lavagna spaziosa e reattiva: disporre schede avversario leggibili,
aggiornare PF, Stress e condizioni di ogni istanza, consultare le capacità
e riprendere lo stesso incontro dopo aver chiuso l'app. Un assistente per il
budget aiuta a comporre l'incontro e dispone gli avversari scelti sulla lavagna,
senza doverli inserire nuovamente a mano.

## Riferimento ed evidenze

Fonte: il video fornito `Registrazione 2026-12-15 003315.mp4`, durata 4:16,73,
1918 × 1022, 30 fps. Sono stati analizzati 26 fotogrammi a intervalli di dieci
secondi, con esame a piena risoluzione a 00:10, 02:00, 03:10 e 04:10.
L'audio non è stato trascritto. L'analisi identifica i flussi visibili, non
l'architettura interna del plugin, le garanzie di persistenza o le prestazioni
misurate.

| Posizione nel video | Osservazione | Proposta per Embervault |
|---|---|---|
| 00:10–02:10 | Battle Calculator: numero di PG, punti base/modificati/spesi/residui, modificatori, costi per ruolo, filtri per rango/fonte e avversari selezionati | Assistente con calcolo spiegabile, bozza persistente e suggerimenti tra i contenuti disponibili localmente |
| 02:00–02:20 | “Insert encounter” genera un riepilogo e schede avversario nel canvas | Un'operazione atomica crea incontro, istanze e disposizione iniziale della lavagna |
| 02:20–03:10 | Le schede vengono spostate, ridimensionate e consultate a diversi livelli di zoom | Schede operative leggibili, posizionamento libero, inquadratura e disposizione automatica |
| 03:10–04:10 | Controlli PF/Stress e una scheda servitori con più membri numerati; diverse schede disposte insieme | Stato indipendente per istanza, presentabile anche come gruppo compatto di servitori |

L'esempio visibile con quattro PG mostra 14 punti base; l'interfaccia espone
costi per ruolo e modificatori. Sono esempi di confronto, **non una specifica
autorevole delle regole**. Formula, cumulabilità dei modificatori e costo dei
gruppi di servitori vanno verificati sull'edizione delle regole scelta e
utilizzabile secondo licenza prima di implementare il calcolatore.
Daggerforge/Obsidian è il riferimento mostrato. Freshcutgrass esprime
l'esperienza desiderata dall'utente; le sue funzioni non sono state esaminate
indipendentemente. Codice del riferimento, dataset proprietari, video e
fotogrammi estratti non devono essere distribuiti con il prodotto. Le immagini
di analisi restano nella directory ignorata `build/`.

## Ambito e percorso dell'utente

Il primo rilascio completo comprende lavagne per incontro, schede avversario
operative, gruppi compatti di servitori, riferimento all'ambiente, appunti,
strumenti di disposizione, assistente per il budget, recupero e round-trip
dei backup. Riutilizza immagini, cornici di gruppo, minimappa, temi e
integrazione con il workspace già esistenti. Elenco/editor degli incontri
e Story Canvas della campagna restano utilizzabili.

1. Aprire un incontro esistente e scegliere **Lavagna**, oppure crearne uno
   dall'assistente per il budget. Il numero di PG viene indicato esplicitamente;
   i personaggi della campagna sono un suggerimento iniziale, senza presumere
   che siano tutti presenti.
2. Scegliere rango, fonti disponibili localmente, modificatori e avversari.
   Vedere perché cambia il budget; consentire un incontro volutamente oltre
   budget con un avviso.
3. Confermare una volta. L'app crea vere istanze dell'incontro e dispone le
   schede; il riepilogo resta consultabile senza coprire l'area di lavoro.
4. Spostare la vista, usare lo zoom, disporre, comprimere o espandere le schede.
   Aggiornare direttamente PF/Stress, condizioni e stato sconfitto, senza
   aprire un altro editor.
5. Passare dalla lavagna alla vista incontro attuale: entrambe mostrano lo
   stesso stato. Chiudere e riavviare ritrovando schede, disposizione e
   avanzamento dell'incontro.

Su telefono offrire un elenco leggibile dei partecipanti e un pannello per la
scheda selezionata, con vista lavagna opzionale. Il touch non richiede hover.
Tablet e desktop usano la lavagna spaziale con ispettore e libreria richiudibile.
Aprire una lavagna non avvia, completa o azzera l'incontro; il cambio di stato
esistente rimane un'azione esplicita.

## Basi esistenti e lacune effettive

| Base verificata nel codice | Da riutilizzare | Da implementare |
|---|---|---|
| [Story Canvas](../lib/features/story_canvas/presentation/story_canvas_screen.dart), [ADR-014](decisions/ADR-014-timeline-and-canvas.it.md) | Pan/zoom, immagini, gruppi geometrici, ridimensionamento, inquadratura, minimappa, esclusione dei nodi fuori vista e cronologia del layout | Lavagne per incontro e schede operative; la scena attuale è limitata e cresce, non è dimostrata illimitata in ogni direzione |
| [Repository canvas](../lib/features/story_canvas/data/canvas_repository_drift.dart) | Posizioni/dimensioni persistenti e `moveMany` atomico | Ambito e deduplicazione attuali sono per campagna: servono identità della lavagna e unicità al suo interno |
| [Repository incontri](../lib/features/encounters/domain/encounter_repository.dart), [scheda avversario](../lib/features/encounters/presentation/encounter_adversary_card.dart) | ID delle istanze, PF/Stress, stato sconfitto, capacità, duplicazione e ordinamento | Rendering sulla lavagna e modello di lettura completo; le schede generiche attuali mostrano titolo/icona e aprono la pagina |
| [Tag delle entità](../lib/features/notes/presentation/entity_tags_editor.dart) | Condizioni su `EntityTypes.encounterAdversary` | Presentazione compatta e accessibile all'interno della scheda |
| [Workspace](../lib/features/workspace/presentation/workspace_controller.dart), [ADR-010](decisions/ADR-010-campaign-workspace.it.md) | Schede salvate e pannelli indipendenti | Nuova rotta nel router principale, nel router del pannello e nell'elenco delle rotte salvabili |
| [Confine della pubblicazione](decisions/ADR-016-publishing-and-gm-only.it.md), [portabilità](../lib/features/data_portability/data/campaign_portability_service.dart) | Snapshot pubblici filtrati; backup completi per il GM | Backup e migrazione delle lavagne; in questo rilascio le lavagne restano private |

Nel codice esaminato non è stato verificato un motore per il budget degli
incontri. Il test che esclude i nodi fuori vista su 500 nodi dimostra quali
widget vengono costruiti, non il frame rate. Per R6 mancano ancora una verifica
manuale del canvas e misure di fluidità su dispositivo; rimane aperto anche il
criterio rigido sui frame di R1 nel [registro di verifica](REDESIGN_VALIDATION.it.md).

## Decisioni sui dati e sull'interazione proposte per il rilascio

- Aggiungere lavagne persistenti appartenenti a una campagna, con riferimento
  opzionale all'incontro: una lavagna principale per incontro e uno Story Canvas
  predefinito per campagna. Associare i nodi a `boardId`; conservare ID dei nodi,
  allegati, posizioni e riferimenti alle entità durante la migrazione.
- Deduplicare i posizionamenti per lavagna e identità del bersaglio. La scheda
  di combattimento punta all'**ID dell'istanza avversario nell'incontro**, non
  soltanto al modello della libreria. Due copie della stessa creatura hanno
  uno stato indipendente.
- Il nodo conserva geometria e preferenze di visualizzazione, non un'altra
  copia di PF/Stress correnti. Le scritture di combattimento passano dai
  repository degli incontri. Può servire un modello di lettura con join più
  completo per difficoltà, soglie, attacchi e capacità: `EncounterAdversaryView`
  attualmente non espone tutti i campi.
- I gruppi di servitori appartengono all'incontro e conservano ID stabili per
  ogni membro. Comprimere un gruppo non fonde PF e condizioni. Cambiare il
  numero di PG dopo la creazione non aggiunge/rimuove membri né li azzera
  implicitamente.
- Distinguere **rimuovi dalla lavagna**, **rimuovi dall'incontro**, **duplica
  avversario** e **duplica incontro**. Un partecipante non posizionato resta
  raggiungibile da “Avversari non posizionati”. La duplicazione di un'istanza
  mantiene il contratto attuale: nuova istanza con statistiche ai massimi del
  modello. Un'eventuale copia dell'intero incontro deve rimappare esplicitamente
  gli ID di istanze, gruppi e nodi.
- Annulla/ripeti del layout copre spostamento, ridimensionamento, disposizione
  e posizionamento. Le modifiche di combattimento usano azioni inverse di
  dominio esplicite; annullare il layout non deve ripristinare danni, Paura,
  condizioni o stato dell'incontro. Rendere chiari i limiti della cronologia
  in memoria esistente; lo storico di combattimento tra sessioni è escluso.
- I bersagli mancanti/eliminati mostrano un segnaposto recuperabile; i modelli
  archiviati già referenziati restano risolvibili. Lo schema attuale elimina
  a cascata le istanze quando viene eliminato il modello: proteggere questa
  operazione e decidere nella Fase 0 se servano eliminazione protetta o snapshot
  della meccanica. La politica deve essere definita prima della migrazione finale.
- Frecce e annotazioni della lavagna non devono creare implicitamente relazioni
  narrative nella campagna. Mantenere il raggruppamento geometrico esistente
  per le cornici normali; l'appartenenza ai gruppi di servitori è esplicita
  e indipendente dalla sovrapposizione.
- Il budget conserva versione delle regole, numero di PG, codici canonici dei
  ruoli, quantità, modificatori e correzioni manuali motivate. I nomi tradotti
  dei ruoli non sono chiavi di calcolo. Ruoli homebrew sconosciuti richiedono
  un costo/associazione espliciti, mai un costo zero assunto in silenzio.

## Fasi di realizzazione

### Fase 0 — Confermare riferimento, regole e contratto dei dati

**Contributo all'obiettivo principale:** evita che una lavagna curata usi costi
errati o perda lo stato quando sono presenti più nemici identici.

**Da produrre:** conservare la tabella delle evidenze; verificare edizione,
formula, cumulabilità dei modificatori, costi dei ruoli e semantica dei gruppi
di servitori su fonti attribuibili. Documentare esempi per 1, 4 e 6 PG,
disallineamenti di rango e costi manuali. Decidere il comportamento in caso di
aggiornamento/eliminazione dei modelli e la politica degli snapshot meccanici.
Redigere un ADR bilingue con il prossimo numero libero, mantenendolo come
proposta fino alla decisione. Concordare PC Windows e dispositivo mobile
fisico su cui misurare le prestazioni.

**API e pattern esistenti consentiti:**

| Fonte esistente | API o pattern verificati |
|---|---|
| [EncounterRepository](../lib/features/encounters/domain/encounter_repository.dart) | `watchById(id)`, `watchAdversaries(encounterId, locale: ...)`, `addAdversary`, `duplicateAdversary`, `adjustStat(instanceId, stat, delta)`, `setDefeated`, `setEnvironment`, `setStatus` |
| [Provider incontri](../lib/features/encounters/data/encounter_providers.dart) | `encounterAdversariesProvider`; riutilizzare i callback delle schede operative attuali |
| [AdversaryRepository](../lib/features/adversaries/domain/adversary_repository.dart) | `watchLibraryForCampaign(campaignId, locale: ...)`, `watchById(id, locale: ...)`; sono disponibili `Adversary.sourceBook` e `isArchived` |
| [CanvasRepository](../lib/features/story_canvas/domain/canvas_repository.dart) | `addEntityNode`, `addStickyNode`, `addImageNode`, `addGroupNode`, `moveMany`, `updateSize`, `restore`, `removeNode`; attualmente limitati alla campagna |
| [Implementazione canvas](../lib/features/story_canvas/presentation/story_canvas_screen.dart) e [cronologia](../lib/features/story_canvas/domain/canvas_history.dart) | `_endDrag`, `_endResize`, `CanvasHistory`: anteprima temporanea del trascinamento e salvataggio a fine gesto |
| [WorkspaceController](../lib/features/workspace/presentation/workspace_controller.dart) | `open(location, label, beside: ...)` con la cronologia esistente del pannello |

**Verifica di uscita:** esempi delle regole con fonti e contratto su campi,
proprietà dei dati ed eliminazione in entrambe le lingue. Le questioni aperte
sulle regole bloccano il motore del budget, non l'esplorazione della lavagna.
**Vincolo:** nuovi metodi per osservare/creare dati per lavagna e compositore
transazionale dell'incontro sono **aggiunte proposte**, non API già esistenti.
Non copiare in produzione i numeri del video e non dedurre API Obsidian/Flutter
dall'aspetto dell'interfaccia.

### Fase 1 — Persistenza, migrazione e ripristino delle lavagne

**Contributo all'obiettivo principale:** ogni incontro ottiene un'area di lavoro
separata che sopravvive al riavvio senza danneggiare i canvas delle campagne.

**Da produrre:** modello/repository delle lavagne, nodi e unicità per lavagna,
migrazione verso quella predefinita, viewport persistente con coordinate finite
validate, appartenenza ai gruppi di servitori e salvataggio della bozza budget.
Estendere backup/import completi e riferimenti agli allegati gestiti. Usare le
prossime versioni libere di schema/export: v14/v8 sono la base esaminata, non
numeri da sovrascrivere.

**Riferimenti:** [tabelle canvas](../lib/data/db/tables/canvas_nodes_table.dart),
[migrazioni database](../lib/data/db/app_database.dart), repository canvas e
[servizio di portabilità](../lib/features/data_portability/data/campaign_portability_service.dart).
Mantenere metodi compatibili con l'ambito campagna per lo Story Canvas predefinito.

**Verificare:** migrazione di fixture v14 popolate; conservazione degli ID di
nodi/allegati e dello stato degli incontri attivi; isolamento di due incontri
con lo stesso modello; riapertura con ripristino del viewport; import di file
v8 nella lavagna predefinita. Rifiutare atomicamente riferimenti tra campagne,
coordinate non valide e appartenenze incoerenti ai gruppi di servitori.
**Vincolo:** niente deduplicazione globale del canvas per le istanze di
combattimento, ricreazione distruttiva di tabelle senza copia dei dati o stato
di combattimento nel JSON del layout.

### Fase 2 — Gestire un incontro dalla lavagna

**Contributo all'obiettivo principale:** il GM gestisce i nemici direttamente
dalla disposizione spaziale, mantenendo coerente l'editor dell'incontro.

**Da produrre:** rotta aggiuntiva della lavagna incontro, integrazione nel
workspace e pannello per partecipanti/posizionamento. Riutilizzare le azioni
delle schede per PF/Stress, condizioni, stato sconfitto, duplicazione e capacità.
Aggiungere schede compatte/espanse, gruppi di servitori espliciti, riferimento
all'ambiente e appunti. Offrire inquadratura, disposizione, blocco e recupero
dei non posizionati. Creazione/duplicazione inizializza nuove istanze;
riapertura o rigenerazione del layout non azzera quelle esistenti.

**Riferimenti:** scheda avversario, repository e provider degli incontri sopra;
[lookup entità](../lib/features/entity_links/data/entity_lookup_repository_drift.dart),
[associazione delle rotte](../lib/features/entity_links/presentation/entity_type_display.dart),
[router principale](../lib/app/router/app_router.dart) e [router del pannello](../lib/features/workspace/presentation/workspace_pane.dart).
Aggiungere lookup esplicito delle istanze e comportamento di focus: il lookup
generico attualmente non risolve le istanze degli incontri.

**Verificare:** danneggiare il nemico A, duplicarlo come B, modificare B e
tornare ad A; controllare entrambe le viste e riavviare. Gestire ogni servitore
indipendentemente. Rimuovere un posizionamento senza eliminare l'istanza;
eliminare esplicitamente un'istanza e gestirne il posizionamento ormai orfano.
Aprire lavagna ed editor affiancati senza duplicare lo stato di combattimento.
Provare bersagli archiviati/mancanti e cambio lingua durante l'incontro.
**Vincolo:** niente scritture Drift dai widget, modifiche alle statistiche del
modello di libreria, iniziativa fissa in stile D&D o trascinamenti accidentali
quando si preme un controllo delle statistiche.

### Fase 3 — Assistente spiegabile per il budget e creazione dell'incontro

**Contributo all'obiettivo principale:** composizione e posizionamento iniziale
diventano un'operazione guidata, senza reinserimenti manuali.

**Da produrre:** modulo di calcolo puro e versionato basato sulle regole
verificate nella Fase 0. Mostrare punti base, modificatori, spesi e residui con
il dettaglio del calcolo. Offrire filtri per rango/fonte/ruolo su SRD installato
e homebrew della campagna, quantità, gruppi di servitori e bozza salvata.
I supplementi mancanti non devono apparire come contenuti disponibili.
Applicare un'unica operazione transazionale, sicura in caso di ripetizione,
che crei incontro, istanze, gruppi e nodi. Modificare un incontro attivo è
un'azione separata ed esplicita che conserva i danni.

**Riferimenti:** repository/modello avversari, repository incontri e pattern
transazionali di [CanvasRepositoryDrift](../lib/features/story_canvas/data/canvas_repository_drift.dart).
Il nuovo compositore deve restituire gli ID reali delle istanze usati dalla lavagna.

**Verificare:** esempi autorevoli delle regole, rimozione dei modificatori,
ruoli sconosciuti, selezione vuota, numero di PG non valido, conferma oltre
budget, contenuti corrispondenti insufficienti, quantità di servitori, bozze
annullate e riavvio. Doppia conferma o ripetizione creano un solo incontro;
un errore simulato non lascia istanze, riepiloghi o posizionamenti parziali.
Le modifiche ai PF non ricalcolano né azzerano la composizione.
**Vincolo:** niente dipendenze da IA per il bilanciamento, calcoli su stringhe
tradotte, modifiche automatiche agli homebrew, licenze presunte o creazioni
duplicate causate da clic rapidi.

### Fase 4 — Fluidità, input e accessibilità

**Contributo all'obiettivo principale:** la lavagna resta leggibile e reattiva
durante il gioco, senza ereditare l'attrito di un plugin per editor.

**Da produrre:** maniglie distinte per spostare/ridimensionare e controlli delle
schede; comportamento intenzionale di rotellina, trackpad e pinch, con gestione
esplicita dello scorrimento dentro le schede espanse. Riutilizzare esclusione
dei nodi fuori vista e minimappa, con sottoscrizioni per istanza; salvare il
layout a fine gesto anziché a ogni movimento del puntatore. Semplificare le
schede quando lo zoom è distante, mantenere visibile la selezione e offrire
alternative da tastiera/menu per posizionamento e disposizione. Supportare
coordinate negative o un ricentramento documentato, grandi spostamenti,
recupero del viewport e un'area di lavoro praticamente illimitata. Conservare
testi leggibili senza ridurre i controlli interattivi a dimensioni inutilizzabili.

**Riferimenti:** gesti/trasformazioni dello Story Canvas,
[componenti di tema e movimento](../lib/shared/widgets/design_system.dart),
[test canvas R6](../test/features/story_canvas/canvas_r6_test.dart).

**Verificare:** chiaro/scuro, testo al 200%, movimento ridotto, tastiera,
etichette per lettore di schermo, bersagli touch da 48 dp, mouse e trackpad.
A 375 px di larghezza elenco e pannello scheda restano pienamente utilizzabili.
Misurare una fixture desktop con 100 istanze operative, 20 schede espanse e
500 nodi misti, e una fixture mobile fisica con 20 istanze e 5 schede espanse.
Durante prove di 30 secondi di pan/zoom/trascinamento su dispositivi dichiarati
a 60 Hz, obiettivo p95 dei tempi di build e raster separatamente ≤16,7 ms e
p95 tra input e risposta visibile ≤100 ms; registrare anche p99, frame peggiori,
memoria, dispositivo e backend. Modificare un nemico non deve ricostruire tutte
le schede espanse.
**Vincolo:** tempi dei widget test e conteggi dei nodi esclusi non dimostrano
il frame rate. Il problema esistente di R1 non è derogato: correggere i percorsi
interessati che falliscono o mantenere il rilascio in beta finché supera i
criteri prestazionali dichiarati.

### Fase 5 — Recupero, compatibilità e verifica del rilascio

**Contributo all'obiettivo principale:** una campagna reale può affidarsi alla
lavagna anche con importazioni, interruzioni e sessioni lunghe.

**Da produrre:** copertura di integrazione e registro di verifica IT/EN con
risultati effettivi, specifiche dei dispositivi e difetti irrisolti. Provare
crash/riavvio, rollback delle transazioni, salvataggi interrotti, recupero di
layout corrotti, allegati/riferimenti mancanti, eliminazione di campagne/incontri
e importazioni ripetute. Includere posizionamenti, gruppi, viewport, input del
budget/versione delle regole e stato delle istanze nel nuovo round-trip dei
backup. Mantenere l'import dei formati precedenti attualmente supportati,
incluso v8; importare un vecchio file non autorizza ad azzerare un incontro attivo.

**Riferimenti:** [flusso incontri](../test/features/encounters/encounters_flow_test.dart),
[test repository incontri](../test/features/encounters/encounter_repository_drift_test.dart),
[test canvas R6](../test/features/story_canvas/canvas_r6_test.dart),
[test portabilità](../test/features/data_portability/campaign_portability_service_test.dart),
[test pubblicazione](../test/features/publishing/publishing_test.dart).

**Verificare:** ripetere offline l'intero percorso prepara → componi → disponi →
gestisci → riavvia → esporta → importa. Verificare che gli altri incontri e la
libreria non cambino. Annullare il layout deve lasciare intatti i danni correnti.
Wiki pubblica/export Markdown non contengono dati privati della lavagna,
etichette o riepiloghi; `.dhcampaign` rimane un backup completo per il GM.
Eseguire suite completa, analisi, controlli di migrazione/schema e build per le
piattaforme dichiarate per questo rilascio.
**Vincolo:** non dichiarare “verificato” sulla sola lettura del codice o sui
vecchi risultati di R0–R9. Registrare nomi degli artefatti, comandi ed esiti misurati.

### Fase 6 — Beta, pacchetti e rilascio stabile

**Contributo all'obiettivo principale:** la funzione arriva ai GM come percorso
provato e recuperabile, con limiti dichiarati.

**Da produrre:** anteprima interna dopo la Fase 2; beta Windows completa dopo
le Fasi 3–5; versione stabile soltanto dopo feedback e superamento dei criteri
prestazionali. Usare un flag per l'esposizione graduale. Includere backup prima
della migrazione e guida al recupero, introduzione/aiuto IT/EN, README,
ARCHITECTURE, CHANGELOG e registri di milestone/verifica aggiornati.
Confermare attribuzioni e licenze di dati/fonti. L'utente ha scelto il rilascio
1.0.5+5: questo piano non riserva la 2.0 e non dichiara accettato tutto il
redesign precedente.

**Riferimenti:** [roadmap di rilascio](../ROADMAP.it.md),
[note di terze parti](../THIRD_PARTY_NOTICES.it.md),
[verifica esistente](REDESIGN_VALIDATION.it.md) e ADR-014/016.

**Verificare:** installazione/aggiornamento del pacchetto su un profilo Windows
pulito; provare una campagna esistente e una nuova senza rete. Eseguire almeno
due sessioni complete di gestione incontri con duplicazione, servitori,
modifiche al layout e riavvio; risolvere perdita di stato/calcoli errati prima
della stabile. Verificare l'usabilità su dispositivo mobile fisico prima di
pubblicizzare il supporto mobile della funzione; dichiarare i limiti di
piattaforma se ha superato le prove soltanto Windows.
**Vincolo:** disabilitare il flag nasconde gli accessi, ma non annulla la
migrazione dello schema. Il downgrade richiede backup precedente e versione
dell'app corrispondente, non l'apertura del nuovo database con un vecchio
eseguibile. Questo documento di pianificazione non autorizza pubblicazioni
o distribuzioni automatiche.

## Checklist di rilascio e confini

La stabile richiede tutte le fasi sopra, dati esistenti conservati, stato
coerente tra editor e lavagna, budget verificato sulle fonti, round-trip dei
backup, prestazioni osservate sull'hardware dichiarato, pacchetti funzionanti
e documentazione inglese/italiana allineata. Ogni criterio non superato mantiene
il rilascio in anteprima/beta. I controlli della nuova funzione non chiudono
altre milestone del redesign ancora aperte.

Rimandati: griglia tattica, automazioni di movimento/portata dei token, nebbia
di guerra, fisica, multiplayer/cloud, automazione di combattimento/dadi,
generazione incontri con IA, import di vault/plugin Obsidian e proiezione della
lavagna ai giocatori/in una finestra separata. La Vista Giocatori in una finestra
OS separata resta la lacuna esistente di R8; non è dimostrata dal video e non
è richiesta per questo rilascio della lavagna locale del GM. Widget per
Paura/conti alla rovescia/personaggi possono seguire, riutilizzando i repository,
dopo aver provato il flusso degli avversari; non sono inclusi implicitamente
in questo primo rilascio essenziale.

## Verifica della pianificazione

La pianificazione originale usava evidenze visive e lettura del codice. Il
2026-12-16 l'utente ha autorizzato l'implementazione e scelto il rilascio 1.0.5+5.
Verifica autorevole delle regole e politica di eliminazione protetta della Fase 0
sono nel contratto delle regole e nell'ADR-018 collegati. Test, benchmark e
pacchetti qui descritti restano **requisiti di rilascio** finché non vengono
registrati gli esiti effettivi: scrivere il piano non dimostra l'avvenuta distribuzione.
