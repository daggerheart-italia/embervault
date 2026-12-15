**English** | [Italiano](README.it.md)

# Embervault

A fast GM companion for **Daggerheart** campaigns — session prep, live
session tooling, and campaign knowledge management. Not a virtual tabletop.

Embervault is a Flutter app for Windows, macOS, Android, iOS (and Linux on a
best-effort basis). It is offline-first: everything lives in a local SQLite
database and works without a network connection.

## Contents

- [Features](#features)
- [SRD content and credits](#srd-content-and-credits)
- [Getting started](#getting-started)
- [Development](#development)
- [Architecture](#architecture)
- [Design decisions](#design-decisions)
- [Roadmap and known gaps](#roadmap-and-known-gaps)
- [Supported platforms and downloads](#supported-platforms-and-downloads)
- [Documentation index](#documentation-index)
- [License](#license)

## Features

- **Campaign workspace** — saved tabs, up to three resizable panes, folders,
  sidebar filters and a searchable creation launcher. Compact windows show the
  active pane. Open it from the campaign overview toolbar.
- **World knowledge** — typed properties, Markdown sections, tags, relations,
  hover/touch previews and FTS5 search including the SRD. Campaign exports include
  world entries and metadata; workspace organization stays local to the device.
- **Campaigns** — create, switch and manage multiple campaigns, each with a
  dashboard.
- **Notes** — Markdown notes with `[[internal links]]`, tags and search.
- **GM Session mode** — Fear tracker, per-player HP/Stress/Hope tracker,
  session scratchpad, countdowns.
- **Library and Encounters** — Adversary and Environment libraries (bundled SRD
  content plus your own homebrew), an Encounter builder and an Active Encounter
  dashboard. Browse the rest of the SRD (classes, domains, ancestries,
  weapons, armor, …) in the Library.
- **Productivity** — command palette, customizable hotkeys, drag & drop,
  context menus, global search.
- **Knowledge system** — backlinks, Graph View (global and local) and Story
  Canvas on top of a polymorphic entity-link graph.
- **World entries** — NPCs, Places and Factions per campaign.
- **Data portability** — campaign export/import (`.dhcampaign` zip) and
  automatic local database backups.
- **Player View** — a read-only view of a campaign's characters, meant for a
  second screen.
- **English and Italian UI**, switchable at any time from Settings > Language.
- **Light and dark themes** with a saved System/Light/Dark choice in Settings >
  Appearance, reduced transparency and a built-in component gallery.

## SRD content and credits

Embervault bundles the **Daggerheart System Reference Document** (Adversaries,
Environments, Classes, Subclasses, Domains, Ancestries, Communities,
Abilities, Weapons, Armor, Items, Consumables, Transformations, Motherboard
Augments), in English and Italian, under the **Darrington Press Community
Gaming License (DPCGL)**.

Required attribution (also shown in-app under Library > About):

> This product includes materials from the Daggerheart System Reference
> Document, © Critical Role, LLC, under the terms of the Darrington Press
> Community Gaming License. More information at www.daggerheart.com.

Anything beyond the SRD (the full rulebook, official art, third-party
homebrew) is never bundled; add your own homebrew Adversaries/Environments per
campaign instead. Embervault is not affiliated with or endorsed by Darrington
Press or Critical Role.

## Getting started

Requires Flutter 3.47+ (stable channel).

```
flutter pub get
dart run build_runner build -d   # regenerate Drift/Riverpod codegen
flutter run -d windows           # or macos / linux / chrome / an attached device
```

## Development

```
flutter analyze
flutter test
```

Run `dart run build_runner watch -d` while editing `lib/data/db/**` or any
`@riverpod`-annotated file, so generated code stays in sync. After editing
`lib/l10n/*.arb`, run `flutter gen-l10n`.

## Architecture

Full detail: [`ARCHITECTURE.md`](ARCHITECTURE.md). In short:

- **Layers**: Presentation (Flutter widgets, per feature) → Application/Domain
  (entities, repository interfaces) → Data (repository implementations, Drift
  DAOs, file storage) → Infrastructure (window_manager, path_provider,
  logging). Code is organized feature-first: `lib/app`, `lib/core`,
  `lib/shared`, `lib/features/<feature>/{domain,data,presentation}`.
- **State**: Riverpod. Plain hand-written providers for simple DI; `@riverpod`
  codegen for feature notifiers with real behavior.
- **Navigation**: go_router (`StatefulShellRoute.indexedStack`) with a
  hand-rolled `AdaptiveShell` (rail on desktop/tablet, bottom navigation on
  phones).
- **Persistence**: one Drift/SQLite database, schema versioned with
  migrations and migration tests (`drift_schemas/`).
- **Entity graph**: generic `EntityLink` and `EntityTag` tables connect any
  entity to any other; they power backlinks and the Graph View.
- **Search**: plain SQL `LIKE`, scoped per feature (global search covers
  Campaigns, Notes, Characters and Encounters).

## Design decisions

The reasoning behind the major technical choices is recorded as Architecture
Decision Records in [`docs/decisions/`](docs/decisions/). A summary of each:

| ADR | Decision | Why |
| --- | --- | --- |
| [001](docs/decisions/ADR-001-persistence.md) | **Drift (SQLite)** for persistence. | Offline-first relational storage on all five platforms with first-class migrations. Isar (stable release stale for 3 years), ObjectBox (weak fit for relational graph queries) and raw sqflite (no migration tooling) were rejected. Needs `build_runner` codegen. |
| [002](docs/decisions/ADR-002-single-shared-database.md) | **One shared database**, every campaign-scoped table carries a `campaignId`. | One file to back up, trivial cross-campaign search, normal foreign keys and cascades. Per-campaign export is a filter on `campaignId`. Cost: future sync must work at row level, and every new campaign table must remember `campaignId`. |
| [003](docs/decisions/ADR-003-polymorphic-entity-graph.md) | **Polymorphic `EntityLink`/`EntityTag`** instead of per-pair join tables. | Any entity can reference any other without a combinatorial explosion of tables; backbone for backlinks and Graph View. Cost: no database-level foreign key across types (integrity is enforced in repositories and tests); `entity_types.dart` is effectively append-only. |
| [004](docs/decisions/ADR-004-state-management-and-window.md) | **Riverpod, go_router, window_manager**; hand-rolled adaptive shell. | Compile-safe DI that fits Drift streams; first-party routing that fits persistent multi-section navigation; desktop window state and multi-monitor support. Bloc/GetX and `flutter_adaptive_scaffold` (discontinued) were rejected. Lesson: verify every dependency's maintenance status on pub.dev before adding it. |
| [005](docs/decisions/ADR-005-internationalization.md) | **Flutter `gen-l10n`** with ARB files (`app_en.arb` template, `app_it.arb`). | First-party, no extra dependency; adding a language is one ARB file. First launch gates on a language picker at the root widget (no wrong-language flash). Every user-facing string must go through `AppLocalizations`; layouts must tolerate longer translations. |
| [006](docs/decisions/ADR-006-bundling-daggerheart-srd.md) | **Bundle the SRD JSON dataset** as assets under `assets/srd/`, imported at first run. | The DPCGL explicitly permits reproducing SRD mechanics/stat blocks in third-party tools, with attribution and no "Daggerheart" in the app's title (hence "Embervault"). Adversaries/Environments get real tables (`source = builtin`/`homebrew`); everything else goes into one generic `SrdReferenceEntries` table. The importer is idempotent and never overwrites homebrew. Paid rulebooks, official art and third-party homebrew are never used. |
| [007](docs/decisions/ADR-007-sync-and-player-view-groundwork.md) | **Sync groundwork only**: a `SyncService` seam with a `LocalOnlySyncService`, plus a read-only Player View. | Honest status in Settings > Sync instead of a throwaway toy backend. Deliberately *not* done: no `updatedAt` columns on every table, no network sync, no separate OS window for the Player View. |
| [008](docs/decisions/ADR-008-i18n-adversaries-environments.md) | **Separate mechanics from localized text** for SRD data, Adversaries, Environments and homebrew. | Switching language must never touch a prepared or running encounter (HP, Stress, conditions, custom names survive). Deterministic canonical SRD IDs, an idempotent two-pass ETL import with versioning, garbage collection that protects saved encounters, bilingual search with English aliases, and campaign export format v2 that re-links built-in content by canonical ID. Implemented as schema v6 + v7. |
| [009](docs/decisions/ADR-009-design-system-and-appearance.md) | **One design system for both themes**: `AppPalette` theme extension plus spacing/radii/motion tokens; `AppearanceController` persists theme mode. | Light and dark share component specs; no network fonts (offline), no `flutter_animate`/`animations`/`fl_chart` until needed. Blur only on desktop-sized windows; reduced motion and transparency preferences are honored. |
| [010](docs/decisions/ADR-010-campaign-workspace.md) | **Additive campaign workspace** route with tabs and up to three resizable panes, saved per campaign. | Existing routes stay valid; each tab keeps its own navigator state. Folders are a local, per-device organization and do not alter exports. |
| [011](docs/decisions/ADR-011-world-knowledge-and-search.md) | **World metadata (schema v9) and derived FTS5 search** over campaign content and the SRD. | World entries join tags, links, graph and export (campaign format v3, older still readable). The FTS index is rebuildable, excluded from exports, and user text cannot inject FTS syntax. |

## Roadmap and known gaps

See [`ROADMAP.md`](ROADMAP.md). The original milestones (0–8) are complete,
but that does not mean the app is feature-complete. Known gaps:

- **Card images** (domain cards, subclasses, origins, communities,
  transformations) are not available yet; open questions are bundle vs.
  download and Darrington Press redistribution terms.
- **No cloud sync.** Only a `SyncService` seam exists; data never leaves the
  device. A real backend also needs `updatedAt` columns on most tables and a
  conflict-resolution design.
- **Player View** is read-only, shows characters only, and lives in the same
  window (no separate OS window, no networking).
- **No images/attachments**: `Campaigns.bannerImagePath` and
  `Characters.portraitPath` exist in the schema but no feature sets them, so
  campaign export bundles no attachments.
- **SRD coverage** reflects SRD 1.x; SRD 2.0 is not bundled.

## Supported platforms and downloads

Windows, macOS, Android, iOS as first-class targets. Linux is supported on a
best-effort basis, matching the current maturity of Flutter's Linux desktop
tooling.

Pre-built binaries for each platform are attached to
[GitHub Releases](../../releases).

## Documentation index

Every document is available in English and Italian.

| Document | English | Italiano |
| --- | --- | --- |
| Readme | [README.md](README.md) | [README.it.md](README.it.md) |
| Architecture | [ARCHITECTURE.md](ARCHITECTURE.md) | [ARCHITECTURE.it.md](ARCHITECTURE.it.md) |
| Roadmap | [ROADMAP.md](ROADMAP.md) | [ROADMAP.it.md](ROADMAP.it.md) |
| Redesign plan | [REDESIGN_MILESTONES.md](docs/REDESIGN_MILESTONES.md) | [REDESIGN_MILESTONES.it.md](docs/REDESIGN_MILESTONES.it.md) |
| Redesign validation | [REDESIGN_VALIDATION.md](docs/REDESIGN_VALIDATION.md) | [REDESIGN_VALIDATION.it.md](docs/REDESIGN_VALIDATION.it.md) |
| Encounter Board release plan | [ENCOUNTER_BOARD_RELEASE_PLAN.md](docs/ENCOUNTER_BOARD_RELEASE_PLAN.md) | [ENCOUNTER_BOARD_RELEASE_PLAN.it.md](docs/ENCOUNTER_BOARD_RELEASE_PLAN.it.md) |
| Changelog | [CHANGELOG.md](CHANGELOG.md) | [CHANGELOG.it.md](CHANGELOG.it.md) |
| Third-party notices | [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) | [THIRD_PARTY_NOTICES.it.md](THIRD_PARTY_NOTICES.it.md) |
| ADR-001 Persistence | [en](docs/decisions/ADR-001-persistence.md) | [it](docs/decisions/ADR-001-persistence.it.md) |
| ADR-002 Single shared database | [en](docs/decisions/ADR-002-single-shared-database.md) | [it](docs/decisions/ADR-002-single-shared-database.it.md) |
| ADR-003 Polymorphic entity graph | [en](docs/decisions/ADR-003-polymorphic-entity-graph.md) | [it](docs/decisions/ADR-003-polymorphic-entity-graph.it.md) |
| ADR-004 State management and window | [en](docs/decisions/ADR-004-state-management-and-window.md) | [it](docs/decisions/ADR-004-state-management-and-window.it.md) |
| ADR-005 Internationalization | [en](docs/decisions/ADR-005-internationalization.md) | [it](docs/decisions/ADR-005-internationalization.it.md) |
| ADR-006 Bundling the SRD | [en](docs/decisions/ADR-006-bundling-daggerheart-srd.md) | [it](docs/decisions/ADR-006-bundling-daggerheart-srd.it.md) |
| ADR-007 Sync and Player View | [en](docs/decisions/ADR-007-sync-and-player-view-groundwork.md) | [it](docs/decisions/ADR-007-sync-and-player-view-groundwork.it.md) |
| ADR-008 i18n of SRD data | [en](docs/decisions/ADR-008-i18n-adversaries-environments.md) | [it](docs/decisions/ADR-008-i18n-adversaries-environments.it.md) |
| ADR-009 Design system and appearance | [en](docs/decisions/ADR-009-design-system-and-appearance.md) | [it](docs/decisions/ADR-009-design-system-and-appearance.it.md) |
| ADR-010 Campaign workspace | [en](docs/decisions/ADR-010-campaign-workspace.md) | [it](docs/decisions/ADR-010-campaign-workspace.it.md) |
| ADR-011 World knowledge and search | [en](docs/decisions/ADR-011-world-knowledge-and-search.md) | [it](docs/decisions/ADR-011-world-knowledge-and-search.it.md) |
| ADR-012 Managed attachments | [en](docs/decisions/ADR-012-managed-attachments.md) | [it](docs/decisions/ADR-012-managed-attachments.it.md) |
| ADR-013 Maps with pins | [en](docs/decisions/ADR-013-maps-with-pins.md) | [it](docs/decisions/ADR-013-maps-with-pins.it.md) |
| ADR-014 Timeline and canvas | [en](docs/decisions/ADR-014-timeline-and-canvas.md) | [it](docs/decisions/ADR-014-timeline-and-canvas.it.md) |
| ADR-015 Revisions, trash, subpages | [en](docs/decisions/ADR-015-revisions-trash-subpages.md) | [it](docs/decisions/ADR-015-revisions-trash-subpages.it.md) |
| ADR-016 Publishing and GM-only | [en](docs/decisions/ADR-016-publishing-and-gm-only.md) | [it](docs/decisions/ADR-016-publishing-and-gm-only.it.md) |
| ADR-017 Optional tools and tour | [en](docs/decisions/ADR-017-optional-tools-and-onboarding.md) | [it](docs/decisions/ADR-017-optional-tools-and-onboarding.it.md) |

## License

Embervault's own source code is [MIT-licensed](LICENSE). The bundled
Daggerheart SRD content (DPCGL), the
Embervault name/logo, and third-party dependencies are covered separately —
see [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).
