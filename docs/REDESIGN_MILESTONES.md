**English** | [Italiano](REDESIGN_MILESTONES.it.md)

# Embervault — Plan: new features and visual restyling

> Design document, with implementation tracking. **R0 implemented and verified;
> R1 implemented, strict 16 ms acceptance remains open; R2/R3 implemented
> and verified on Windows and logical phone layouts (2026-12-09).**
> Date: 2026-12-04. Sources explored read-only: vvd.world ("Camelot" demo editor),
> campaign-book.maxnegro.net (public view + GM area), the `daggerheart-italia/campaign-book` repo,
> and the visual references anime.js, Motion, Kokonut UI, Bklit UI.

---

## 1. Goal and scope

- **The Embervault base stays as it is**: Flutter, Riverpod, go_router, offline-first Drift/SQLite, SRD, sessions, encounters,
  graph, canvas, `.dhcampaign` export. No rewrite of the existing architecture or data model.
- **Only the vvd.world and campaign-book features that are missing today are added** (section 3), as additive extensions.
- **The visual design changes**, inspired by vvd.world, campaign-book, anime.js, Motion, Kokonut UI and Bklit UI
  (section 4), aiming for the same fluidity.
- **Two themes: light and dark**, user-selectable (System / Light / Dark). Today only `AppTheme.dark()` exists.
- The name is always **Embervault** (capital E) in user-visible text; the package identifier stays `embervault`
  (lowercase, required by Dart/Android/iOS).

Out of scope: cloud sync (ADR-007), backend, high-fidelity mockups, copying code or assets from the reference sites.

## 2. What was observed

### 2.1 vvd.world

Tabbed workspace with several resizable side-by-side panels (card, map, timeline, canvas); tree sidebar with search, type filters,
sorting, folders and multi-select; typed cards (Character, Location, Faction, Object, Lore, Event, Ecology) with properties, image and
titled blocks; `[[…]]` links with **hover preview** (thumbnail + title); map with colored, clustered pins; timeline with tracks,
pill-shaped events and "+N" clusters; infinite canvas; "Tools" page with toggleable modules; "New tab" launcher with search and recents;
publishable wiki with desktop/tablet/mobile preview; PWA, ambient radio, guided tour. Look: blurred image background, "glass" panels,
serif headings, line icons, high density.

### 2.2 campaign-book

Laravel/Blade/Alpine/Tailwind, dark "glass" theme, amber serif small-caps headings. Wiki with categories and counts, cards with "last edited"
and **subpages**; **revisions and trash**; accordion session notes with search and wikilinks; map with pins and a "Marked places" list;
**read-only share link**; **Markdown export**; GM/Player roles and invites.

### 2.3 Visual libraries (all web: used as inspiration, not as dependencies)

| Source | Ideas to take | Flutter equivalent |
|---|---|---|
| anime.js | timeline, stagger, SVG draw-on, scroll-linked | `flutter_animate`, `AnimationController`+`Interval`, `CustomPainter`+`PathMetric` |
| Motion | springs, layout animation, gestures, presence | `SpringSimulation`, `Hero`, `AnimatedSwitcher`/`AnimatedList`, `animations` package |
| Kokonut UI | command palette, dock, drawer, status island, card flip, spoiler/typing text, animated backgrounds | custom widgets; backgrounds via `CustomPainter`/`FragmentProgram` |
| Bklit UI | line/area/bar/heatmap, sparklines, tooltips, multi-tone palettes | `fl_chart` or `CustomPainter` |

Licenses must be verified before reusing any code (Bklit is MIT; for the others, confirm on the repositories).

## 3. Features to add (gap analysis)

Legend: **New** = absent · **Extended** = exists in basic form in Embervault.

| # | Feature | Source | Status in Embervault | Notes |
|---|---|---|---|---|
| F1 | Tabbed workspace + side-by-side panels | vvd | New | Current shell is single-page; add without removing existing routes |
| F2 | Tree sidebar with filters, folders, multi-select | vvd | New | Unifies access to notes, world, encounters, maps |
| F3 | "New tab" launcher with search and recents | vvd | Extended | Dashboard and command palette exist |
| F4 | Link preview (peek card) on hover/long-press | vvd | New | |
| F5 | Typed properties and titled blocks on world entries | vvd | Extended | NPCs/Places/Factions have basic CRUD; additive extension (migration) |
| F6 | Complete world: links, tags, graph, search, export | vvd/ROADMAP | Extended | Already a ROADMAP gap |
| F7 | Images and attachments (avatar, banner, gallery) | both | New | `bannerImagePath`/`portraitPath` already in schema, no UI |
| F8 | Maps with pins linked to cards | both | New | |
| F9 | Timeline | vvd | New | |
| F10 | Canvas parity (images, groups, minimap, undo/redo) | vvd | Extended | Story Canvas exists |
| F11 | Revisions and trash | campaign-book | New | |
| F12 | Subpages and breadcrumbs, categories with counts | campaign-book | New | |
| F13 | Markdown export and read-only HTML wiki | both | Extended | `.dhcampaign` export exists |
| F14 | Player View in a separate window, GM secrets excluded | vvd/campaign-book | Extended | ADR-007 groundwork |
| F15 | FTS5 global search including the SRD library | — | Extended | ROADMAP gap |
| F16 | Optional tools (relationship tree, radar, dictionary) | vvd | New | Optional |
| F17 | Ambient audio, guided onboarding tour | vvd | New | Optional |

