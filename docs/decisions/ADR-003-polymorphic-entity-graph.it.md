[English](ADR-003-polymorphic-entity-graph.md) | **Italiano**

# ADR-003: EntityLink/EntityTag polimorfici invece di tabelle di join per ogni coppia

## Stato
Accettata

## Contesto
Quasi ogni entità (PNG, Luogo, Fazione, Nota, Sessione, Incontro,
Avversario, Ambiente, Countdown, Personaggio) può fare riferimento a quasi qualsiasi altra
entità (un PNG appartiene a una Fazione, una Nota menziona un PNG, un Luogo è collegato
a un altro Luogo, ...). Modellare ogni coppia come una propria tabella di join
significherebbe un'esplosione combinatoria di tabelle, che dovrebbero comunque crescere
ogni volta che si aggiunge un nuovo tipo di entità.

## Decisione
Un'unica tabella generica `EntityLink`: `(sourceType, sourceId, targetType, targetId,
relationLabel?)`, dove le colonne `*Type` sono costanti stringa congelate in
`core/constants/entity_types.dart`. `EntityTag` segue la stessa forma per
l'etichettatura. È anche la spina dorsale per i backlink e la futura Vista Grafo.

## Conseguenze
- Nessuna chiave esterna a livello di database può puntare "dentro" un riferimento polimorfico
  (SQLite non ha FK di tipo union). L'integrità referenziale tra tipi è
  garantita a livello di applicazione/repository, supportata da test — non dallo
  schema.
- Le stringhe `entityType` fanno di fatto parte dello schema anche se
  non sono un enum SQL: rinominarne una richiede una migrazione dei dati, non solo
  una rinomina nel codice. In pratica, trattare `entity_types.dart` come append-only.
- Aggiungere un tipo di entità completamente nuovo non richiede mai una migrazione di `EntityLink`
  stessa — solo una nuova costante.
