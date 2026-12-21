**English** | [Italiano](ARCHITECTURE.it.md)

# Architecture

Embervault is a Flutter app for Windows/macOS/Linux/Android/iOS. This document
describes the shape of the codebase; see `docs/decisions/` for the reasoning
behind individual choices and `ROADMAP.md` for what ships when.

## Workspace and knowledge

The additive campaign workspace gives each visited tab an independent navigator
and preserves editors offstage. Device-local settings persist layout and folders
per campaign; small windows retain one active pane. See [ADR-010](docs/decisions/ADR-010-campaign-workspace.md).

Schema v9 adds typed properties and sections to world entries. SQLite triggers
maintain a rebuildable FTS5 index across campaign content and the SRD. Campaign
format v3 exports world metadata, excluding the derived search index. Live entity
lookups supply links, graph/canvas labels and read-only previews. See
[ADR-011](docs/decisions/ADR-011-world-knowledge-and-search.md).

## Layers

```
Presentation (Flutter widgets, per feature)
        |
Application/Domain (entities, repository interfaces, use cases)
        |
Data (repository implementations, Drift DAOs, file storage)
        |
Infrastructure (window_manager, path_provider, logging)
```

The UI never talks to Drift directly. A `ConsumerWidget` reads a Riverpod
provider; the provider (a `Notifier`/`AsyncNotifier` for anything with
behavior, a plain `Provider` for simple DI) calls a repository; the
repository is the only thing that imports `data/db`.

## Appearance and presentation

The light parchment and dark ink themes share `AppPalette` semantic colors,
spacing/radius tokens and finite motion in `core/theme`. `AppearanceController`
stores mode and transparency preferences in the existing settings store.
`shared/widgets/design_system.dart` supplies bounded workspaces, cards, glass
panels, search, empty/loading states and canvas backgrounds. Only spatial views
opt out of the maximum reading width. Blur is limited to desktop glass panels;
mobile, high contrast and reduced motion use opaque surfaces. See
[ADR-009](docs/decisions/ADR-009-design-system-and-appearance.md).

Visual regression coverage visits the existing routes at 375 and 1280 logical
pixels in both modes. `EMBERVAULT_SCREENSHOTS=1 flutter test` saves review images
under `build/redesign` (PowerShell: set the environment variable separately).
`flutter run --profile -d windows -t tool/redesign_profile.dart` exercises warm
route transitions using an isolated in-memory workspace and saves engine frame
timings in `build/redesign/profile-desktop.json`. Add
`--dart-define=COMPACT_PREVIEW=true` for a phone-sized desktop window. This does
not replace profiling on a physical mobile GPU.

## Storage model

A single SQLite database (via Drift) backs the whole app — not one file per
campaign. Every table that belongs to a campaign carries a `campaignId`
column. See ADR-002 for why, and for the mitigation that keeps a later
per-campaign split possible.

Attachments (images, portraits, maps) are stored as files under the app's
support directory and referenced by path from the DB; they are not stored as
BLOBs.

## Provider conventions

- Hand-written `Provider`/`StateProvider` for simple, family-free
  dependencies: the database, the logger, the settings store, the window
  manager. No codegen needed, no benefit from it.
- `@riverpod` (`riverpod_generator`) for feature notifiers with real
  behavior — introduced starting with the Campaigns feature (Milestone 1).

Don't retrofit the simple DI providers to codegen just for consistency; the
split is intentional.

## Internationalization

`AppLocalizations` (generated from `lib/l10n/app_*.arb` via `flutter
gen-l10n`, see ADR-005) is the only source of user-facing strings —
`presentation/` widgets must not hardcode `Text('...')`. To add a string:
add the key to `lib/l10n/app_en.arb` (with placeholders/plurals as ICU
`{count, plural, ...}` syntax if needed), add the same key to every other
`app_*.arb`, then run `flutter gen-l10n` (or `flutter pub get`, which runs it
automatically). To add a language: add one `app_<code>.arb` file and a
native-name entry in `nativeLanguageNames`
(`features/settings/presentation/locale_controller.dart`) — nothing else
changes.

`LocaleController` (`features/settings/presentation/locale_controller.dart`)
holds the chosen `Locale` (`null` until the user has picked one).
`EmbervaultApp` renders `LanguagePickerScreen` instead of the router while
it's `null` — first launch only, gated at the root rather than routed to.
Settings > Language calls the same controller afterwards.

