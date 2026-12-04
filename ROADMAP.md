**English** | [Italiano](ROADMAP.it.md)

# Roadmap

Vertical slices, in order. Each milestone must compile, analyze clean, pass
its tests, and be manually verified on desktop + one mobile form factor
before the next one starts.

## Completed milestones

These milestones are **complete as originally scoped**. Completed does not
mean feature-complete: the open work they left behind is listed in the next
section.

- **Milestone 0 — Foundation**: project scaffold, architecture, dark theme,
  Drift database core tables, Riverpod, go_router, logging, window manager,
  responsive shell. *Done.*
- **Milestone 1 — Campaigns**: Campaign CRUD, dashboard, campaign switching.
  *Done.*
- **Milestone 2 — Notes**: Markdown notes, `[[internal links]]`, tags,
  search. *Done.*
- **Milestone 3 — GM Session**: Session mode, Fear tracker, player
  HP/Stress/Hope tracker, session scratchpad, countdowns. *Done.*
- **Milestone 4 — Encounters**: Adversary library, Environment library
  (includes bundled SRD content, see ADR-006), Encounter builder, Active
  Encounter dashboard. *Done.*
- **Milestone 5 — Productivity**: Command palette, hotkey customization,
  drag & drop, context menus, global search. *Done.*
- **Milestone 6 — Knowledge system**: backlinks UI, Graph View (global +
  local), Story Canvas. *Done.*
- **Milestone 7 — Data portability**: campaign export/import (`.dhcampaign`
  zip), automatic local backups. *Done.*
- **Milestone 8 — Sync architecture**: groundwork only — a `SyncService` seam
  and a read-only Player View (ADR-007). *The groundwork is done; the actual
  cloud sync is not built* (see below).

## Open work — what the app is still missing

- **World entries (NPCs, Places, Factions)** — basic CRUD shipped in 1.0.2.
  Still missing: links/tags/Graph View integration, global search, campaign
  export/import, and the entity-link picker lookup.
- **Card images** — import the Italian and English card PDFs (domain cards,
  subclasses, origins, communities, transformations) as images attached to
  each SRD entry. Open questions: bundle vs. download, and Darrington Press
  redistribution license.
- **Cloud sync** — only the `SyncService` seam and `LocalOnlySyncService`
  exist. Needs a backend and protocol, `updatedAt` columns on most tables,
  authentication and conflict resolution (ADR-007).
- **Networked / multi-window Player View** — today it is read-only,
  characters only, in the same window (ADR-007). Candidates: a separate OS
  window, NPCs, shared maps, session notes.
- **Images and attachments** — campaign banners and character portraits exist
  in the schema (`bannerImagePath`, `portraitPath`) but no image picker
  exists, and campaign export bundles no attachments.
- **Library search in global search** — Adversaries, Environments and SRD
  reference are only searchable per tab; search is SQL `LIKE`, not FTS5.
- **SRD 2.0** — the bundled dataset reflects SRD 2.x.
- **Classes, Domains and character sheet** — planned as a follow-up to the
  i18n architecture (ADR-008, "Future extensions").

The repository/domain separation, the `EntityLink` graph and the
`campaignId`-partitioned schema exist from Milestone 0 specifically so that
this work only requires additive features, not a rewrite.
