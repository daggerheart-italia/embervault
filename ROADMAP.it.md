[English](ROADMAP.md) | **Italiano**

# Roadmap

Fette verticali, in ordine. Ogni milestone deve compilare, passare l'analisi
senza avvisi, superare i propri test ed essere verificata manualmente su
desktop e su un form factor mobile prima che inizi la successiva.

## Milestone completate

Queste milestone sono **complete rispetto allo scopo originale**. Completate
non significa che la funzionalità sia completa: il lavoro ancora aperto che
hanno lasciato è elencato nella sezione successiva.

- **Milestone 0 — Fondamenta**: scaffold del progetto, architettura, tema
  scuro, tabelle core del database Drift, Riverpod, go_router, logging,
  window manager, shell responsiva. *Fatta.*
- **Milestone 1 — Campagne**: CRUD delle campagne, dashboard, cambio di
  campagna. *Fatta.*
- **Milestone 2 — Note**: note Markdown, `[[link interni]]`, tag, ricerca.
  *Fatta.*
- **Milestone 3 — Sessione GM**: modalità Sessione, tracker della Paura,
  tracker PF/Stress/Speranza dei giocatori, blocco appunti di sessione, conti
  alla rovescia. *Fatta.*
- **Milestone 4 — Incontri**: libreria Avversari, libreria Ambienti (include i
  contenuti SRD inclusi, vedi ADR-006), costruttore di Incontri, dashboard
  dell'Incontro attivo. *Fatta.*
- **Milestone 5 — Produttività**: palette comandi, scorciatoie
  personalizzabili, drag & drop, menu contestuali, ricerca globale. *Fatta.*
- **Milestone 6 — Sistema di conoscenza**: UI dei backlink, Vista a grafo
  (globale + locale), Story Canvas. *Fatta.*
- **Milestone 7 — Portabilità dei dati**: esportazione/importazione delle
  campagne (zip `.dhcampaign`), backup locali automatici. *Fatta.*
- **Milestone 8 — Architettura di sync**: solo fondamenta — un'interfaccia
  `SyncService` e una Vista Giocatori in sola lettura (ADR-007). *Le
  fondamenta sono fatte; la sync cloud vera e propria non è stata costruita*
  (vedi sotto).

## Lavoro aperto — cosa manca ancora all'app

- **Voci del mondo (PNG, Luoghi, Fazioni)**: CRUD di base rilasciato nella
  1.0.2. Mancano ancora: integrazione con collegamenti/tag/Vista a grafo,
  ricerca globale, esportazione/importazione delle campagne e il selettore di
  collegamenti tra entità.
- **Immagini delle carte**: importare i PDF delle carte in italiano e inglese
  (carte dominio, sottoclassi, origini, comunità, trasformazioni) come
  immagini collegate a ogni voce SRD. Questioni aperte: incluse nell'app o
  scaricate, e licenza di ridistribuzione di Darrington Press.
- **Sync cloud**: esistono solo l'interfaccia `SyncService` e
  `LocalOnlySyncService`. Servono un backend e un protocollo, colonne
  `updatedAt` sulla maggior parte delle tabelle, autenticazione e
  risoluzione dei conflitti (ADR-007).
- **Vista Giocatori in rete / multi-finestra**: oggi è in sola lettura, solo
  personaggi, nella stessa finestra (ADR-007). Possibili sviluppi: finestra OS
  separata, PNG, mappe condivise, note di sessione.
- **Immagini e allegati**: banner delle campagne e ritratti dei personaggi
  esistono nello schema (`bannerImagePath`, `portraitPath`) ma non c'è alcun
  selettore di immagini, e l'export delle campagne non include allegati.
- **Libreria nella ricerca globale**: Avversari, Ambienti e riferimento SRD
  sono ricercabili solo per scheda; la ricerca è un `LIKE` SQL, non FTS5.
- **SRD 2.0**: il dataset incluso riflette l'SRD 2.x.
- **Classi, Domini e scheda del personaggio**: previsti come seguito
  dell'architettura i18n (ADR-008, "Estensioni future").

La separazione repository/dominio, il grafo `EntityLink` e lo schema
partizionato per `campaignId` esistono dalla Milestone 0 proprio perché
questo lavoro richieda solo funzionalità additive, non una riscrittura.