## Navigation

`go_router` with a single `StatefulShellRoute.indexedStack` at the top level,
so branch state (scroll position, form state) survives switching sections.
The shell itself is `AdaptiveShell` (`lib/shared/widgets/adaptive_shell.dart`),
which renders one of three layouts based on `Breakpoints.formFactorOf`:

- **desktop** (>=1024px): extended `NavigationRail` + workspace
- **tablet** (600-1024px): icon-only `NavigationRail` + workspace
- **phone** (<600px): `NavigationBar` at the bottom + full-screen workspace

Adding a new top-level section means adding a `StatefulShellBranch` and an
`AdaptiveDestination`; the shell itself doesn't change.

## Folder structure

```
lib/
  app/                # MaterialApp.router, router config
  core/                # theme, logging, window management, constants, storage
  shared/              # cross-feature widgets, hotkeys
  data/db/             # Drift database, tables, migrations
  features/
    campaigns/
      data/            # repository impl, DAOs (added when the feature needs them)
      domain/          # entities, repository interfaces
      presentation/    # screens, widgets
    settings/
    ...
```

A feature only gets the sub-folders it actually needs — a placeholder screen
doesn't need a `domain/` folder.

## The polymorphic entity graph

`EntityLink` (source_type, source_id, target_type, target_id) is how NPCs,
locations, factions, notes, sessions, encounters, etc. reference each other,
and is the basis for backlinks and the future Graph View. `EntityTag` follows
the same shape for tagging. The type strings are frozen in
`core/constants/entity_types.dart` (see ADR-003) — never hand-write them
inline.

## Cross-cutting features: EntityLink and Tags

`features/entity_links` and `features/tags` hold generic repositories
(`EntityLinkRepository`, `TagRepository`) that operate on `(entityType,
entityId)` pairs rather than on a specific feature's tables. Notes is the
first consumer, but nothing here is Notes-specific — NPCs, Locations,
Encounters etc. will call the exact same repositories once they exist,
without any schema or repository change. Don't duplicate this logic inside
a new feature; import these instead.

## Notes: search and rendering trade-offs

- **Note-list search** retains SQL `LIKE` over title/content in
  `NoteRepositoryDrift.watchSearch`. Global search uses the separate FTS5 index
  introduced in R3, including world entries and the SRD library.
- **Preview rendering** (`features/notes/presentation/note_preview.dart`)
  is a small hand-rolled line-by-line renderer (headings, bullets,
  checkboxes, bold/italic, tappable `[[wikilinks]]`), not a full Markdown
  engine. This was a deliberate scope call: the brief's Notes milestone is
  about fast capture and linking, not rich WYSIWYG rendering. If richer
  Markdown support becomes a real ask, swap this renderer without touching
  the editor, autosave, wikilink-sync or tag/backlink logic around it.

## GM Session: Fear, Characters, Countdowns

