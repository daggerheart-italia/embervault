[English](REDESIGN_VALIDATION.md) | **Italiano**

# R0/R1 — Registro delle verifiche

Data: 2026-12-07. Ambiente: Windows, Flutter 3.50.2 stable / Dart 3.14.2.

## Implementazione

- Una palette semantica per ciascun tema, con specifiche dei componenti e
  animazioni condivise.
- Preferenze di aspetto salvate nello store delle impostazioni esistente;
  router e dati della campagna vengono mantenuti al cambio tema a caldo.
- Superfici opache su finestre piccole, con contrasto elevato, movimento
  ridotto oppure quando l'utente riduce le trasparenze. Nessuno sfondo o
  skeleton con animazioni continue.
- Route e interfacce dei repository esistenti mantenute. Nessuna modifica
  allo schema, al formato di esportazione o alle dipendenze.
- Verifica del nome nelle risorse e nel titolo Windows, nel titolo Linux,
  nell'etichetta dell'app Android e nei nomi di prodotto/visualizzazione
  macOS e iOS. Gli identificativi di pacchetto restano in minuscolo.
- Vedi [ADR-009](decisions/ADR-009-design-system-and-appearance.it.md) per il
  modello dei token e la scelta delle primitive di animazione native di Flutter.

## Verifiche automatiche e visive

Verifica di regressione ripetuta il 2026-12-09 dopo cache dei temi, disegno
raggruppato della griglia, hover leggero e correzioni dei layout con testo grande:
tutti i 195 test sono superati.

| Verifica | Risultato |
|---|---|
| `flutter analyze --no-pub` | Nessun problema rilevato |
| Suite completa `flutter test --no-pub` | 195 test superati |
| Compilazione Windows debug di R0 | Superata |
| Testo normale e coppie semantiche primo piano/sfondo | WCAG AA, almeno 4,5:1, in entrambe le palette |
| Bordo funzionale rispetto alla superficie rialzata | Almeno 3:1, in entrambe le palette |
| Rilettura delle preferenze / modalità Sistema / scelta a caldo | Superate |
| Movimento ridotto, superfici opache e componenti con testo grande | Superati |
| Flussi esistenti di campagne e sistema di conoscenza | Superati |
| Mantenimento della route della nota e dell'editor al cambio tema | Superato |

`test/redesign_workspaces_test.dart` visita campagne, panoramica, note, editor,
sessione, elenco/editor degli incontri, libreria, grafo, canvas e impostazioni.
Oltre alla vista iniziale, scorre i contenuti costruiti su richiesta, in entrambi
i temi e nelle seguenti configurazioni:

- 375 × 812, testo normale;
- 1280 × 900, testo normale;
- 375 × 812, testo al 200% e movimento ridotto;
- 812 × 375, testo al 200% e movimento ridotto.

L'esecuzione con acquisizione delle schermate produce 88 immagini dei workspace
e quattro immagini della galleria componenti in `build/redesign/`. La revisione
ha coperto superfici chiare/scure, layout desktop e telefono, barra compatta
dell'editor, inquadratura del grafo e leggibilità di canvas e card. Le immagini
dei test usano font di sistema locali e le icone Material incluse; nessun file
binario dei font viene aggiunto al repository.

Per riprodurre le verifiche in Windows PowerShell:

```powershell
$env:EMBERVAULT_SCREENSHOTS = '1'
flutter test --no-pub
```

Si tratta di form factor logici telefono/orizzontale renderizzati su Windows,
non di misure effettuate su un dispositivo Android/iOS. La profilazione su GPU
mobile fisica resta parte delle verifiche di qualità per il rilascio in R10.

## Misure dei frame in modalità profile

La prima esecuzione profile su Windows è terminata: 24 gruppi di route/cambi
tema, per 369 frame. Il tempo massimo di build è stato 58,438 ms, quello di
rasterizzazione 75,709 ms e l'intervallo totale massimo 144,566 ms; 199 intervalli
totali hanno superato 16 ms. Il risultato non soddisfa il criterio di
accettazione delle prestazioni di R1.

Le prove ottimizzate sono terminate il 2026-12-09, con attribuzione tramite timestamp:

| Finestra | Frame | Build massimo | Raster massimo | Intervallo totale massimo | Intervalli >16 ms |
|---|---:|---:|---:|---:|---:|
| Desktop, 1265,6 × 862,4 pixel logici | 439 | 51,006 ms | 41,124 ms | 93,553 ms | 107 |
| Compatta, 376 × 806,4 pixel logici | 537 | 55,364 ms | 251,916 ms | 291,321 ms | 144 |

La verifica funzionale e dei layout è conclusa. Il criterio rigoroso dei 16 ms
non è soddisfatto su questa macchina (Impeller OpenGLESSDF) e non viene segnato
come accettato. Lo sviluppo R2/R3 prosegue su richiesta esplicita del proprietario
del 2026-12-09, mantenendo aperta questa lacuna di prestazioni. Nessuna delle due
prove misura una GPU mobile.

