[English](ADR-011-world-knowledge-and-search.md) | **Italiano**

# ADR-011: Metadati del mondo e indice derivato per la ricerca testuale

Stato: accettata. Data: 2026-12-09. Ambito: redesign R3.

Lo schema v9 aggiunge due array JSON alle voci del mondo: proprietà tipizzate
e sezioni Markdown con titolo. La migrazione conserva campi, ID e timestamp
esistenti. I valori delle proprietà possono essere testi, numeri finiti,
booleani e date di calendario valide. Le operazioni transazionali di lettura,
modifica e scrittura preservano le modifiche agli altri metadati.

Le voci del mondo sono integrate con tag, relazioni manuali, wikilink,
lookup per grafo e canvas, ricerca ed esportazione delle campagne.
Il formato campagna v3 include queste voci e i relativi metadati; i formati
precedenti restano leggibili. L'importazione valida i metadati prima di
inserire i dati della campagna. L'eliminazione rimuove i riferimenti polimorfici.

SQLite FTS5 indicizza i contenuti delle campagne e l'SRD globale. I trigger
mantengono aggiornato l'indice derivato, comprese le scritture effettuate
dall'importazione e dal popolamento iniziale. Intervalli stabili di rowid
rendono gli aggiornamenti indipendenti dalle dimensioni dei contenuti
indicizzati. I token del tipo di entità sono indicizzati, così il ranking
per tipo interseca le liste dei documenti corrispondenti prima di caricare
i metadati da visualizzare. I termini di ricerca sono token Unicode tra
virgolette con corrispondenza per prefisso; il testo dell'utente non può
introdurre sintassi FTS. La ricerca limitata a una campagna include anche
i documenti della libreria globale. Le identità canoniche deduplicano le
traduzioni e i risultati mostrano la lingua preferita, quando disponibile.

L'indice FTS può essere ricostruito ed è escluso dagli export; la fonte dei
dati della campagna resta nelle tabelle di dominio. I lookup delle entità
sono stream reattivi, rilasciati automaticamente quando non hanno più
consumatori. Le anteprime al passaggio del mouse e i pannelli aperti con
pressione prolungata restano in sola lettura, annullano gli overlay in
sospeso alla rimozione del widget, durante lo scorrimento o quando il
pannello viene nascosto, e consentono la navigazione tramite le rotte esistenti.
