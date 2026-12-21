**English** | [Italiano](CHANGELOG.it.md)

# Changelog

## 1.0.5 — Encounter Board

- Encounter Board: a board per encounter with live adversary cards (HP and
  Stress, duplication), independent minion tracking and an encounter builder.
- Battle Points assistant based on the SRD (rules verified against SRD 1.0
  page 72 and SRD 2.0 pages 93–94).
- Boards are part of backups (backup format v9, database schema v15); older
  backups import into the default board. Boards stay private and are excluded
  from public exports.
- Story Canvas: zoomed out, cards, sticky notes and groups switch to a lighter
  view, and the zoom level is no longer misread below 100%.

## 1.0.4 — redesign R0–R10

- New design system with light and dark themes (system/light/dark setting,
  reduced transparency option) and refreshed motion.
- Campaign workspace: three resizable panes with independent tab histories, a
  tree sidebar, a launcher with recent items and read-only previews; on mobile
  it becomes a stack. Existing routes and deep links still work.
- Typed properties and sections for NPCs, places and factions, wikilinks and
  relations, and a redesigned full-text search (SQLite FTS5).
- Managed image attachments with cropping; campaign banner, portraits.
- Maps with pins, clustering and card links; timeline with tracks and events;
  Story Canvas with groups, images, minimap and undo/redo.
- Note history with diff and restore, 30-day trash, subpages with breadcrumbs.
- Markdown and read-only HTML wiki export with a "GM only" flag; optional
  dashboard tools, Fear trend, first-run tour.
- Schema v14; campaign format v8 (older files still import). iOS added to the
  release workflow as an unsigned .ipa.
- Not included: Player View in a separate OS window, ambient audio, nested maps.

## Unreleased — redesign R2/R3

- Per-campaign workspace with persistent tabs, up to three resizable panes,
  folders, sidebar filtering/multiple selection and a searchable creation launcher.
- Read-only hover/long-press previews and individual world/character/library routes.
- Typed world properties and Markdown sections, integrated tags, relations,
  wikilinks, graph/canvas lookup and campaign export.
- Additive schema v9; campaign format v3 with backward-compatible import.
- Trigger-maintained FTS5 search across campaign content and the SRD, with
  translation deduplication. No new runtime dependencies.

## Unreleased — redesign R0/R1

- Shared light parchment and dark ink themes, serif headings, semantic color
  tokens, unified controls, cards, search and empty/loading states.
- Saved System/Light/Dark appearance choice, reduced transparency, component
  gallery and reduced-motion-aware transitions.
- Refreshed navigation and existing campaign, notes, session, encounter, SRD,
  settings, graph and canvas views; adaptive campaign dashboard.
- Graph edges repaint when switching themes; the initial graph is framed in
  the viewport, and canvas edges follow in-progress drags.
- Consistent Embervault display naming across desktop/mobile runners.
- No schema or campaign export format changes; no new runtime dependencies.

## 1.0.2

- NPCs, Places and Factions per campaign (schema v8).
- Encounters show every ability of adversaries and environment.
- Italian "Ascendenze" renamed "Origini".
- Fix: deleting a backup threw a `setState()` async error.
- CI actions moved to Node 24-ready versions (checkout/upload-artifact v5,
  setup-java v5); all dependencies upgraded.

## 1.0.1

- Italian localization merged (l10n-experiments), SRD data fixes.
- Rebrand to `com.daggerheartitalia.it.embervault`, platform-aware shortcuts,
  refreshed theme.

## Milestone 0 — Foundation

- Flutter project scaffolded for Windows/macOS/Linux/Android/iOS.
- Feature-first architecture (`lib/app`, `lib/core`, `lib/shared`,
  `lib/data`, `lib/features`), documented in `ARCHITECTURE.md`.
- Dark, sober fantasy theme (`core/theme`).
- Drift database with `Campaigns`, `Sessions`, `Notes`, `Tags`,
  `EntityTags`, `EntityLinks` tables and their first migration.
- Riverpod for state/DI; go_router with a `StatefulShellRoute` shell.
- `AppLogger` (no `print()` calls in the codebase).
- `window_manager` integration: fullscreen/maximize/windowed, size presets,
  bounds persistence across launches, wired into Settings > Window and the
  F11 hotkey.
- Responsive `AdaptiveShell` (desktop rail / tablet collapsed rail / phone
  bottom nav) driven by centralized breakpoints.
- Unit tests for the database schema/migration and a smoke widget test.

## Milestone 1 — Campaigns