- **Fear** lives on `Campaigns.fear` (campaign-wide, persists across
  sessions — Daggerheart's Fear is a GM resource, not a per-session one),
  with a `FearHistory` audit trail. No rules-specific cap is hardcoded;
  `CampaignRepository.adjustFear` clamps to a generous `0..999` purely to
  keep the UI sane, not to encode any official rule.
- **Character conditions** reuse the generic tag system
  (`EntityTagsEditor` against `EntityTypes.character`) rather than a
  bespoke conditions model — same reasoning as the EntityLink/Tags
  cross-cutting note above.
- **Countdowns** schema includes a `timer` `CountdownType` for a future
  real-time countdown, but the creation UI only offers `numeric`/
  `segmented` today — a real wall-clock timer needs app-lifecycle-aware
  ticking that wasn't worth the risk for this milestone. Adding it later
  only touches the countdown feature, not the schema.
- **One-shot query vs. reactive stream**: `SessionRepository.start` checks
  for an existing active session with a plain `getSingleOrNull()`, not
  `watchActiveForCampaign(...).first`. The latter looked equivalent but
  isn't: when a widget already holds a live `ref.watch` subscription to the
  identical query, taking `.first` on a second instance of that same
  reactive query starved it of a value in practice. Rule of thumb: use a
  one-shot query for a single point-in-time check; reserve `.watch()` for
  values a widget needs to stay subscribed to.

## Library: bundled SRD content

See ADR-006 for the legal basis (Darrington Press Community Gaming
License). Architecturally:

- `Adversaries` and `Environments` are first-class tables (`campaignId`
  nullable: `null` = global library, set = campaign homebrew) because they
  carry live runtime state once Encounters exist. Everything else bundled
  (classes, subclasses, domains, ancestries, communities, abilities,
  weapons, armor, items, consumables, transformations, motherboard
  augments) lives in one generic `SrdReferenceEntries` table
  (`category`/`locale`/`name`/`dataJson`) rendered through
  `SrdReferenceDetail`'s generic key/value view — nothing programmatic
  reads those fields individually today, so a bespoke table per category
  would be structure without a consumer.
- `SrdImportService` seeds both from `assets/srd/*.json` on first launch
  (tracked via a `srd.importedVersion` setting, so it never re-runs
  needlessly, and re-running never duplicates rows or touches homebrew —
  builtin writes are upserts keyed by name, and reference rows whose entry
  was renamed or removed from the bundled JSON are deleted after each
  category is written). Settings > Data >
  "Refresh SRD content" calls `forceReimport`, which re-reads the bundled
  files regardless of the stored version — for picking up an edited
  translation file without waiting for a version bump. `main.dart` and the
  Settings button both build the service via the same
  `srdImportServiceProvider` (`features/srd_import/srd_import_providers.dart`).
- **Builtin adversaries/environments use deterministic canonical ids**
  (`srd:adversary:<slug>` / `srd:environment:<slug>`, ADR-008 §2), so an
  encounter can reference an SRD adversary across installs without a
  per-install id lookup. Homebrew rows keep a random UUID.
- **Garbage collection runs inside the import transaction** (ADR-008 §4).
  After writing the dataset, `SrdImportService` reconciles builtin rows that
  are no longer in the bundled JSON at three levels: a slug listed in the
  alias map (`slugAliases`, empty by default and injectable for tests) has
  every reference migrated to the new id then hard-deleted; an unreferenced
  orphan is hard-deleted; a still-referenced orphan is **soft-retired** —
  flagged `is_archived` (schema v7) so it disappears from the library but
  survives for saved encounters. Rows back in the dataset are un-retired.
  Library/picker/global-search queries filter `is_archived = 0`;
  `watchById` stays unfiltered so existing encounters still resolve a
  retired adversary. The separate Settings "SRD cleanup" action
  (`findLegacyDuplicates`/`reconcileLegacyDuplicates`) is what migrates and
  removes the legacy random-UUID duplicates left by the pre-ADR-008 importer.
  No "Legacy" badge is rendered yet — the row simply keeps working and stays
  out of the library.
- **Test gotcha, again**: a widget test that taps the "Refresh SRD content"
  button and tries to wait out the *real* import (thousands of sequential
  queries) via `pumpAndSettle`/timed `pump()`/`runAsync` never reliably
  observed completion — the button also shows an indeterminate
  `CircularProgressIndicator` while running, which alone makes
  `pumpAndSettle` unusable (it never stops scheduling frames). The test
  overrides `srdImportServiceProvider` with a subclass whose
  `forceReimport` is a no-op instead, verifying only that the button calls
  it and reacts to the result. Import *correctness* stays covered by the
  plain (non-widget) tests in `srd_import_service_test.dart`.
- The Library screen (top-level nav, not scoped to a specific campaign
  route) merges global entries with whichever campaign is currently
  active (`activeCampaignControllerProvider`). With no active campaign yet,
  it passes `''` as the campaign id — safe, because no real campaign has an
  empty id, so the homebrew half of the query simply matches nothing and
  only global entries show.
- **One flat, scrollable tab bar** — Adversaries, Environments, every SRD
  reference category, About — not a "Reference" tab that nests its own
  category picker. A GM reaching for "Weapons" or "Domains" shouldn't go
  through a sub-menu first.
- **Tab bodies build lazily** (`_LazyTab` in `library_screen.dart`).
  `TabBarView` normally builds every child upfront; with ~15 tabs each
  opening its own live Drift query, that meant ~14 reactive queries all
  spinning up simultaneously on first frame — a widget test that ran in
  ~1s before this screen existed took **over 10 minutes** after (confirmed,
  not estimated). `_LazyTab` only builds a tab's content the first time
  it's selected, then keeps it alive (via `AutomaticKeepAliveClientMixin`)
  so switching back doesn't lose scroll/search state. Rule of thumb: never
  let a `TabBarView`/`PageView` eagerly build many siblings that each open
  their own Drift stream — lazy-build if the tab count is more than a
  handful.
- **Test gotcha**: running `SrdImportService.importAll()` (thousands of
  sequential one-shot queries) inside a `testWidgets` body — especially
  before the first `pumpWidget` — hung indefinitely in practice (confirmed
  via near-zero CPU time on the stuck process, not just slow). Widget tests
  that need library data seed a couple of representative entries directly
  through the repositories instead; the full import path is covered by a
  plain (non-widget) `test()` in `srd_import_service_test.dart`, where it
  runs in about a second.

## Encounters: builder and Active Encounter dashboard

- Two tables: `Encounters` (prep fields — name, description, tier,
  environment, objectives, notes, rewards, status) and
  `EncounterAdversaries` (one row per adversary *instance* in an encounter:
  which template, an optional custom name for numbered duplicates,
  current HP/Stress, defeated flag, sort order). The instance table exists
  because an encounter can hold several copies of the same adversary
  template, each independently damaged — that can't be represented by a
  foreign key alone.
- `EncounterAdversaryView` (domain layer) is a read-only join of an
  `EncounterAdversaries` row with its `Adversaries` template, computed in
  `EncounterRepositoryDrift.watchAdversaries` via an `innerJoin` — the
  presentation layer never needs to know the split exists.
- `duplicateAdversary` numbers clones off the existing count for that
  template ("Raider", "Raider #2", ...) and resets HP/Stress to the
  template's max — a clone starts fresh, it doesn't inherit the source's
  damage.
- Conditions on a live adversary instance reuse the generic tag system
  (`EntityTagsEditor` against `EntityTypes.encounterAdversary`), the same
  pattern as Character conditions — see the cross-cutting EntityLink/Tags
  note above. `encounterAdversary` is a distinct entity type from
  `adversary` (the template) precisely because conditions tag the live
  instance, not the template it was copied from.
- `setEnvironment` is a separate repository method from `update`, taking a
  nullable id, because `update`'s optional parameters can't distinguish
  "leave unchanged" from "clear the field" — the environment picker's
  "Clear selection" action needs the latter.
- The encounter editor (`EncounterEditorScreen`) combines prep fields and
  live adversary tracking in one screen rather than splitting "builder" and
  "dashboard" into separate routes — a GM moving from prep to running the
  fight shouldn't have to navigate anywhere, just tap "Start".
- **Test gotcha**: a widget test asserting on the encounter name via
  `find.widgetWithText(TextField, 'New encounter')` failed with "found 2
  widgets" — both candidates reported the identical `TextEditingController`
  and `State` instance, so this looks like a `pinned: true` `SliverAppBar`
  quirk rather than a real duplicate field. Fixed by giving the title field
  a `Key` (`encounterNameField`) and reading its controller text directly
  instead of matching by text content — a general rule for any field living
  inside a pinned `SliverAppBar` title.

## Productivity: command palette, global search, shortcuts, drag & drop, context menus

- **Command palette and global search are the same screen**
  (`shared/command_palette/command_palette.dart`, opened via
  `showCommandPalette`), following VS Code's pattern rather than building
  two separate UIs for what's fundamentally one "find and go" action: an
  empty query shows a short list of global commands (navigate to
  Library/Settings, toggle fullscreen), typing searches instead.
- **Global search is scoped to Campaigns/Notes/Characters/Encounters only**
  (`features/global_search`) — the entities a GM actually jumps to
  mid-session. It deliberately does not also search the Library
  (Adversaries/Environments/SRD reference), which already has its own
  per-tab search; indexing it a second time here wasn't worth the added
  scope. `GlobalSearchRepositoryDrift` runs one `LIKE` query per entity
  type and joins in the owning campaign's name for the subtitle, so a
  match from a campaign the GM isn't currently in still reads clearly.
- **Hotkey customization is deliberately limited to context-free actions**
  (`AppShortcutId.commandPalette`, `.toggleFullscreen`) — a shortcut like
  "new note" would need to know which campaign/screen is active, which
  the global `Shortcuts`/`Actions` wrapper in `AppShortcuts` has no way to
  express yet. Bindings are resolved by `ShortcutSettingsController`
  (default, unless overridden in `LocalSettingsStore` under
  `shortcuts.v1`) and edited from Settings > Shortcuts.
  - **Gotcha**: `SingleActivator` does not override `==`/`hashCode` (only
    `KeySet` does, in the Flutter SDK source) — two structurally identical
    activators built separately (e.g. one decoded from settings, one just
    captured from the rebind dialog) are never `==`. Conflict detection
    and tests both need `shortcut_codec.dart`'s `activatorsMatch` helper
    instead of the built-in operator. A test written against `==` directly
    can still pass by accident because Dart canonicalizes identical
    `const` expressions to the same instance — write the test with a
    freshly-constructed (non-const, non-reused) activator to actually
    exercise structural comparison.
  - Showing a dialog (the palette) from a global keyboard action needs a
    `BuildContext` that's a *descendant* of the router's `Navigator` —
    `AppShortcuts`'s own `context` isn't one, since `MaterialApp.router`'s
    `builder` wraps it *around* the router. `core/navigation/root_navigator_key.dart`
    exists solely to give that action a valid context via
    `rootNavigatorKey.currentContext`.
- **Drag & drop** is scoped to reordering adversaries within an Active
  Encounter (turn/initiative order) — the one list in the app where
  manual ordering is actually meaningful gameplay state, not just
  cosmetic. `EncounterRepository.reorderAdversaries` rewrites `sortOrder`
  for the given id order in one batch write. The list uses
  `ReorderableListView` (not `ReorderableListView.builder`) with
  `shrinkWrap: true` and `NeverScrollableScrollPhysics`, embedded as one
  item inside the editor's own `CustomScrollView` — a fixed, non-scrolling
  reorderable section inside a longer scrollable page. Uses the newer
  `onReorderItem` callback (not the deprecated `onReorder`): unlike
  `onReorder`, it already adjusts `newIndex` for the removed item at
  `oldIndex`, so no manual off-by-one correction is needed.
- **Context menus** (`shared/widgets/context_menu_region.dart`) wrap
  existing list items (Campaigns, Notes, Characters, Encounters, homebrew
  Adversaries/Environments) with a right-click (desktop) and long-press
  (touch) menu. Deliberately a thin wrapper around `showMenu` exposing
  actions that *already* exist as explicit buttons elsewhere — it's a
  faster second path to the same behavior, not new business logic. For
  Notes specifically, this is the first place pin/favorite/delete are
  reachable without opening the note.
  - **Test gotcha**: adding a section to a screen's `ListView` can push
    later content past the sliver list's lazy-build range at the test
    viewport size — `ensureVisible` cannot scroll to an element that
    hasn't been built yet, and fails with "Bad state: No element" (not a
    timeout). Use `WidgetController.scrollUntilVisible` instead, which
    scrolls incrementally and re-checks after each step.

