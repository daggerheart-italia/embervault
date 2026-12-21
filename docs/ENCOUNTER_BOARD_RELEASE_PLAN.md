**English** | [Italiano](ENCOUNTER_BOARD_RELEASE_PLAN.it.md)

# Encounter Board — implementation and release plan

Date: 2026-12-15. Updated: 2026-12-16. Status: implementation complete and tested (analysis and 343 tests); performance measurements, packages and device checks pending, see the [validation record](REDESIGN_VALIDATION.md).
Code baseline reviewed: `75e8f74`, app 1.0.4+4, database schema v14, campaign backup format v8.
Target release set by the user: **1.0.5+5**. The baseline above is historical.
Phase 0 rules and deletion policy are recorded in [the verified rules contract](ENCOUNTER_BOARD_RULES.md)
and [ADR-018](decisions/ADR-018-encounter-board-and-battle-points.md).

## Primary goal

A GM can prepare and run a Daggerheart encounter entirely offline on a spacious,
responsive board: arrange readable adversary cards, track each instance's HP,
Stress and conditions, consult abilities, and resume the same encounter after
closing the app. A budget assistant helps compose the encounter and places the
chosen adversaries on the board without manual re-entry.

## Reference and evidence

Source: the supplied `Registrazione 2026-12-15 003315.mp4`, duration 4:16.73,
1918 × 1022, 30 fps. Analysis used 26 frames at ten-second intervals, with
full-resolution inspection at 00:10, 02:00, 03:10 and 04:10. Audio was not
transcribed. This establishes visible workflows, not the plugin's internal
architecture, persistence guarantees or measured performance.

| Video position | Observed | Proposed Embervault response |
|---|---|---|
| 00:10–02:10 | Battle Calculator: PC count, base/adjusted/spent/remaining points, modifiers, role costs, tier/source filters and selected adversaries | Explainable budget assistant with a persistent draft and locally available suggestions |
| 02:00–02:20 | “Insert encounter” creates a summary and adversary cards on the canvas | One atomic operation creates the encounter, its instances and an initial board layout |
| 02:20–03:10 | Stat blocks are moved, resized and viewed at different zoom levels | Readable live cards, free positioning, fit and automatic arrangement |
| 03:10–04:10 | HP/Stress controls and a minion card displaying several numbered members; several stat blocks arranged together | Independent instance state, optionally presented as a compact minion group |

The visible four-PC example has 14 base points; the interface shows role costs
and modifiers. These are comparison examples, **not an authoritative rules
specification**. Formula, modifier stacking and minion costs must be checked
against the chosen licensed rules edition before implementing the calculator.
Daggerforge/Obsidian is the demonstrated inspiration. Freshcutgrass expresses
the user's desired experience; its features were not independently inspected.
No reference code, proprietary datasets, video or extracted frames are to be
bundled with the product. Review images stay under ignored `build/`.

## Scope and user journey

The first complete release includes encounter-specific boards, live adversary
cards, compact minion groups, an environment reference, sticky notes, layout
tools, a budget assistant, recovery and backup round trips. It reuses existing
images, group frames, minimap, themes and workspace integration. Existing
encounter list/editor and campaign Story Canvas remain usable.

1. Open an existing encounter and choose **Board**, or create one through the
   budget assistant. Enter PC count explicitly; offer campaign characters as
   a starting suggestion, not an assumption that all characters are present.
2. Select tier, locally available sources, modifiers and adversaries. See why
   the budget changes; allow a deliberate over-budget encounter with a warning.
3. Confirm once. The app creates real encounter instances and arranges their
   cards; the summary remains available without covering the working area.
4. Pan, zoom, arrange, collapse or expand cards. Adjust HP/Stress, conditions
   and defeated state directly, without opening another editor.
5. Switch between board and current encounter view: both display the same
   state. Close/restart and recover cards, layout and encounter progress.

On phones, offer a readable roster plus a selected-card sheet and an optional
board view. Touch never requires hover. Tablet/desktop use the spatial board
with an inspector and collapsible library. Entering a board does not start,
complete or reset the encounter; the existing status action remains explicit.

