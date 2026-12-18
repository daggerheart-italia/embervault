[English](ADR-018-encounter-board-and-battle-points.md) | **Italiano**

# ADR-018: Lavagne incontri e Battle Points

Stato: progetto accettato, implementazione in corso. Data: 2026-12-16.
Rilascio previsto: 1.0.5. Fonti: [piano di rilascio](../ENCOUNTER_BOARD_RELEASE_PLAN.it.md)
e [contratto delle regole verificate](../ENCOUNTER_BOARD_RULES.it.md).

## Proprietà delle lavagne e identità

Aggiungere lavagne appartenenti a una campagna con riferimento opzionale
all'incontro: uno Story Canvas predefinito per campagna e una lavagna principale
per incontro. Ogni nodo appartiene a una lavagna. Migrare i nodi esistenti
verso quella predefinita senza cambiare ID, proprietà degli allegati, posizioni
o bersagli. Mantenere metodi compatibili con l'ambito campagna per lo Story Canvas.

L'unicità dei posizionamenti è `(boardId, entityType, entityId)`. Una scheda
operativa punta all'ID dell'istanza avversario nell'incontro. Gli ID dei modelli
sono riferimenti di libreria, non identità durante il gioco. I gruppi di
servitori hanno appartenenza esplicita e stabile; la sovrapposizione di cornici
geometriche non cambia l'appartenenza al gruppo di combattimento.

## Stato di gioco e politica di eliminazione

I repository incontri restano l'unico percorso di scrittura del combattimento.
I nodi conservano layout/preferenze, non copie di PF/Stress. `currentHp`
esistente indica PF rimanenti e `currentStress` Stress segnato; una duplicazione
parte dai PF massimi del modello e zero Stress segnato. Riapertura, disposizione,
calcolo del budget e annullamento del layout devono conservare lo stato di gioco.

Proteggere l'eliminazione di ogni modello avversario referenziato da istanze.
Il repository rifiuta l'operazione con un errore di stato distinguibile;
l'interfaccia spiega che prima vanno rimossi i riferimenti. I modelli archiviati
restano risolvibili. Si evita così che la cascata delle chiavi esterne esistente
elimini implicitamente partecipanti dalla libreria. Eliminare un incontro
continua a rimuovere lavagna e appartenenze possedute; rimuovere un posizionamento
non elimina un'istanza dell'incontro.

Non aggiungere uno schema di snapshot della meccanica in questo rilascio.
Le modifiche ai modelli mantengono la semantica reattiva attuale: difficoltà,
massimi, attacchi e capacità referenziati possono riflettere il modello, ma
PF/Stress correnti, condizioni e stato sconfitto non si azzerano. Mostrare il
limite quando si offre la modifica di un modello in uso. Una modalità futura
con meccanica congelata richiede migrazione e contratto di localizzazione separati.

## Budget e creazione

Usare il profilo versionato `daggerheart-srd-battle-points-v1`, supportato da
pagina 72 dell'SRD 1.0 e confrontato con pagine 93–94 dell'SRD 2.0. Formula,
costi, modificatori automatici della composizione, applicazione singola,
gruppi parziali prudenziali e vettori di test sono nel contratto delle regole.
Conservare in una bozza persistente numero di PG, rango dell'incontro, ruoli
canonici/quantità, profilo delle regole, scelte del GM e correzioni esplicite.

Il compositore crea incontro, istanze, gruppi espliciti di servitori e
posizionamenti iniziali in un'unica transazione sicura in caso di ripetizione,
restituendo gli ID reali delle istanze. Annullamento/errore non lascia incontri
parziali. Gli incontri attivi si modificano esplicitamente e non si rigenerano
dalla bozza. L'opzione di budget sui danni registra l'intento senza riscrivere
implicitamente espressioni dei danni o modelli.

## Layout, backup e pubblicazione

La cronologia del layout resta separata dalle operazioni di combattimento.
Le geometrie si salvano a fine gesto; il recupero del viewport valida coordinate
finite. Usare rotte aggiuntive nei router principale e dei pannelli, con
validazione delle rotte salvate. Le prossime versioni di schema/export includono
lavagne, appartenenze, geometria, viewport e identità di bozza/regole. Importare
i formati precedenti supportati nelle lavagne predefinite, conservando stato
delle istanze e riferimenti agli allegati.

In questo rilascio le lavagne sono dati privati del GM. I backup completi
`.dhcampaign` le includono; wiki/Markdown filtrati no. Non sono implicati Vista
Giocatori in finestra OS separata, sincronizzazione remota, iniziativa o
combattimento automatici. Lo stato di rilascio dipende da nuove prove di
migrazione, dominio, interfaccia e prestazioni: accettare il progetto non
dichiara la funzione implementata o verificata.
