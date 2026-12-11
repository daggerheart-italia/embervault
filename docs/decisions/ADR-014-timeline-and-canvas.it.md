[English](ADR-014-timeline-and-canvas.md) | **Italiano**

# ADR-014: Cronologia e Story Canvas evoluto

Stato: accettata. Data: 2026-12-11. Ambito: redesign R6.

Lo schema v12 aggiunge `timeline_tracks` e `timeline_events` e quattro colonne a
`canvas_nodes` (`kind`, `title`, `width`, `height`). Le righe esistenti diventano
`kind = entity` se hanno un tipo di entità, altrimenti restano `sticky`.

**Cronologia.** Il tempo è un numero intero di giorni senza unità (`startDay`,
`endDay` facoltativo); non c'è un calendario, quindi un calendario fantasy non è
modellato. In futuro si può aggiungere per evento un'etichetta di data libera
senza rompere il formato. Una traccia ha un nome e un indice colore della
palette (condiviso con i pin delle mappe, quindi segue i temi chiaro/scuro); un
evento può collegarsi a una card del mondo con `targetType`/`targetId`, come i
pin. Il disegno è un solo `CustomPainter` (righe, righello, pillole).
`layoutTimeline` è una funzione pura: le pillole di una traccia che si
sovrapporrebbero o distano meno di 6 px diventano un gruppo "+N", così
allontanando lo zoom i tratti densi si compattano e avvicinandolo si separano.
Lo zoom è la rotella o il pinch attorno al puntatore, il pan è un trascinamento,
"adatta" inquadra tutti gli eventi; pressione lunga o clic destro su una riga
aggiunge un evento, un tocco lo modifica, un tocco su un gruppo ci zooma.
`TimelineRepository` è l'unico percorso di scrittura e trasforma un giorno di
fine non successivo all'inizio in un evento di un solo giorno.

**Canvas.** I nodi sono card di entità, note adesive, immagini (un allegato
ADR-012 di proprietà del nodo, tipo `canvasNode`, ruolo `image`) e riquadri di
gruppo con titolo. L'appartenenza ai gruppi è geometrica: trascinando un gruppo
si spostano le card il cui centro è al suo interno; non c'è una colonna padre,
quindi spostare o ridimensionare un riquadro ri-raggruppa da solo. Si costruiscono
solo i nodi che intersecano la vista più un margine di 300 px, ricalcolati dal
`TransformationController`; i collegamenti fuori vista vengono saltati; la
minimappa è un solo painter. Le card di entità e le note restano widget, così i
loro editor continuano a funzionare. Annulla/ripristina (`CanvasHistory`,
Ctrl+Z / Ctrl+Maiusc+Z / Ctrl+Y e pulsanti nell'app bar) è una pila in memoria di
100 comandi che copre spostamento, ridimensionamento, aggiunta e rimozione; si
perde alla chiusura della schermata. Le modifiche di testo di note e titoli dei
gruppi non ne fanno parte (il campo di testo ha il suo annulla). Rimuovendo un
nodo immagine l'allegato resta, così l'annulla funziona; la pulizia degli orfani
lo elimina al prossimo avvio se il nodo resta rimosso.

Il formato `.dhcampaign` v6 aggiunge `timelineTracks` e `timelineEvents`; i nodi
del canvas portano le nuove colonne e i nodi immagine viaggiano come allegati.
All'import gli eventi di una traccia non presente nel file vengono scartati. I
file fino alla v5 si importano ancora.

Non fatto: calendari, dipendenze tra eventi, trascinamento per spostare o
ridimensionare gli eventi (si modificano in un dialog), selezione multipla nel
canvas e annulla delle modifiche di testo tra sessioni.
