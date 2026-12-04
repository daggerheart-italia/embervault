**English** | [Italiano](ADR-001-persistence.it.md)

# ADR-001: Drift (SQLite) for persistence

## Status
Accepted

## Context
The app needs offline-first, queryable, relational storage for campaigns,
sessions, characters, NPCs, locations, factions, notes, encounters,
adversaries, environments, and a polymorphic link table between all of the
above. It must run on Windows, macOS, Linux, Android and iOS with the same
codebase, and support first-class schema migrations.

## Decision
Use **Drift** (2.35.0 at the time of writing) over SQLite, via
`drift_flutter` for cross-platform connection setup.

## Alternatives considered
- **Isar**: rejected. Its stable release (3.1.0) has not been published in
  3 years; 4.0 exists only as a dev prerelease. Too risky to build a new
  production app on.
- **ObjectBox**: object-graph database, weaker fit for the ad-hoc relational
  queries the entity graph and future Graph View need (joins across
  `EntityLink` and multiple entity tables).
- **sqflite (raw)**: no built-in migration tooling, would require hand-rolled
  schema versioning from day one.

## Consequences
- Requires `build_runner` codegen (`drift_dev`) as a normal part of the dev
  loop; regenerate after any table change.
- Migrating away from Drift later is a rewrite of `data/db` and the
  Drift-specific parts of each repository implementation — but domain-layer
  repository interfaces stay stable, containing the blast radius.