## Knowledge system: backlinks, Graph View, Story Canvas

- **`EntityLinkRepository` grew from "backlinks + full replace" to a full
  small API** (`watchOutgoingLinks`, `watchAllForCampaign`, `addLink`,
  `removeLink`) rather than a parallel repository — see "Cross-cutting
  features" above; Graph View and the Story Canvas both need the whole
  campaign's link graph, not just one entity's backlinks.
- **`replaceLinksFrom` is scoped by `relationLabel`.** Wikilinks
  (`[[Title]]`, Notes only) are auto-derived and re-synced wholesale on
  every save via `replaceLinksFrom(..., relationLabel: 'wikilink')`;
  manually-added links (the "Link to..." picker, `relationLabel:
  'manual'`) are a separate label and are never touched by that resync.
  Without this split, adding a manual link to a Note and then editing its
  body would silently delete the manual link on the next autosave.
- **Generic backlinks/links UI** (`EntityLinksSection`,
  `features/entity_links/presentation`) shows both directions — "Links to"
  (outgoing, with add/remove) and "Linked from" (backlinks, read-only) —
  for any `(entityType, entityId)` pair. Wired into Notes (replacing the
  old Notes-only backlinks widget) and Encounters. **Deliberately not**
  wired into Characters (dialog-only editor, no persistent screen to host
  it) or Adversaries/Environments library cards (would add an "Add link"
  affordance to potentially hundreds of read-only SRD entries) — Graph
  View still shows connections to/from those entities regardless, since it
  reads the same `EntityLinks` table.
