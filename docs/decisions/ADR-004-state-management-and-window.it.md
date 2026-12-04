[English](ADR-004-state-management-and-window.md) | **Italiano**

# ADR-004: Riverpod, go_router e window_manager

## Stato
Accettata

## Gestione dello stato: Riverpod
`flutter_riverpod` (3.x) offre dependency injection sicura a compile-time, provider
che non hanno bisogno di `BuildContext` e supporto di prima classe per le
query reattive basate su stream che Drift produce. Bloc è stato valutato e
scartato perché troppo cerimonioso per schermate dominate dal CRUD; GetX è stato scartato per
il suo stato globale non tipizzato e la scarsa testabilità.

Convenzione (vedi `../../ARCHITECTURE.it.md`): provider semplici scritti a mano per la DI
di base (database, logger, impostazioni, window manager), generazione di codice `@riverpod`
riservata ai notifier di feature con un comportamento effettivo.

## Routing: go_router
Pacchetto first-party, `StatefulShellRoute.indexedStack` si adatta fin da subito al modello di navigazione
multi-sezione persistente ed è la strada naturale verso i deep link in futuro. Il
team Flutter lo descrive come feature-complete (manutenzione solo per bugfix) —
accettabile per le nostre esigenze, dato che non aspettiamo nuove funzionalità di go_router.

## Finestre desktop: window_manager
Gestisce lo stato a schermo intero/massimizzato/in finestra, i preset di dimensione, la persistenza
delle dimensioni e il posizionamento multi-monitor su Windows/macOS/Linux. Attivamente
manutenuto dall'organizzazione leanflutter, ma in migrazione pubblica verso un nuovo
core nativo (`libnativeapi`) in una futura versione major — qualcosa da
ricontrollare prima di qualsiasi aggiornamento di versione major, dato che la superficie API di base da cui
dipendiamo (`setFullScreen`, `setBounds`, `maximize`) potrebbe cambiare forma.

## Scartato: flutter_adaptive_scaffold
Inizialmente valutato per la shell desktop/tablet/telefono (è pubblicato
dal team Flutter), ma verificato come **discontinued** su pub.dev prima di aggiungerlo.
Sostituito con un piccolo `AdaptiveShell` scritto a mano
(`lib/shared/widgets/adaptive_shell.dart`) guidato dagli stessi
`Breakpoints` usati ovunque, senza costi reali dato che la shell
richiede solo il passaggio tra rail e bottom-nav.

## Una nota sulla verifica
Sia `flutter_adaptive_scaffold` (discontinued) sia `sqlite3_flutter_libs`
(svuotato, "no longer does anything" dalla 0.6.0) sono stati individuati controllando
direttamente pub.dev prima di sceglierli, non fidandosi della familiarità
pregressa con il pacchetto. Anche `go_router` 18.x ha richiesto un
SDK Flutter più recente di quello inizialmente installato (include i nuovi
pacchetti `material_ui`/`cupertino_ui`) — risolto aggiornando Flutter
all'ultima versione stabile (3.47.4) invece di fare il downgrade di go_router. Ricontrollare
lo stato di manutenzione di ogni nuova dipendenza prima di aggiungerla.
