**English** | [Italiano](ADR-003-polymorphic-entity-graph.it.md)

# ADR-003: Polymorphic EntityLink/EntityTag instead of per-pair join tables

## Status
Accepted

## Context
Almost any entity (NPC, Location, Faction, Note, Session, Encounter,
Adversary, Environment, Countdown, Character) can reference almost any other
entity (an NPC belongs to a Faction, a Note mentions an NPC, a Location links
to another Location, ...). Modeling every pair as its own join table would
mean a combinatorial explosion of tables, and would still need to grow every
time a new entity type is added.

## Decision
One generic `EntityLink` table: `(sourceType, sourceId, targetType, targetId,
relationLabel?)`, where the `*Type` columns are string constants frozen in
`core/constants/entity_types.dart`. `EntityTag` follows the same shape for
tagging. This is also the backbone for backlinks and the future Graph View.

## Consequences
- No database-level foreign key can point "into" a polymorphic reference
  (SQLite has no union-typed FK). Referential integrity across types is
  enforced at the application/repository layer, backed by tests — not by the
  schema.
- The `entityType` strings are effectively part of the schema even though
  they're not a SQL enum: renaming one requires a data migration, not just a
  code rename. Treat `entity_types.dart` as append-only in practice.
- Adding a brand-new entity type never requires a migration to `EntityLink`
  itself — only a new constant.