- Campaigns feature with a `domain`/`data`/`presentation` split: a
  persistence-independent `Campaign` domain entity (see ADR-001), a
  `CampaignRepository` interface, and a Drift-backed implementation.
- Campaign dashboard (`CampaignsListScreen`): card grid with name,
  description, real session count, last-updated date; create/edit via a
  dialog form; delete with a confirmation dialog.
- Campaign detail screen (`/campaigns/:id`) with an Overview section;
  opening it sets the campaign as active.
- `ActiveCampaignController` (first `@riverpod`-codegen notifier in the
  codebase) persists which campaign was last opened — this is "campaign
  switching" for this milestone; later milestones (Session Mode, etc.) will
  read it to know which campaign they're operating on.
- Repository tests (create/update/delete/session-count aggregation) and an
  end-to-end widget test covering create → edit → delete.

## Milestone 2 — Notes

- Notes feature (`domain`/`data`/`presentation`) scoped per campaign:
  create/edit/delete, pin, favorite, autosave (600ms debounce).
- `[[Wikilink]]` support: parsing (`domain/wikilink.dart`), autocomplete
  while typing an open `[[`, click-to-navigate in Preview mode (creating the
  target note on the fly if it doesn't exist yet, Obsidian-style), and
  automatic backlink sync on every save.
- Generic `EntityLinkRepository` and `TagRepository` (`features/entity_links`,
  `features/tags`) built against the existing polymorphic schema (ADR-003) —
  reusable as-is once NPCs/Locations/etc. exist, no schema change needed.
- Lightweight custom preview renderer (headings, bullets, checkboxes,
  bold/italic, tappable wikilinks) — not a full Markdown renderer by design,
  see ARCHITECTURE.md.
- Search across note title/content (SQL `LIKE`, not FTS5 — see
  ARCHITECTURE.md for when that trade-off would need revisiting).
- Backlinks section ("Linked from") on the note editor.
- Repository tests for Notes/EntityLinks/Tags, a wikilink-parsing unit test
  suite, and an end-to-end widget test covering create → link → follow link
  → backlink → tag → search.

## Internationalization

- Full i18n via Flutter's built-in `gen-l10n` (ADR-005): English (default)
  and Italian, every user-facing string across Campaigns/Notes/Settings
  moved to `AppLocalizations`.
- First-launch language picker (`LanguagePickerScreen`), gated at the root
  of `EmbervaultApp` — shown once, before any UI, when no language has been
  chosen yet.
- `LocaleController` persists the choice and lets Settings > Language change
  it at any time; `Intl.defaultLocale` stays in sync so date formatting
  follows the chosen language too.
- Fixed a real layout bug this surfaced: a fixed-width `Row` in Settings
  overflowed once the Italian string was longer than the English one —
  switched to `Wrap`.
- Tests: a dedicated first-launch + Settings-switch flow test, plus fixture
  updates so existing tests default to English instead of hitting the
  picker.

## Milestone 3 — GM Session

- Schema v1 → v2 migration (first real one): `campaigns.fear`,
  `sessions.scratchpad_content`, and new `Characters`, `Countdowns`,
  `FearHistory` tables. Verified with a hand-built v1 database rather than
  just testing `onCreate`.
- **Fear tracker**: campaign-wide (persists across sessions, not
  per-session), +1/-1/reset, with a `FearHistory` audit trail. No hardcoded
  rules-specific cap — clamped at a generous, rules-agnostic `0..999`.
- **Characters**: roster CRUD (name/class/level/HP/Stress/Armor max, Hope)
  plus live HP/Stress/Armor/Hope tracking in Session Mode — every stat is
  one tap away from a change. Conditions reuse the generic tag system
  (`EntityTagsEditor`) instead of a bespoke conditions model.
- **Countdowns**: numeric/segmented (a `timer` type is reserved in the
  schema but not yet exposed in the UI — see ARCHITECTURE.md), +1/-1/
  reset/complete/pin.
- **Session Mode** (`/campaigns/:id/session`): Fear tracker, character
  trackers, countdowns, and an autosaved scratchpad all in one screen. "End
  session" offers to save the scratchpad as a permanent note (Session N
  recap) or discard it — no AI involved, per the brief.
- Campaign overview gained "Session" (start/resume) and "Characters" entry
  cards.
