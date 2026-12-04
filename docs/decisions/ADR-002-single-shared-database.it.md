[English](ADR-002-single-shared-database.md) | **Italiano**

# ADR-002: Un unico database condiviso, partizionato per campaignId

## Stato
Accettata

## Contesto
Embervault gestisce più campagne. Potremmo dare a ogni campagna il proprio
file SQLite, oppure condividere un unico database tra tutte le campagne.

## Decisione
Un unico database SQLite supporta l'intera installazione dell'app. Ogni
tabella con ambito di campagna ha una chiave esterna `campaignId` verso `Campaigns`.

## Motivazioni
- Backup più semplice: un solo file da salvare/ripristinare.
- La ricerca tra campagne e i futuri contenuti di "riferimento per il GM" condivisi
  tra le campagne diventano banali.
- L'integrità relazionale (chiavi esterne, cascate) funziona allo stesso modo
  indipendentemente dal numero di campagne.
- Una futura esportazione per singola campagna (`.dhcampaign`, Milestone 7) resta
  possibile filtrando ogni tabella per `campaignId` — non richiede
  un file per campagna fin dall'inizio.

## Conseguenze (difficili da invertire)
- Un futuro design di sincronizzazione cloud (Milestone 8) che voglia una granularità
  di sincronizzazione per campagna deve lavorare a livello di riga (filtrando per `campaignId`), non
  a livello di file. È un compromesso deliberato: accettabile perché la sincronizzazione non
  è ancora in costruzione, e l'alternativa (file per campagna) avrebbe reso
  più difficili oggi le funzioni tra campagne, per un beneficio che non ci serve ancora.
- Ogni nuova tabella con ambito di campagna deve ricordarsi di aggiungere `campaignId` e
  di indicizzarlo; non c'è alcuna protezione a livello di schema contro la dimenticanza.