- **`EntityLookupRepositoryDrift`** (data layer) is the one place that
  knows how to resolve any `(entityType, entityId)` to a display name —
  one direct one-shot query per type, switched on the type string. Exists
  so the backlinks list / Graph View / Story Canvas don't each need to
  import every feature's own repository just to render a label. Types with
  no table yet (`npc`, `location`, `faction`, `session`, `countdown`,
  `encounterAdversary`) resolve to `null` and simply can't be looked up —
  nothing links to them today.
- **`GlobalSearchRepository.search` grew an optional `campaignId`
  parameter** and now also covers Adversaries/Environments — but *only*
  when `campaignId` is given. The command palette's cross-campaign search
  (`campaignId: null`) still deliberately skips the Library (it has its
  own search); the campaign-scoped "Link to..." / "Add to canvas" picker
  needs the Library, since linking a note to "the Frost Wolf stat block"
  is a real use case. One method, two call sites, no duplicated query
  logic.
- **No graph-visualization package was added.** `graphview`/similar exist
  on pub.dev, but the layouts needed here are simple enough (~150 lines
  total) that hand-rolling avoided taking on an unfamiliar dependency for
  a young project: `graph_layout.dart` has a textbook
  Fruchterman-Reingold-style force-directed layout (global Graph View,
  deterministic per-seed) and a plain radial layout (local Graph View —
  the focus entity fixed at the center, neighbors evenly spaced on a
  circle; no simulation needed since there's always a natural center).
  `GraphCanvas` (`InteractiveViewer` + `CustomPaint` for edges + positioned
  node chips) is the shared rendering both modes use.
- **Graph View only shows entities that have at least one link.** An
  unconnected entity doesn't appear — that's what each feature's own list
  screen is for. Global mode force-lays-out the whole campaign; local mode
  (reached via `EntityLinksSection`'s "View in graph" button, which passes
  `focusType`/`focusId` as router query params) shows one entity + its
  direct neighbors radially, with a "Show full graph" action to switch to
  global. There's no "tap a neighbor to re-center locally" — a deliberate
  v1 scope cut; tapping a node always navigates to that entity's own
  screen.
- **Story Canvas persists positions, not a parallel connection model.**
  `CanvasNodes` (schema v5) stores `campaignId`, optional
  `entityType`/`entityId` (null for a freeform sticky note, using
  `stickyText` instead — note the column isn't named `text`, which
  collides with Drift's own `text()` column-builder method and broke
  `drift_dev`'s analyzer with an opaque cast error), and `x`/`y`. Edges
  between two entity-backed canvas nodes are drawn by cross-referencing
  `EntityLinks` at render time — the canvas is a manually-arranged view of
  the *same* graph Graph View shows, not a separate one. Dragging a node
  updates a local `Map<String, Offset>` override during the gesture and
  only writes to the database on `onPanEnd`, so a drag doesn't hammer
  SQLite once per frame.
- **The entity picker dialog is shared, not duplicated.**
  `showEntityPickerDialog` (search box + debounce + results list) takes an
  `onSelected(WidgetRef, SearchResult)` callback; `showEntityLinkPickerDialog`
  and the Story Canvas's "Add entity" action are both thin wrappers around
  it with a different callback, rather than two near-identical dialogs.

## Redesign features (R4-R9)

- **Attachments** (ADR-012): one managed image per owner/role, files under the app support directory; campaign banner, portraits, map and canvas images.
- **Maps, timeline, canvas** (ADR-013/014): painter-based layers with grid clustering and view culling; positions normalized or in canvas units.
- **Trash, revisions, subpages** (ADR-015): soft delete via `deletedAt`, excluded by every list, FTS trigger and lookup; history in `revisions`.
- **Publishing** (ADR-016): one filtered snapshot (no trash, no GM-only) feeds both the Markdown and HTML outputs.
- **Optional tools** (ADR-017): disabled-module list in the local settings file; routes and data are unaffected.

## Data portability: campaign export/import, backups

- **`CampaignPortabilityService`** exports one campaign's rows (every
  table, filtered by `campaignId`) into a `.dhcampaign` file — a zip with
  one `data.json`, produced with `package:archive`. Import inserts every
  table in FK dependency order (parents before children — e.g. Notes
  before Sessions, since `Sessions.recapNoteId` references Notes) inside a
  single transaction.
- **Row ids are preserved verbatim, not remapped, on import.** Remapping
  every foreign key across a dozen tables was weighed against the actual
  risk: two independent installs generating the same UUID by accident is
  practically impossible, so the only realistic collision is re-importing
  the exact same export twice — which `CampaignAlreadyExistsException`
  catches directly (existing campaign id found → refuse) instead of
  needing a whole remapping pass to guard against it.
- **Builtin references are re-resolved by name, not copied by id.** An
  Encounter's `environmentId` and an `EncounterAdversary`'s `adversaryId`
  can point at a *builtin* (SRD) row. Since ADR-008 those rows use
  deterministic canonical ids (`srd:adversary:...`) that are the same on
  every install, but exports still carry an extra plaintext name field
  (`builtinEnvironmentName`/`builtinAdversaryName`) and import re-resolves
  against *this* install's SRD data — this keeps v1 exports (random-UUID
  builtins) importable onto canonical installs. When several rows share a
  name (a legacy UUID duplicate plus the canonical row before cleanup), the
  resolver prefers the canonical `srd:...` id rather than throwing on the
  ambiguous match. If the named builtin no longer exists on the
  destination (SRD renamed, or simply not imported there), the reference
  clears to `null` (Encounter) or the row is skipped entirely
  (EncounterAdversary) rather than left dangling. The exported file is
  versioned via `manifest.formatVersion` (currently 2); older files are
  accepted and newer ones rejected with `UnsupportedCampaignFormatException`.