- Two real bugs this surfaced: (1) using a reactive Drift stream's `.first`
  for what should've been a one-shot check starved itself when another
  widget already held a live subscription to the identical query — fixed by
  using a plain one-shot `getSingleOrNull()` instead; (2) another
  translated-string overflow, this time in the countdown dialog's type
  dropdown — switched a two-column `Row` to a stacked `Column`.
- Repository tests for Characters/Sessions/Countdowns/Fear, the v1→v2
  migration test, and an end-to-end widget test covering the full session
  loop (start → adjust Fear/HP → add countdown → end → save recap note).

## Milestone 4 (part 1) — SRD Library

- Bundled the Daggerheart System Reference Document under the
  Darrington Press Community Gaming License — see ADR-006 for the legal
  basis and the required in-app attribution (Library > About).
- Schema v2 → v3: first-class `Adversaries`/`Environments` tables
  (global builtin + per-campaign homebrew), plus a generic
  `SrdReferenceEntries` table covering classes, subclasses, domains,
  ancestries, communities, abilities, weapons, armor, items, consumables,
  transformations and motherboard augments.
- `SrdImportService`: idempotent, version-gated seeding from bundled
  assets on first launch; never overwrites homebrew.
- New **Library** section (top-level nav): one flat, scrollable tab bar —
  Adversaries, Environments, every SRD reference category (Classes,
  Subclasses, Domains, Ancestries, Communities, Abilities, Weapons, Armor,
  Items, Consumables, Transformations, Motherboard Augments), then About —
  rather than nesting a category picker inside a single "Reference" tab.
- Homebrew Adversaries/Environments scoped to the active campaign,
  shown alongside the global SRD library in the same list.
- UI polish pass after first review: fixed `ExpansionTile`'s default
  center-alignment (stat blocks were rendering centered instead of like a
  real stat block), replaced the category `ChoiceChip` row with a uniform
  `TabBar` (no more checkmark making the selected chip look different),
  and translated the generic reference field labels ("Description",
  "Domain 1", "Clothes", etc.) so they follow the app's language instead
  of always showing English chrome around already-translated content.
- Two more real bugs found and fixed: (1) running the full SRD import
  (~thousands of sequential queries) inside a `testWidgets` body hung
  indefinitely (confirmed via near-zero CPU time) — widget tests now seed
  a couple of representative entries directly instead, with the full
  import path covered by a plain `test()` in `srd_import_service_test.dart`;
  (2) after flattening the category picker into ~15 top-level tabs,
  `TabBarView`'s default eager building meant ~14 tabs each opened their
  own live Drift query simultaneously on first frame — a test that ran in
  ~1s took over 10 minutes. Fixed with a small lazy-tab wrapper that only
  builds a tab's content once it's actually selected.
- Repository tests for Adversaries/Environments/SrdReference, an importer
  test against the real bundled assets, and an end-to-end Library widget
  test.

## Milestone 4 (part 2) — Encounter Builder, Active Encounter dashboard

- Schema v3 → v4: `Encounters` table (name, description, tier, environment,
  objectives, notes, rewards, status: prepared/active/completed) and
  `EncounterAdversaries` (one row per adversary instance in an encounter —
  custom name, current HP/Stress, defeated flag, sort order — since an
  encounter can hold several independently-damaged copies of the same
  adversary template).
- New **Encounters** entry on the campaign detail screen, listing an
  encounter's status and dropping straight into its editor on creation —
  no intermediate naming dialog.
- `EncounterEditorScreen` combines prep and live play in one screen: prep
  fields autosave (600ms debounce, same pattern as Notes), an environment
  picker (single-select, with a "Clear selection" action), an adversary
  picker (stays open to add several in one pass), and one status button
  that walks prepared → active → completed → reopened.
