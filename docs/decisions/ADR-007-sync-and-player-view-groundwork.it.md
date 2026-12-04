[English](ADR-007-sync-and-player-view-groundwork.md) | **Italiano**

# ADR-007: Architettura di sincronizzazione e Vista Giocatore — solo fondamenta

## Stato
Accettata

## Contesto
La Milestone 8 in `../../ROADMAP.it.md` recita: "fondamenta per una futura sincronizzazione cloud /
Vista Giocatore (nessun backend cloud rilasciato qui)." Tutto ciò che precede questa
milestone presuppone un unico database SQLite locale su un solo dispositivo (ADR-002);
nulla nell'app comunica con la rete per i dati di campagna, e questo resta
vero anche dopo questa milestone.

"Fondamenta" ha bisogno di un significato concreto e circoscritto, invece di trasformarsi in
un esercizio architetturale senza fine. Questo ADR definisce cosa è stato effettivamente rilasciato e
cosa è deliberatamente rimandato.

## Decisione
1. **Un punto di innesto `SyncService`** (`features/sync/domain/sync_service.dart`):
   `watchStatus()` (uno stream `SyncStatus`: `localOnly | connected | syncing |
   error`) e `connect()`. L'unica implementazione è
   `LocalOnlySyncService`, che riporta sempre `localOnly` e fa sì che
   `connect()` lanci `UnsupportedError` — non c'è alcun backend a cui connettersi.
   Impostazioni > Sincronizzazione mostra questo stato con una spiegazione, così "i miei dati
   vanno da qualche parte?" ha una risposta onesta nell'interfaccia invece di restare
   senza risposta. Ogni funzionalità già funziona pienamente offline a prescindere da
   questo punto di innesto; oggi nulla dipende da `SyncStatus` per la correttezza.
2. **Una Vista Giocatore in sola lettura** (`features/player_view`): una schermata
   reale e funzionante — non un abbozzo — che elenca i personaggi di una campagna con PF/Stress/
   Armatura/Speranza, senza controlli di modifica, senza campi riservati al GM (niente note).
   Raggiungibile dalla voce "Vista Giocatore" di una campagna. È utile *oggi*, senza
   alcuna rete: il GM la mette su un secondo monitor o condivide quella finestra.
   È anche la forma naturale che una Vista Giocatore in rete riutilizzerebbe
   — stessa proiezione in sola lettura, solo alimentata da una replica sincronizzata invece che
   direttamente dal database locale.
3. **Deliberatamente non fatto**, e perché:
   - **Nessuna nuova colonna `updatedAt`.** Una vera sincronizzazione last-write-wins richiede che
     ogni tabella con ambito di campagna abbia timestamp di modifica coerenti,
     e diverse tabelle non li hanno ancora (`Adversaries`,
     `Environments`, `Tags`, `EntityTags`, `EntityLinks` ha solo `createdAt`,
     `CanvasNodes`, `EncounterAdversaries`, `Countdowns`,
     `Sessions`). Adeguare ~8 tabelle e il percorso di aggiornamento di ogni repository
     per un backend che ancora non esiste è stato giudicato non utile da fare
     in via speculativa — aggiungere la colonna a una tabella quando arriverà il lavoro di
     sincronizzazione che ne ha davvero bisogno, migrazione per migrazione, non tutto subito.
   - **Nessuna sincronizzazione di rete effettiva.** Niente backend, niente autenticazione, niente
     risoluzione dei conflitti, nessuna implementazione di `connect()`. Costruire un backend
     giocattolo solo per avere "qualcosa" sarebbe peggio di un punto di innesto onesto + uno
     stub `LocalOnlySyncService` — andrebbe comunque buttato
     una volta scelto un backend/protocollo reale.
   - **La Vista Giocatore è nella stessa finestra, non in una finestra di sistema separata.** Un vero
     supporto multi-finestra richiede un pacchetto dedicato (ad es.
     `desktop_multi_window`) con le proprie problematiche di IPC/condivisione dello stato.
     Aggiungere quella dipendenza per una sola schermata, così tardi, è stato giudicato più rischioso
     che utile; il GM può già spostare/ridimensionare la finestra esistente, il che copre
     il caso d'uso del "secondo schermo" senza di essa.

## Conseguenze
- Aggiungere in futuro un vero backend di sincronizzazione coinvolge: `SyncService` (nuova
  implementazione, ad es. basata su un client websocket/HTTP), le colonne
  `updatedAt` mancanti (aggiunte tabella per tabella, ciascuna con la propria migrazione, man mano che
  i dati di quella tabella iniziano ad aver bisogno di sincronizzarsi) e un livello di risoluzione dei conflitti
  che oggi non esiste in alcuna forma. Nulla di tutto ciò è progettato qui, oltre a
  "last-write-wins tramite timestamp è il default presunto" — un design vero
  dovrebbe riesaminare questo presupposto rispetto al backend che verrà scelto.
- L'elenco dei personaggi in sola lettura della Vista Giocatore legge solo
  `charactersForCampaignProvider` — se in futuro servirà di più (PNG, una mappa condivisa,
  note di sessione), sarà un'aggiunta, non una riscrittura.
- `SyncStatus.connected`/`.syncing`/`.error` sono irraggiungibili oggi (nessuna
  implementazione li produce mai) — esistono perché `SyncStatus` non
  debba cambiare forma in modo incompatibile quando arriverà un vero backend.
