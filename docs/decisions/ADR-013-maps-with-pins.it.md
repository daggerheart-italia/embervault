[English](ADR-013-maps-with-pins.md) | **Italiano**

# ADR-013: Mappe con pin

Stato: accettata. Data: 2026-12-11. Ambito: redesign R5.

Lo schema v11 aggiunge `campaign_maps` e `map_pins`, entrambe eliminate a
cascata dalla campagna (i pin dalla loro mappa). L'immagine di base di una mappa
è un allegato ADR-012 (`ownerType` `map`, ruolo `base`), salvato senza ritaglio.
Le posizioni dei pin sono normalizzate 0..1, così valgono per qualsiasi
dimensione dell'immagine; `MapRepository` le limita a ogni scrittura, ed è
anche l'unico percorso usato dalla UI. Un pin può collegarsi a una card del
mondo con le colonne `targetType`/`targetId` invece di righe `EntityLink`: un
solo record da mantenere coerente, al prezzo di non avere ancora i backlink
delle mappe nel grafo. Il colore di un pin è un indice sui ruoli della palette
(`mapPinColors`), non un valore ARGB, così segue i temi chiaro/scuro e la regola
"solo token".

Il disegno usa un solo `CustomPainter` dentro l'`InteractiveViewer`, non un
widget per pin. Il canvas viene scalato di `1/zoom` per ogni marcatore, così i
pin hanno dimensione costante sullo schermo; i layout di glifi ed etichette sono
in cache (non dipendono dallo zoom) e il painter si ridisegna dal
`TransformationController`. I pin sono raggruppati su una griglia in coordinate
schermo e riraggruppati a ogni ridisegno; un test verifica che un passaggio su
200 pin resti ben sotto un frame. Toccando un gruppo si ingrandisce; toccando un
pin lo si modifica (etichetta, icona, colore, card collegata con peek e
apertura); pressione lunga o clic destro aggiunge un pin; l'app bar elenca i pin
e centra la vista su uno.

Il formato `.dhcampaign` v5 aggiunge `maps` e `mapPins`; l'immagine di base
viaggia come allegato. All'import i pin di una mappa non presente nel file
vengono scartati e le coordinate limitate.

Non fatto: mappe annidate (un pin che apre una mappa figlia), trascinare un pin
per spostarlo (la posizione si imposta alla creazione) e backlink dalle card
alle mappe che le fissano.
