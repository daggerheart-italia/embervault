[English](ADR-012-managed-attachments.md) | **Italiano**

# ADR-012: Allegati immagine gestiti

Stato: accettata. Data: 2026-12-11. Ambito: redesign R4.

Lo schema v10 aggiunge `attachments`: un'immagine gestita per ciascuna terna
(`ownerType`, `ownerId`, `role`), dove `ownerType` è un valore di `EntityTypes`.
La tabella è generica, così le mappe di R5 la riusano senza un'altra
migrazione. Non c'è foreign key verso il proprietario (stesso compromesso
dell'ADR-003): le righe vengono eliminate a cascata con la campagna e
`AttachmentService.sweepOrphans` rimuove le righe di personaggi e voci del
mondo eliminati, più i file senza riga, una volta per avvio.

I byte stanno in `<app support>/attachments/<id>.<ext>`. Scegliendo
un'immagine, viene copiata lì dopo un ritaglio a proporzioni fisse (banner
16:9, ritratto 1:1) fatto con un `InteractiveViewer` catturato da un
`RepaintBoundary`: nessuna dipendenza per il ritaglio. Il ritaglio viene
ricodificato in PNG, quindi l'animazione di GIF/WebP si perde per scelta. Tipi
accettati: PNG, JPG, WebP e GIF, fino a 10 MB. Le miniature si ottengono
decodificando alla dimensione di visualizzazione (`cacheWidth`), non vengono
salvate.

Il formato `.dhcampaign` v4 elenca le righe degli allegati in `data.json` e
salva i byte come `attachments/<id>.<ext>` nello zip. L'import li tratta come
non attendibili: controlla campagna proprietaria, estensione, tipo di
proprietario, dimensione e presenza del file; le righe senza file vengono
saltate e i file scritti prima di un import fallito vengono rimossi. I file
v1–v3 si importano ancora.

`campaigns.bannerImagePath` e `characters.portraitPath` restano nello schema ma
inutilizzati; la fonte di verità sono le righe di `attachments`.

Il banner della campagna è lo sfondo della card e dell'app bar del dettaglio,
sotto uno scrim del colore della superficie per la leggibilità del testo
(`AttachmentImage`). Non fatto: il ritaglio libero è rimandato.