- **Attachments aren't bundled.** `Campaigns.bannerImagePath` and
  `Characters.portraitPath` exist in the schema but nothing sets them yet
  (no image-picker feature has shipped) — there's currently nothing to
  bundle. Revisit when that feature exists.
- **Whole-database file backups are a separate, simpler mechanism**
  (`BackupService`) from campaign export/import — a raw copy of the
  `embervault.sqlite` file can't get a schema or a foreign key wrong the
  way a hand-written logical export could. A `PRAGMA wal_checkpoint(FULL)`
  runs first so the copy is a complete snapshot, not missing frames still
  sitting in the WAL file. Automatic, at most once per day, on launch;
  keeps the 10 most recent.
- **Backups include the managed images.** Images are files outside the
  database (`attachments/` in the application support directory), so the
  `.sqlite` copy alone would leave maps and pictures dangling. Image files
  are immutable per id (replacing an image creates a new id), so all backups
  share one mirror, `backups/attachments/`, where each file is copied once.
  Every backup writes `embervault-<timestamp>.attachments.txt`, the list of
  files it needs. Restore copies those files back into the live directory
  (before staging the database; a file missing from the mirror is skipped,
  not fatal); pruning deletes mirror files no remaining manifest lists.
  Backups made before this have no manifest and restore the database only.
