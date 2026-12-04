[English](ADR-001-persistence.md) | **Italiano**

# ADR-001: Drift (SQLite) per la persistenza

## Stato
Accettata

## Contesto
L'app ha bisogno di uno storage offline-first, interrogabile e relazionale per campagne,
sessioni, personaggi, PNG, luoghi, fazioni, note, incontri,
avversari, ambienti e una tabella di collegamento polimorfica tra tutti
questi elementi. Deve girare su Windows, macOS, Linux, Android e iOS con la stessa
codebase e supportare migrazioni di schema di prima classe.

## Decisione
Usare **Drift** (2.35.0 al momento della stesura) su SQLite, tramite
`drift_flutter` per la configurazione della connessione multipiattaforma.

## Alternative considerate
- **Isar**: scartato. La sua release stabile (3.1.0) non viene pubblicata da
  3 anni; la 4.0 esiste solo come prerelease di sviluppo. Troppo rischioso per costruirci
  una nuova app di produzione.
- **ObjectBox**: database a grafo di oggetti, meno adatto alle query relazionali
  ad hoc di cui il grafo delle entità e la futura Vista Grafo hanno bisogno (join tra
  `EntityLink` e più tabelle di entità).
- **sqflite (raw)**: nessuno strumento di migrazione integrato, richiederebbe un
  versionamento dello schema scritto a mano fin dal primo giorno.

## Conseguenze
- Richiede la generazione di codice con `build_runner` (`drift_dev`) come parte normale del
  ciclo di sviluppo; va rigenerato dopo ogni modifica alle tabelle.
- Abbandonare Drift in futuro significa riscrivere `data/db` e le parti
  specifiche di Drift di ogni implementazione dei repository — ma le interfacce
  dei repository a livello di dominio restano stabili, contenendo l'impatto.