## Existing foundations and actual gaps

| Foundation, verified in source | Reuse | Gap to implement |
|---|---|---|
| [Story Canvas](../lib/features/story_canvas/presentation/story_canvas_screen.dart), [ADR-014](decisions/ADR-014-timeline-and-canvas.md) | Pan/zoom, images, geometric groups, resize, fit, minimap, viewport culling, layout history | Encounter-specific boards and live stat blocks; current scene is bounded/growing, not proven unbounded in every direction |
| [Canvas repository](../lib/features/story_canvas/data/canvas_repository_drift.dart) | Persistent positions/sizes, atomic `moveMany` | Current scope/deduplication is by campaign; needs board identity and board-scoped uniqueness |
| [Encounter repository](../lib/features/encounters/domain/encounter_repository.dart), [adversary card](../lib/features/encounters/presentation/encounter_adversary_card.dart) | Instance IDs, HP/Stress, defeated state, abilities, duplication, ordering | Board renderer and complete read model; generic canvas cards currently show title/icon and navigate |
| [Entity tags](../lib/features/notes/presentation/entity_tags_editor.dart) | Conditions on `EntityTypes.encounterAdversary` | Compact, accessible presentation within a board card |
| [Workspace](../lib/features/workspace/presentation/workspace_controller.dart), [ADR-010](decisions/ADR-010-campaign-workspace.md) | Saved tabs and independent panes | New route in root router, pane router and saved-route allowlist |
| [Publishing boundary](decisions/ADR-016-publishing-and-gm-only.md), [portability](../lib/features/data_portability/data/campaign_portability_service.dart) | Filtered public snapshots; complete GM backups | Board-aware backup migration; boards remain private in this release |

There is no verified encounter-budget engine in the reviewed source. The
500-node culling test proves which widgets are built, not frame rate. R6 still
lacks recorded device smoothness/manual canvas verification; the strict R1
frame-time gap also remains open in the [validation record](REDESIGN_VALIDATION.md).

## Data and interaction decisions proposed for the release

- Add persistent board records owned by a campaign, with a nullable encounter
  reference: one main board per encounter and one default Story Canvas per
  campaign. Store nodes under `boardId`; preserve old node IDs, attachments,
  positions and entity references during backfill.
- Deduplicate entity placements by board and target identity. A combat card
  targets the **encounter-adversary instance ID**, never just the library
  template ID. Two copies of the same creature have independent state.
- Node layout stores geometry and display preferences, not another copy of
  current HP/Stress. All combat writes use encounter repositories. A richer
  joined read model may be needed for difficulty, thresholds, attacks and
  abilities; `EncounterAdversaryView` currently does not expose every field.
- Keep minion groups encounter-owned, with stable member instance IDs.
  Collapsing a group does not merge its members' HP or conditions. Changing PC
  count after creation does not silently add/remove members or reset them.
- Separate **remove from board**, **remove from encounter**, **duplicate
  adversary** and **duplicate encounter**. A hidden roster member remains
  reachable through “Unplaced adversaries”. Duplicating an instance keeps the
  current repository contract: a fresh instance at template maximum stats.
  A future whole-encounter clone must remap instance/group/node IDs explicitly.
- Layout undo covers move, resize, arrange and placement. Combat changes use
  explicit inverse domain actions; layout undo must never rewind damage,
  Fear, conditions or encounter status. Keep existing in-memory history limits
  visible; cross-session combat history is outside this release.
- Missing/deleted targets show a recoverable placeholder; archived templates
  already referenced by encounters remain resolvable. The current schema
  cascades template deletion to instances: guard that operation and decide in
  Phase 0 whether protected deletion or mechanical snapshots are required.
  This policy must be settled before the migration is finalized.
- Board arrows/annotations must not silently create campaign lore relations.
  Keep the existing geometric group behavior for ordinary frames; minion
  membership is explicit and independent of overlap.
- The budget stores rule-version identity, PC count, canonical role codes,
  quantities, modifiers and manual overrides with explanations. Localized
  role names cannot be calculation keys. Unknown homebrew roles require an
  explicit cost/mapping, never a silently assumed zero.