- **Restoring a backup requires a restart — it's staged, not live.**
  Swapping the database file out from under an open Drift connection risks
  corruption or a stale file handle, especially on Windows (this codebase
  has hit real Windows SQLite file-locking issues before, in test
  tooling). `stageRestore` copies the chosen backup to
  `pending_restore.sqlite`; `applyPendingRestoreIfAny` (called in `main()`
  *before* the database is ever opened) swaps it in and clears any stale
  `-wal`/`-shm` files from the previous session.
- **`BackupService`'s directory resolution is injectable**
  (`documentsDirectory` and `attachmentsDirectory` constructor params,
  defaulting to `path_provider`'s `getApplicationDocumentsDirectory` and
  `defaultAttachmentsDirectory()`) purely for testability — see the widget-test gotcha below.
- **Widget-test gotcha**: any widget test that renders the Settings screen
  now needs `backupServiceProvider` overridden with a fake (see
  `test/test_utils/fake_backup_service.dart`). `BackupsSettingsCard` calls
  `listBackups()` — real `dart:io` file operations — as soon as it's
  built, and those don't reliably resolve inside `testWidgets`'s fake-async
  zone (confirmed: `pumpAndSettle` timed out with a `LinearProgressIndicator`
  stuck forever, even though the exact same real file operations complete
  instantly in a plain, non-widget `test()`). This is the same class of
  issue as the pre-existing "don't run a real SRD import inside
  `testWidgets`" gotcha in the Library section above — real, slow-to-settle
  async work belongs behind a fake in widget tests, `tester.runAsync()`
  isn't a reliable enough escape hatch, and this reinforces that as a
  general rule rather than a one-off.