Il programma di verifica riproducibile usa una campagna isolata in memoria con
note, personaggio, sessione, conto alla rovescia, incontro, avversario,
collegamenti del grafo e nodi del canvas. Esegue prima ogni route in entrambi i
temi per portare a regime le cache, poi registra i `FrameTiming` del motore
durante transizioni e cambi tema. Non apre mai il database o le impostazioni
dell'utente. Il risultato comprende i massimi di build, rasterizzazione e
intervallo totale, il numero di frame e quello degli intervalli totali superiori
a 16 ms per ciascuna route.

```powershell
flutter run --profile -d windows -t tool/redesign_profile.dart
flutter run --profile -d windows -t tool/redesign_profile.dart --dart-define=COMPACT_PREVIEW=true
```

I risultati vengono salvati in `build/redesign/profile-desktop.json` e
`build/redesign/profile-phone.json`. Anche la prova compatta usa la GPU desktop.
I tempi di debug e dei widget test non vengono mai usati come prova delle
prestazioni.

## Implementazione e verifica R2/R3 — 2026-12-09

| Controllo | Esito |
|---|---|
| Suite completa, `flutter test --no-pub --concurrency=1` | 209 superati |
| `flutter analyze --no-pub` | Nessun problema rilevato |
| FTS, 10.000 note, sette campioni dopo riscaldamento | 64,868–93,383 ms; p95 prudenziale 93,383 ms, sotto 100 ms |
| Build Windows debug, `lib/main.dart` | Riuscita; `build/windows/x64/runner/Debug/embervault.exe` |
| Conservazione dati v8→v9, migrazioni precedenti, export/import | Superati |
| Layout logici desktop/telefono R2/R3, chiaro/scuro | Superati; otto screenshot ispezionati |
| Dispositivo fisico Android/iOS e GPU mobile | Non misurati |

Log dell'esecuzione finale: `build/redesign/full-tests.log`,
`build/redesign/analyze.log`, `build/redesign/fts-benchmark.json`,
`build/redesign/windows-build.log`.

Il workspace si apre dalla panoramica della campagna tramite una nuova rotta.
I test coprono tre pannelli, ridimensionamento, conservazione degli editor,
attivazione delle schede già aperte, vecchi deep link, cartelle, tipi recenti
nel launcher, isolamento delle campagne e ripristino delle impostazioni.
Nelle finestre compatte compare un pannello, mantenendo il layout affiancato
salvato. Cartelle e organizzazione restano locali al dispositivo e non entrano
nell'export delle campagne.

Le schede del mondo supportano proprietà tipizzate e sezioni Markdown, link,
tag, lookup per grafo/canvas e round-trip nel formato campagna v3. La migrazione
da v8 conserva ID, testo e date e popola l'indice derivato FTS5. Restano
supportate migrazioni e formati di export precedenti. Metadati importati non
validi vengono rifiutati prima di inserire la campagna.

Il benchmark inserisce 10.000 note, cerca un prefisso comune presente in tutte,
esegue un riscaldamento e misura sette chiamate al repository con filtro per
campagna, inclusi ranking SQLite e conversione dei risultati. Il massimo è
la stima prudenziale del p95 per sette campioni; il test mantiene il limite
di 100 ms. Eseguire senza rendering o compilazioni concorrenti:

```powershell
flutter test --no-pub --concurrency=1 test/features/global_search/fts_search_test.dart
```

`test/features/world/world_ui_test.dart` verifica validazione numerica,
salvataggio di proprietà e sezioni, wikilink ripetuti, anteprime mouse,
pressione prolungata e composizione del workspace in entrambi i temi a
1600 × 1000 e 375 × 812. Con `EMBERVAULT_SCREENSHOTS=1` produce otto immagini
R2/R3 in `build/redesign/`. Sono formati logici su Windows, non prove su
dispositivi fisici Android/iOS o GPU mobile. Il limite sui frame di R1
descritto sopra rimane aperto.

## Lavagna incontri (1.0.5+5)

Data: 2026-12-21. Ambiente: Windows, Flutter 3.50.3 stable.

Risultati misurati: `flutter analyze` senza problemi; `flutter test` con 343
test superati, inclusi `test/features/encounter_board/` (Battle Points, persistenza
delle lavagne, portabilità, servizio, compositore, schermate lavagna e builder).

**Non verificato** (requisiti di rilascio ancora aperti): misure di fluidità
p95/p99 su desktop e dispositivo fisico, prova di build dei pacchetti, due sessioni
complete di gestione incontri e usabilità su mobile fisico. Il rilascio resta in
anteprima finché non sono registrati.

### Prestazioni lavagna incontri su desktop

Misura: `tool/encounter_board_profile.dart` in profile mode su Windows, finestra
1280×900, input del mouse simulato, rotta già calda, tempo totale per frame.
Dati grezzi in `build/redesign/profile-encounter-board.json`.

Prima della scheda ridotta, 48 istanze, zoom indietro (3× → 0,1×): p95 66,7 ms,
peggiore 80,1 ms, 25 frame su 42 oltre 16 ms (build p95 19,9 ms, raster p95
22,3 ms). Pan e zoom avanti erano fluidi (p95 ≤ 10 ms).

