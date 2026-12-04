**English** | [Italiano](ADR-002-single-shared-database.it.md)

# ADR-002: One shared database, partitioned by campaignId

## Status
Accepted

## Context
Embervault manages multiple campaigns. We could give each campaign its own
SQLite file, or share a single database across all campaigns.

## Decision
A single SQLite database backs the whole app install. Every campaign-scoped
table carries a `campaignId` foreign key to `Campaigns`.

## Reasoning
- Simpler backup story: one file to snapshot/restore.
- Cross-campaign search and future "GM reference" content shared across
  campaigns is trivial.
- Relational integrity (foreign keys, cascades) works the same regardless of
  how many campaigns exist.
- A future per-campaign export (`.dhcampaign`, Milestone 7) is still possible
  by filtering every table on `campaignId` — it does not require a
  per-campaign file to begin with.

## Consequences (hard to reverse)
- A future cloud sync design (Milestone 8) that wants per-campaign sync
  granularity has to work at the row level (filter by `campaignId`), not the
  file level. This is a deliberate trade: acceptable because sync is not
  being built yet, and the alternative (per-campaign files) would have made
  cross-campaign features harder today for a benefit we don't need yet.
- Every new campaign-scoped table must remember to add `campaignId` and
  index it; there is no schema-level safety net for forgetting this.