## Sync architecture and Player View (groundwork only)

See ADR-007 for the full reasoning — summary: `SyncService` is a seam with
one implementation (`LocalOnlySyncService`, always reports `localOnly`,
`connect()` throws), surfaced in Settings > Sync so "is my data going
anywhere?" has an honest answer. Player View
(`features/player_view/presentation/player_view_screen.dart`) is a real,
working read-only character roster (no edit controls, no GM-only fields)
useful today on a second monitor — deliberately a same-window route, not a
separate OS window (no multi-window package added). No new `updatedAt`
columns were added speculatively; that's deferred to whichever future
milestone actually builds real sync, table by table, as needed.

## Encounter Board and Battle Points

Details: [ADR-018](docs/decisions/ADR-018-encounter-board-and-battle-points.md),
[rules contract](docs/ENCOUNTER_BOARD_RULES.md),
[release plan](docs/ENCOUNTER_BOARD_RELEASE_PLAN.md).

- Canvas nodes belong to a board (`story:<campaignId>` default Story Canvas,
  `encounter:<encounterId>` per encounter); placement is unique per
  `(boardId, entityType, entityId)`. Coordinates and sizes are validated as
  finite and bounded before they reach the database.
- A live card targets the encounter-adversary *instance* ID. Nodes store only
  layout/display preferences; HP, Stress, conditions and defeated state stay
  in the encounter repositories, the only combat write path.
- `EncounterBoardService` opens/creates boards, places unplaced instances and
  duplicates-and-places; `EncounterComposerService` creates encounter,
  instances, minion groups and placements in one retry-safe transaction.
- `battle_points.dart` is a pure, versioned module
  (`daggerheart-srd-battle-points-v1`) keyed on canonical role codes, never on
  translated names.
- Deleting an adversary template still referenced by encounter instances is
  rejected (`AdversaryInUseException`); archived templates remain resolvable.
- Schema v15 and backup format v9: boards, drafts and placements round-trip;
  older formats (including v8) import into the default board. Boards are
  private and excluded from public publishing/export.

## Database migrations

Schema changes bump `AppDatabase.schemaVersion` and add a branch to
`onUpgrade` (see `app_database.dart`) — never edit a migration that has
already shipped. 

Starting with schema v6 (ADR-008), official Drift schema snapshots are
exported to `drift_schemas/drift_schema_v<version>.json` via:
```bash
dart run drift_dev schema dump lib/data/db/app_database.dart drift_schemas/drift_schema_v<version>.json
```
Testing migrations combines two complementary approaches:
- **Data preservation tests** (`test/data/db/app_database_migration_test.dart`):
  hand-build legacy database states with raw SQL (`sqlite3` package) and
  verify that user data (campaigns, sessions, notes, character stats, and
  translations) is preserved and correctly transformed without loss.
- **Structural DDL verification**: uses `drift_dev`'s schema export tooling
  under `drift_schemas/` as formal checkpoints to ensure that migrated
  databases and freshly created databases produce identical schemas for future
  version upgrades (v6 -> v7+).

Schema v7 (ADR-008 §4) adds `adversaries.is_archived` and
`environments.is_archived` (boolean, default 0) for soft-retired builtin
rows. The migration branch is guarded with `if (from >= 3)` so a
v1 database — where the `adversaries`/`environments` tables are created
fresh with the column already present — doesn't try to add it twice; the
v1 -> current data-preservation test covers exactly that path.

## What Milestone 0 deliberately does not include

Campaign/NPC/Note CRUD, the command palette, hotkey customization, drag &
drop, Canvas and Graph View are out of scope here — they land in later
milestones per `ROADMAP.md`. Milestone 0 only proves the foundation compiles,
analyzes clean, tests pass, and the app boots into a responsive shell with a
working window manager on desktop.