Excluded as out of scope: online multi-user, invites, roles (require a backend).

## 4. Visual restyling and themes

### 4.1 Theme system (light + dark)
- `AppTheme.light()` next to `AppTheme.dark()` in `lib/core/theme`, both built from the **same design tokens** (semantic colors, radii,
  shadows, blur, spacing, typography): no hardcoded colors in screens.
- "Appearance" setting: **System / Light / Dark** in Settings, persisted; live switching with a cross-fade.
- Dark: blue-black with an amber/gold "ember" accent and translucent glass panels. Light: warm paper/parchment, same accent,
  light glass. AA contrast verified in both.
- Images, maps, charts and canvas readable in both themes (multi-tone series palette, light and dark variants).
- Opaque fallback instead of `BackdropFilter` on slow devices or with "reduce transparency".

### 4.2 Visual language
- Serif headings, dense sans UI, line icons, badges/chips, soft-bordered cards with light shadow, blurred campaign banner as background.
- New or reworked components: `GlassPanel`, buttons (hover/magnet), chips, search field, tabs, dock/drawer, toast/status island,
  illustrated empty states, loading skeletons.

### 4.3 Motion
- 150–300 ms durations, consistent curves, **springs** for drag/resize; shared transitions list → card; animated reordering;
  entrance stagger on cards; peek card with fade+scale; draw-on for paths.
- Honors `MediaQuery.disableAnimations`; animated backgrounds are optional and can be turned off.

## 5. Milestones

Each milestone must compile, pass `flutter analyze` and tests, and be verified on desktop + one mobile form factor
(rule from `ROADMAP.md`). Indicative sizes: S ≤3, M 4–8, L 9–15 person-days.

### R0 — Design system and light/dark themes (M)
Tokens, `AppTheme.light()`/`dark()`, Appearance setting with persistence, **Embervault** naming audit across strings/ARB/window/store,
base widget library, motion constants, internal component gallery. New dependencies evaluated (`flutter_animate`, `animations`, `fl_chart`).
**Acceptance:** every existing screen works in both themes with no hardcoded colors; AA contrast; theme switch instant and saved.

### R1 — Restyling of existing screens (L)
Apply the new visual language to campaigns, notes, session, encounters, SRD library, settings, graph and canvas; base transitions
and micro-interactions. No functional change.
**Acceptance:** no test regressions; no frame > 16 ms in main transitions (DevTools).

### R2 — Tabbed workspace and panels, sidebar, launcher (L)
F1, F2, F3. Persistent tabs, resizable side-by-side panels with per-campaign saved layout, tree sidebar, launcher with recents;
stack/bottom-sheet on mobile. Existing routes stay valid (deep links).
**Acceptance:** 3 side-by-side panels run smoothly; state restored on restart.

Implemented: independent tab histories, three resizable panes, compact active
pane, per-campaign saved layout, local folders, filters, multiple selection,
launcher and recent creation kinds. See [ADR-010](decisions/ADR-010-campaign-workspace.md).

### R3 — Peek cards, complete world, search (M)
F4, F5, F6, F15. Link previews, properties and blocks on world entries (additive migration), world integrated into links/tags/graph/
search/export, FTS5 with the SRD library.
**Acceptance:** no data loss in migration; search < 100 ms on 10k records.

Implemented: read-only mouse/touch previews, typed properties and sections,
schema v9 migration, world tags/links/graph/canvas lookup, campaign format v3,
FTS5 including SRD and translation deduplication. See
[ADR-011](decisions/ADR-011-world-knowledge-and-search.md) and the
[validation record](REDESIGN_VALIDATION.md).

### R4 — Images and attachments (M)
F7. Picker, managed copy into storage, thumbnails, cropping, banner background, export/import with attachments, orphan cleanup.
**Acceptance:** identical `.dhcampaign` round-trip, images included.
**Status (2026-12-11):** picker, crop, managed storage, schema v10, orphan sweep and export v4 implemented and tested; banner background implemented (card and detail, scrim 0.80 to 0.92 opacity checked for legibility on a worst-case image in light/dark at 360 and 900 px wide); crop dialog and v9 to v10 migration tested; the native file picker was not exercised and a run on a real phone is still open. See [ADR-012](decisions/ADR-012-managed-attachments.md).