## Delivery phases

### Phase 0 — Confirm the reference, rules and data contract

**How this serves the primary goal:** it prevents a polished board from using
incorrect encounter costs or losing state when several identical enemies exist.

**Deliver:** keep the evidence table above; verify the rules edition, formula,
modifier stacking, role costs and minion group semantics against attributable
sources. Record examples for 1, 4 and 6 PCs, tier mismatches and manual costs.
Decide template-deletion/update behavior and the mechanical-snapshot policy.
Draft a bilingual ADR using the next free number, clearly marked proposed
until settled. Agree on the target Windows PC and physical mobile test device.

**Allowed existing APIs/patterns:**

| Existing source | Verified API or pattern |
|---|---|
| [EncounterRepository](../lib/features/encounters/domain/encounter_repository.dart) | `watchById(id)`, `watchAdversaries(encounterId, locale: ...)`, `addAdversary`, `duplicateAdversary`, `adjustStat(instanceId, stat, delta)`, `setDefeated`, `setEnvironment`, `setStatus` |
| [Encounter providers](../lib/features/encounters/data/encounter_providers.dart) | `encounterAdversariesProvider`; reuse the current live-card callbacks |
| [AdversaryRepository](../lib/features/adversaries/domain/adversary_repository.dart) | `watchLibraryForCampaign(campaignId, locale: ...)`, `watchById(id, locale: ...)`; `Adversary.sourceBook` and `isArchived` are available |
| [CanvasRepository](../lib/features/story_canvas/domain/canvas_repository.dart) | `addEntityNode`, `addStickyNode`, `addImageNode`, `addGroupNode`, `moveMany`, `updateSize`, `restore`, `removeNode`; currently campaign-scoped |
| [Canvas implementation](../lib/features/story_canvas/presentation/story_canvas_screen.dart) and [history](../lib/features/story_canvas/domain/canvas_history.dart) | `_endDrag`, `_endResize`, `CanvasHistory`: transient drag preview, then commit at gesture end |
| [WorkspaceController](../lib/features/workspace/presentation/workspace_controller.dart) | `open(location, label, beside: ...)` with existing pane history |

**Exit check:** source-backed rule examples and a field/ownership/deletion
contract exist in both languages. Outstanding rule questions block the budget
engine, not investigation of the board.
**Guard:** new board-scoped watch/create methods and a transactional encounter
composer are **proposed additions**, not APIs that already exist. Do not copy
video numbers into production or assume Obsidian/Flutter APIs from appearance.

### Phase 1 — Board persistence, migration and restoration

**How this serves the primary goal:** encounters get separate working areas
that survive restart without damaging existing campaign canvases.

**Deliver:** board model/repository, board-scoped nodes and uniqueness,
default-board backfill, persistent viewport with validated finite coordinates,
minion membership and budget-draft storage. Extend full campaign backup/import
and managed attachment references. Use the next available schema/export
versions; v14/v8 are the reviewed baseline, not numbers to overwrite.

**References:** [canvas tables](../lib/data/db/tables/canvas_nodes_table.dart),
[database migrations](../lib/data/db/app_database.dart), canvas repository and
[portability service](../lib/features/data_portability/data/campaign_portability_service.dart).
Retain campaign-scoped compatibility wrappers for the default Story Canvas.

**Verify:** migrate populated v14 fixtures; preserve node/attachment IDs and
active encounter stats; isolate two encounters with the same template; reopen
and restore viewport; import v8 files into a default board. Reject cross-campaign
references, invalid coordinates and broken minion membership atomically.
**Guard:** no global canvas deduplication for combat instances, destructive
table recreation without copying data, or combat state in layout JSON.

### Phase 2 — Run an encounter on the board

**How this serves the primary goal:** the GM can operate enemies directly from
their spatial arrangement, with the current encounter editor staying consistent.

**Deliver:** an additive encounter-board route, workspace integration and a
roster/placement drawer. Reuse adversary-card actions for HP/Stress, conditions,
defeated state, duplication and abilities. Add compact/expanded cards, explicit
minion-group presentation, an environment reference and sticky notes. Provide
fit, arrange, lock and recover-unplaced actions. Creation/duplication initializes
new instances; reopening or regenerating layout never resets existing ones.

