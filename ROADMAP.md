# Roadmap

Vertical slices, in order. Each milestone must compile, analyze clean, pass
its tests, and be manually verified on desktop + one mobile form factor
before the next one starts.

- **Milestone 0 — Foundation** (this milestone): project scaffold,
  architecture, dark theme, Drift database core tables, Riverpod, go_router,
  logging, window manager, responsive shell. *Done.*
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
- **Milestone 8 — Sync architecture**: groundwork for a future cloud sync /
  Player View (no cloud backend shipped here). *Done.*

The repository/domain separation, the `EntityLink` graph and the
`campaignId`-partitioned schema exist from Milestone 0 specifically so that
6-8 don't require a rewrite — only additive features.
