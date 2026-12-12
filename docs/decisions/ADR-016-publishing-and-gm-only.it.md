[English](ADR-016-publishing-and-gm-only.md) | **Italiano**

# ADR-016: Pubblicazione e flag "solo GM"

Stato: accettata. Data: 2026-12-12. Ambito: redesign R8.

Lo schema v14 aggiunge `gm_only` a `notes` e `world_entries`. Il flag non è una
modifica del contenuto: impostarlo non registra revisioni e non cambia
`updatedAt`.

`PublishingService` produce uno zip Markdown o una wiki HTML autosufficiente in
sola lettura (una pagina per voce, un indice con filtri per tipo e ricerca
lato client, nessun accesso alla rete, nessuno script che carichi risorse).
Entrambi gli output nascono da un unico snapshot filtrato: elementi nel cestino
ed elementi solo GM vengono rimossi *prima* del rendering, quindi nessun passo
successivo può farli trapelare. I wikilink verso pagine nascoste diventano testo
semplice e l'indice di ricerca usa lo stesso snapshot. Il Markdown viene prima
sottoposto a escape HTML e poi formattato (`markdownToHtml`), quindi l'HTML
scritto in una nota non arriva mai all'output.

Il formato di backup della campagna (`.dhcampaign`, v8) conserva gli elementi
solo GM: è un backup, non una pubblicazione. I file più vecchi si importano con
`gmOnly` a false.

Non fatto: la Vista Giocatori in una finestra di sistema separata. L'API
multi-finestra di `window_manager` 0.7 non era verificabile qui e richiede
modifiche al runner nativo, quindi la Vista Giocatori resta una schermata
dell'app.
