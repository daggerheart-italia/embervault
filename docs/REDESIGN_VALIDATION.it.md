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