### R5 — Maps with pins (L)
F8. Base image, pan/zoom, pins with icon/color/label, link to cards with peek card, clustering, places list, nested maps.
**Acceptance:** 200 pins at 60 fps.
**Status (2026-12-11):** implemented except nested maps, dragging pins and map backlinks: schema v11, painter-based pin layer with clustering, pin editor with card link and peek, export v5; tested (clustering cost for 200 pins, repository, round trip, migration, widget flow). The 60 fps figure was not measured on a device. See [ADR-013](decisions/ADR-013-maps-with-pins.md).

### R6 — Timeline and evolved Canvas (L)
F9, F10. Colored tracks, pill events, "+N" clusters, zoom/fit; canvas with images, groups, minimap, undo/redo.
**Acceptance:** canvas with 500 nodes stays smooth.
**Status (2026-12-11):** implemented: schema v12, viewport culling, groups, images, resize, minimap, fit, undo/redo, timeline with tracks, pills, "+N" clusters, zoom/fit, export v6; tested (history, layout cost for 5000 events, 500-node culling, migration, round trip, timeline widget). Smoothness was not measured on a device and the timeline/canvas were not exercised by hand. See [ADR-014](decisions/ADR-014-timeline-and-canvas.md).

### R7 — Revisions, trash, subpages (M)
F11, F12. History with diff and restore, soft-delete, hierarchy with breadcrumbs, per-category counts.
**Acceptance:** idempotent restore; migration tested.
**Status (2026-12-11):** implemented: schema v13, revisions with diff and restore, trash with 30-day purge, subpages with breadcrumbs, export v7; tested (folding window, 50-revision cap, idempotent restore, trash in lists and search, purge cascade, depth/cycle rules, migration, round trip, tampered import). Per-category counts exclude trashed items. Revisions cover notes and world entries only; the screens were not tried by hand. See [ADR-015](decisions/ADR-015-revisions-trash-subpages.md).

### R8 — Sharing and export (M)
F13, F14. Markdown export and read-only HTML wiki (hero, grid, filters, search), "GM only" flag, Player View in a separate OS window.
**Acceptance:** no "GM only" content in exports.
**Status (2026-12-12):** Markdown zip, read-only HTML wiki, GM-only flag, schema v14 and export v8 implemented; tests assert that GM-only and trashed content appears in no output file. Player View in a separate OS window not done. See [ADR-016](decisions/ADR-016-publishing-and-gm-only.md).

### R9 — Optional extras (M)
F16, F17. Tools page with toggleable modules, local ambient audio, onboarding tour, Bklit-style sparklines/heatmaps for HP/Stress/Fear.
**Status (2026-12-12):** toggleable modules, first-run tour and Fear sparkline implemented and tested; ambient audio, HP/Stress heatmaps and the optional relationship tree/radar/dictionary not done. See [ADR-017](decisions/ADR-017-optional-tools-and-onboarding.md).

### R10 — Quality and release (M)
Accessibility, golden tests in both themes, performance profiling on low-end mobile, README/ARCHITECTURE/CHANGELOG update (EN+IT),
new ADRs (panel workspace, theme system), version 2.0.
**Status (2026-12-12):** README, ARCHITECTURE and CHANGELOG (EN+IT) updated, ADR-009..017 written, release 1.0.3 cut instead of 2.0. Pixel-compared golden tests and low-end mobile profiling were not done (see ADR-017); accessibility was only covered by the existing tooltip/semantics conventions, not audited.

## 6. Order and dependencies

```
R0 ─► R1 ─► R2 ─► R3 ─► R4 ─► R5 ─► R6
                  │            └► R8
                  └► R7 ;  R2..R8 ─► R9 ─► R10
```
First useful release: **R0 + R1** (new look and two themes, no data risk), then R2 + R3.

## 7. Risks

| Topic | Risk / mitigation |
|---|---|
| Dual theme | Hardcoded colors scattered in code: audit in R0, "tokens only" lint/review rule. |
| Glass/blur performance | Costly on mobile: opaque fallback and low-end device testing. |
| Tiling on small screens | Below ~700 px fall back to a stack. |
| Drift migrations | Additive only, with migration tests; `.dhcampaign` format versioned. |
| Licenses | No copying of assets/code from the reference sites; verify library licenses. |
| Dependencies | Each package evaluated for maintenance and size. |
| Cloud sync | Out of scope; new data will carry `updatedAt` so it isn't precluded. |