**References:** encounter card/repository/providers above; [entity lookup](../lib/features/entity_links/data/entity_lookup_repository_drift.dart),
[route mapping](../lib/features/entity_links/presentation/entity_type_display.dart),
[root router](../lib/app/router/app_router.dart) and [pane router](../lib/features/workspace/presentation/workspace_pane.dart).
Add explicit instance lookup and focus behavior; generic lookup does not
currently resolve encounter instances.

**Verify:** damage enemy A, duplicate it as B, change B and return to A;
check both views and restart. Manipulate each minion independently. Remove a
placement without deleting its instance; explicitly remove an instance and
handle its stale placement. Open the board beside the editor without duplicate
combat state. Test archived/missing targets and language switching mid-encounter.
**Guard:** no direct Drift writes from widgets, library-template stat writes,
fixed D&D initiative model, or accidental drag when pressing a stat control.

### Phase 3 — Explainable budget assistant and encounter creation

**How this serves the primary goal:** composition and initial placement become
one guided operation rather than repeated manual entry.

**Deliver:** a pure, versioned calculation module using Phase 0's verified
rules. Show base, adjustments, spent and remaining points with a breakdown.
Offer tier/source/role filters over installed SRD and campaign homebrew,
quantities and minion groups, plus a saved draft. Missing supplemental books
must not appear as available content. Apply one transactional, retry-safe
composition operation to create encounter, instances, groups and board nodes.
Editing an active encounter is a separate, explicit action preserving damage.

**References:** adversary repository/model, encounter repository, and the
transaction patterns in [CanvasRepositoryDrift](../lib/features/story_canvas/data/canvas_repository_drift.dart).
The new composer must return the real instance IDs used by the board.

**Verify:** authoritative rule vectors, modifier removal, unknown roles,
empty selections, invalid PC counts, over-budget confirmation, insufficient
matching content, minion quantities, cancelled drafts and restart. Double-submit
or retry creates one encounter; an injected failure leaves no partial instances,
summary or placements. HP changes never recalculate or reset composition.
**Guard:** no AI balancing dependency, translated-string arithmetic, automatic
homebrew mutation, guessed licensing, or duplicate creation from rapid clicks.

### Phase 4 — Fluency, input and accessibility

**How this serves the primary goal:** the board remains readable and responsive
during play rather than inheriting the friction of an editor plugin.

**Deliver:** distinct handles for move/resize and card controls; intentional
wheel/trackpad/pinch behavior and scroll ownership inside expanded stat blocks.
Use the existing culling/minimap patterns and per-instance subscriptions; commit
layout at gesture end instead of writing every pointer event. Simplify cards
at distant zoom levels, keep selection visible and offer keyboard/menu placement
and arrangement alternatives. Support negative coordinates or documented
rebasing, huge pans, viewport recovery and a practical unbounded working area.
Keep text readable rather than shrinking interactive controls to unusable sizes.

**References:** Story Canvas gesture/transform implementation,
[theme/motion components](../lib/shared/widgets/design_system.dart),
[canvas R6 tests](../test/features/story_canvas/canvas_r6_test.dart).

**Verify:** light/dark, 200% text, reduced motion, keyboard, screen reader labels,
48 dp touch targets, mouse and trackpad. At 375 px width the roster/sheet remains
fully usable. Profile a desktop fixture with 100 live instances, 20 expanded
cards and 500 mixed nodes, and a physical mobile fixture with 20 instances and
5 expanded cards. During 30-second pan/zoom/drag runs on declared 60 Hz devices,
target p95 build and raster times separately ≤16.7 ms and p95 input-to-visible
feedback ≤100 ms; record p99, worst frames, memory and device/backend as well.
Changing one enemy must not rebuild every expanded stat block.
**Guard:** widget-test timing or culling counts do not prove frame rate. The
existing R1 gap is not waived: fix failing affected paths or keep the release
in beta until its declared performance gates pass.

