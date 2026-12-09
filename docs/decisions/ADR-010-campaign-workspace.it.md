[English](ADR-010-campaign-workspace.md) | **Italiano**

# ADR-010: Workspace della campagna

Stato: accettata. Data: 2026-12-09. Ambito: redesign R2.

Il workspace introduce una rotta aggiuntiva, `/campaigns/:id/workspace`.
Le rotte esistenti restano valide. Ogni scheda visitata conserva il proprio
navigatore e lo stato dell'editor; le schede nascoste sospendono i ticker e
non possono ricevere il focus. Le schede ripristinate vengono montate solo
quando servono. I navigatori interni non inviano aggiornamenti della rotta
al sistema, così la loro cronologia non sostituisce l'URL del workspace.
La navigazione verso una scheda già aperta la attiva.

Il layout contiene al massimo 32 schede e tre pannelli visibili e
ridimensionabili. Le finestre compatte mostrano il pannello attivo,
conservando il layout affiancato salvato. Schede, proporzioni, cartelle,
assegnazioni alle cartelle e tipi di entità creati di recente vengono
salvati per campagna nell'archivio locale delle impostazioni già esistente.
Le cartelle organizzano il workspace del dispositivo: non introducono
sottopagine nel modello di dominio e non modificano l'export delle campagne.
Le scritture delle impostazioni vengono serializzate e sostituiscono il file
in modo atomico.

La barra laterale riunisce le schede della campagna e offre filtri,
ordinamento e selezione multipla. Un launcher con ricerca permette di creare
i tipi di entità esistenti. Le mappe restano previste per R5.
Lo scope del pannello fornisce a link e anteprime le azioni per aprire una
scheda accanto a quella corrente, senza accoppiare i repository di dominio
alla navigazione.
