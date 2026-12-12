[English](ADR-017-optional-tools-and-onboarding.md) | **Italiano**

# ADR-017: Strumenti opzionali, andamento della Paura e tour iniziale

Stato: accettata. Data: 2026-12-12. Ambito: redesign R9/R10.

Impostazioni > Strumenti attiva o disattiva le card della dashboard per Grafo
della conoscenza, Story Canvas, Cronologia, Mappe e Vista Giocatori. La scelta è
salvata come elenco dei moduli *disattivati* (`tools.disabled` nel file delle
impostazioni locali): chi aggiorna continua a vedere tutto e i nomi sconosciuti
vengono ignorati. Nascondere un modulo toglie solo la card: rotte e dati restano
e i deep link continuano a funzionare.

Il riepilogo della campagna mostra una sparkline (`CustomPainter`) delle ultime
40 variazioni di Paura da `fear_history` (nulla finché non ci sono due punti). Il
tour iniziale è un dialog in quattro passi mostrato una sola volta
(`onboarding.seen`); qualsiasi chiusura conta come visto.

Non fatto: audio ambientale locale (serve una dipendenza audio e risorse con
licenza), heatmap di PF/Stress e gli strumenti opzionali albero delle relazioni,
radar e dizionario. I golden test con confronto di pixel previsti da R10 non sono
stati aggiunti: il rendering dipende da font e piattaforma e sarebbe instabile in
CI; restano i test di rendering chiaro/scuro e l'audit dei token colore.