### Phase 5 — Recovery, compatibility and release verification

**How this serves the primary goal:** a real campaign can rely on the board
through imports, interruptions and long sessions.

**Deliver:** integration coverage and an EN/IT validation record with actual
results, device specifications and unresolved defects. Test crash/restart,
transaction rollback, interrupted saves, corrupt layout recovery, missing
attachments and references, campaign/encounter deletion and repeated imports.
Include placement, groups, viewport, budget inputs/rule version and live
instance state in the new backup round trip. Maintain import support for the
currently supported legacy formats, including v8; never interpret an old import
as permission to reset an active encounter.

**References:** [encounter flow tests](../test/features/encounters/encounters_flow_test.dart),
[encounter repository tests](../test/features/encounters/encounter_repository_drift_test.dart),
[canvas R6 tests](../test/features/story_canvas/canvas_r6_test.dart),
[portability tests](../test/features/data_portability/campaign_portability_service_test.dart),
[publishing tests](../test/features/publishing/publishing_test.dart).

**Verify:** repeat the complete prepare → compose → arrange → run → restart →
export → import journey offline. Check zero changes to other encounters and
the library. Layout undo must leave current damage intact. Public wiki/Markdown
exports contain no private board data, labels or summaries; `.dhcampaign`
remains a complete GM backup. Run full tests, analysis, migration/schema checks
and builds for the platforms declared for this release.
**Guard:** no “verified” status from code inspection alone or from old R0–R9
test results. Keep artifact names, commands and measured outcomes in the record.

### Phase 6 — Beta, packaging and stable release

**How this serves the primary goal:** the feature reaches GMs as a recoverable,
tested workflow with clear limits.

**Deliver:** internal preview after Phase 2; complete Windows beta after
Phases 3–5; stable release only after feedback and performance gates pass.
Use a feature flag for staged exposure. Ship migration backups and a recovery
guide, EN/IT onboarding/help, README, ARCHITECTURE, CHANGELOG and updated
milestone/validation records. Confirm data/source attribution and licensing.
The user selected release 1.0.5+5. This plan does not reserve 2.0 or claim that
all earlier redesign work is accepted.

**References:** [release roadmap](../ROADMAP.md),
[third-party notices](../THIRD_PARTY_NOTICES.md),
[existing validation](REDESIGN_VALIDATION.md) and ADR-014/016.

**Verify:** install/upgrade a packaged build on a clean Windows profile;
exercise an existing campaign and a new one without network access. Run at
least two complete GM encounter sessions with duplication, minions, layout
changes and restart; resolve state-loss/incorrect-calculation defects before
stable. Verify physical mobile usability before advertising mobile support
for this feature; publish platform limits if only Windows has passed.
**Guard:** disabling the feature flag hides entry points; it does not reverse
schema migration. Downgrade requires the matching pre-upgrade backup and app,
not opening a newer database with an older binary. No automatic publication
or deployment is authorized by this planning document.

## Release checklist and boundaries

Stable requires all phases above, preserved existing data, coherent editor/board
state, source-verified budget results, backup round trips, observed performance
on declared hardware, successful packaging and aligned English/Italian docs.
Every unchecked criterion keeps the release in preview/beta. The new feature's
checks do not close unrelated open redesign milestones.

Deferred: tactical grid, token movement/range automation, fog of war, physics,
multiplayer/cloud, automated combat/dice rules, AI encounter generation,
Obsidian vault/plugin import and separate-window/player-facing board projection.
Player View in a separate OS window remains the existing R8 gap; it is not
demonstrated by this video and is not required for this local GM-board release.
Fear/countdown/character widgets can follow using existing repositories after
the adversary workflow is proven; they are not silently included in this MVP.

## Planning validation

The original planning task used visual evidence and source inspection. On
2026-12-16 the user authorized implementation and selected release 1.0.5+5.
Phase 0's authoritative rule verification and protected-deletion policy are
recorded in the linked rules contract and ADR-018. Feature tests, benchmarks
and packaging below remain **release requirements** until their actual results
are recorded; writing this plan does not prove that the feature has shipped.