Dopo (sotto 0,5× la scheda mostra solo nome, PF e Stress), due esecuzioni:
p95 15,6 e 13,0 ms, peggiore 28,8 e 21,1 ms, 3 e 2 frame oltre 16 ms su 54 e 56
(build p95 6,6 e 5,7 ms, raster p95 7,1 e 5,6 ms).

**Limiti:** solo desktop, due esecuzioni, 48 avversari semplici. Restano da
misurare la fixture del piano (100 istanze, 20 schede espanse, 500 nodi misti),
la fixture mobile fisica e l'input-to-response. La soglia 0,5× non è stata
confrontata con alternative.

### Lavagna incontri: fixture del piano su desktop

Misura: `tool/encounter_board_profile.dart --dart-define=PLAN=true` in profile
mode su Windows, finestra 1280×900, input del mouse simulato. Fixture: 100
istanze (20 espanse, 80 compresse) e 500 nodi (400 tra note adesive e gruppi).
Tre fasi da 10 s: pan, zoom, fase mista (pan e zoom alternati verso l'area dei
nodi extra). Obiettivo del piano: p95 di build e raster ≤16,7 ms, ciascuno.

**Prima della versione ridotta di adesive e gruppi:** la fase mista collassava
(309 frame in 10 s, build p95 48,2 ms, raster p95 50,9 ms, peggiore 191,6 ms). Le
varianti hanno mostrato che causa erano i 400 nodi extra (senza di essi: build
4,4 ms, raster 14,8 ms), montati tutti insieme a zoom lontano.

**Dopo** (sotto 0,5× adesive con testo statico, gruppi con solo titolo), due
esecuzioni:

| Fase | frame | build p95 | raster p95 | totale p95 | peggiore |
|---|---|---|---|---|---|
| pan (prova 1 / 2) | 783 / 510 | 2,0 / 2,2 ms | 7,6 / 8,1 ms | 11,8 / 22,7 ms | 18,8 / 29,7 ms |
| zoom (prova 1 / 2) | 563 / 358 | 5,7 / 6,7 ms | 8,3 / 8,6 ms | 13,7 / 26,3 ms | 36,4 / 40,6 ms |
| mista (prova 1 / 2) | 607 / 457 | 10,7 / 11,1 ms | **21,1 / 21,9 ms** | 37,0 / 50,6 ms | 82,9 / 85,3 ms |

Pan e zoom rispettano l'obiettivo per build e raster. **La fase mista no:** il
raster resta sopra 16,7 ms in entrambe le prove, quindi l'obiettivo del piano
non è raggiunto. Solo gruppi (400): raster p95 26,1 ms, build p95 32,9 ms.

**Limiti:** misure rumorose (la prova 2 ha molti più frame lenti anche nel pan),
una sola macchina, avversari tutti uguali. Non misurati: trascinamento, tempo
input-risposta, memoria, dispositivo mobile fisico, ricostruzione delle schede
espanse alla modifica di un nemico. La causa del raster residuo non è indagata.

#### Raster residuo della fase mista: indagine inconcludente

Obiettivo: capire perché il raster p95 della fase mista restava sopra 16,7 ms.
Esperimento: stessa fixture del piano, solo fase mista, due esecuzioni per
variante in ordine alternato. Raster p95 (prova 1 / prova 2):

| Variante | Raster p95 |
|---|---|
| codice attuale | 16,7 / 8,5 ms |
| senza `Clip.antiAlias` sulle schede ridotte | 15,7 / 25,7 ms |
| `RepaintBoundary` su ogni nodo | 13,0 / 41,9 ms |
| nodi lontani ridotti a un rettangolo grigio (limite inferiore) | 6,8 / 15,4 ms |

**Esito:** il rumore tra esecuzioni identiche (da 8,5 a 21,9 ms per il codice
attuale nelle tre esecuzioni complessive; da 6,8 a 15,4 ms anche per i soli
rettangoli grigi) supera le differenze tra le varianti. Nessuna causa è
attribuibile e nessuna correzione è stata applicata. Escluse solo le ombre
(elevazione del tema 0).

**Conseguenza:** la misura precedente (raster 21,1 e 21,9 ms) resta valida come
misura, ma «obiettivo non raggiunto» non è dimostrato su questa macchina. Il
laptop ha due GPU (Intel UHD e RTX 3060), piano energetico «Bilanciato» e altre
applicazioni aperte; non è verificato che incidano. Per decidere servono molte
ripetizioni con mediana, su macchina ferma e con l'app sulla GPU dedicata, o un
dispositivo di riferimento. Lo strumento supporta `--dart-define=PHASE=mixed`.

### Verifica finale 1.0.5 (Flutter 3.50.4)

Data: 2026-12-22. Ambiente: Windows, Flutter 3.50.4 stable (aggiornato dalla 3.50.3
usata per le misure precedenti) con `pubspec.lock` aggiornato (17 pacchetti
transitivi). `flutter analyze` senza problemi; `flutter test` con 345 test
superati. Il workflow di release usa Flutter 3.50.4; la release v1.0.5 è
stata costruita dalla CI su tutte le piattaforme. Le misure di prestazioni
precedenti restano riferite a Flutter 3.50.3.