- Per-adversary live tracking: HP/Stress steppers (clamped to the
  template's max), a "Duplicate" action that numbers clones ("Raider #2")
  and resets their stats rather than copying damage, a "Defeated" toggle,
  and conditions via the same generic tag system used for Character
  conditions.
- Repository tests (9, covering status transitions, stat clamping,
  duplicate numbering/reset, environment set/clear, cascade delete), a
  migration test extended through v4, and an end-to-end widget test for
  the full flow (create encounter → add adversary → damage → duplicate →
  mark defeated → pick environment → status walk → delete).
- Settings > Data > "Refresh SRD content": lets you re-import the bundled
  SRD files on demand (e.g. after editing a translation JSON) instead of
  waiting for an app update — `forceReimport` re-reads regardless of the
  stored import version, still never touching homebrew.

## Milestone 5 — Productivity

- **Command palette + global search** (Ctrl+K / Cmd+K, or the search icon
  on Campaigns/Library/Settings): one screen, same as VS Code's palette —
  empty shows global commands (go to Library/Settings, toggle fullscreen),
  typing searches Campaigns/Notes/Characters/Encounters across every
  campaign and jumps straight to the match. The Library isn't indexed a
  second time here since it already has its own per-tab search.
- **Customizable shortcuts** (Settings > Shortcuts): rebind the command
  palette and fullscreen-toggle hotkeys, with conflict detection and a
  reset-to-default action, persisted independently of the app update
  cycle.
- **Drag & drop**: reorder adversaries within an Active Encounter to track
  turn/initiative order.
- **Context menus** (right-click / long-press) on Campaigns, Notes,
  Characters, Encounters and homebrew Adversaries/Environments — a second,
  faster path to actions that already existed as explicit buttons. Notes
  gained pin/favorite/delete without opening the note as a side effect.
- New tests: shortcut encode/decode + conflict detection, global search
  across entity types, encounter adversary reordering, and an end-to-end
  command palette widget test — 114 tests passing overall.

## Milestone 6 — Knowledge system

- Schema v4 → v5: `CanvasNodes` table for the Story Canvas.
- **Generalized backlinks/links**: `EntityLinkRepository` grew outgoing-link,
  campaign-wide, add/remove queries alongside the existing backlinks query.
  `replaceLinksFrom` is now scoped by `relationLabel` so auto-derived
  `[[wikilinks]]` (Notes) and manually-added links can coexist without one
  wiping the other on resync.
- New generic `EntityLinksSection` ("Links to" + "Linked from", with a
  "Link to..." picker) wired into Notes (replacing the old Notes-only
  backlinks widget) and Encounters.
- **Graph View** (global + local): a hand-rolled force-directed layout for
  the whole campaign's knowledge graph, and a radial layout centered on one
  entity for its direct connections — no third-party graph package, see
  ARCHITECTURE.md. Reached from a campaign's "Knowledge Graph" entry or an
  entity's "View in graph" action.
- **Story Canvas**: a freeform, pannable/zoomable corkboard for arranging
  entities and freeform sticky notes; connections between two placed
  entities are drawn from the same `EntityLinks` graph Graph View uses.
- `GlobalSearchRepository.search` gained an optional `campaignId` scope and
  Adversary/Environment coverage, reused by both the new "Link to..."/"Add
  to canvas" picker and (unchanged) the command palette.
- New tests: entity-link repository extensions (outgoing/all-for-campaign/
  add/remove/relationLabel-scoped replace), pure graph-data and layout
  functions, the canvas repository, and an end-to-end flow linking an
  Encounter to a Note and following that connection through the backlinks
  panel, Graph View and the Story Canvas.

## Milestone 7 — Data portability

- **Campaign export/import**: export any campaign to a `.dhcampaign` file
  (a zip containing every row that belongs to it) and import it on another
  install — reachable from a campaign card's "Export campaign..." action
  and the Campaigns screen's "Import campaign..." button. References to
  *builtin* SRD Adversaries/Environments are re-resolved by name against
  the destination install rather than copied by id, since builtin ids
  aren't stable across installs (see ARCHITECTURE.md).
- **Automatic local backups**: a full snapshot of the database file, at
  most once per day on launch, keeping the 10 most recent — Settings >
  Backups lists them with "Back up now"/"Restore"/delete. Restoring stages
  the chosen backup and requires an app restart, to avoid swapping the
  live database file out from under an open connection.
- New tests: campaign export/import (including the builtin-reference
  re-resolution and the "already imported" guard), and the backup service
  (backup/list/prune/restore).

## Milestone 8 — Sync architecture (groundwork)

- **`SyncService`** seam with one implementation, `LocalOnlySyncService`
  (always reports "local only"; `connect()` throws — there's no backend to
  connect to). Settings > Sync surfaces the status with an explanation, so
  the app is honest about not syncing anywhere rather than silent about it.
- **Player View**: a real, read-only screen listing a campaign's characters
  (HP/Stress/Armor/Hope, no edit controls, no GM-only fields) — usable
  today on a second monitor with zero networking, and the shape a future
  networked Player View would reuse. See ADR-007 for what's deliberately
  deferred (real sync, per-table `updatedAt` columns, a separate OS window)
  and why.
- App icon: replaced the default Flutter icon everywhere (Windows/macOS/
  Android/iOS) with the Embervault emblem, and added it to the first-launch
  language picker screen.
