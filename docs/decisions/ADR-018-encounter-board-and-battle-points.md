**English** | [Italiano](ADR-018-encounter-board-and-battle-points.it.md)

# ADR-018: Encounter boards and Battle Points

Status: accepted design, implementation in progress. Date: 2026-12-16.
Target release: 1.0.5. Sources: [release plan](../ENCOUNTER_BOARD_RELEASE_PLAN.md)
and [verified rules contract](../ENCOUNTER_BOARD_RULES.md).

## Board ownership and identities

Add campaign-owned board records with an optional encounter reference: one
default Story Canvas per campaign and one main board per encounter. Each canvas
node belongs to a board. Migrate existing nodes to their campaign's default
board without changing node IDs, attachment ownership, positions or targets.
Keep campaign-scoped compatibility methods for the default Story Canvas.

Entity placement uniqueness is `(boardId, entityType, entityId)`. A live combat
card targets the encounter-adversary instance ID. Template IDs are library
references, not runtime identity. Minion groups have explicit stable membership;
overlapping geometric frames do not change combat membership.

## Runtime state and deletion policy

Encounter repositories remain the only combat write path. Node data stores
layout/display preferences, not HP/Stress copies. Existing `currentHp` means
remaining HP and `currentStress` means marked Stress; a duplicated instance
starts at template maximum HP with zero marked Stress. Reopening, arranging,
budget calculation and layout undo must preserve combat state.

Protect deletion of any adversary template referenced by encounter instances.
The repository rejects the operation with a distinguishable state error;
presentation explains that references must be removed first. Keep archived
templates resolvable. This prevents the existing foreign-key cascade from
silently deleting participants through the library UI. Deleting an encounter
still removes its owned board and membership data; removing a placement does
not remove an encounter instance.

Do not add a mechanical-snapshot schema in this release. Template edits keep
their existing live read-model semantics: referenced difficulty, maxima,
attacks and abilities can reflect template changes, but current HP/Stress,
conditions and defeated state are not reset. Show this limitation where
editing an in-use template is offered. A future frozen-mechanics mode needs a
separate migration and localization contract.

## Budget and creation

Use the versioned profile `daggerheart-srd-battle-points-v1`, supported by SRD
1.0 page 72 and cross-checked against SRD 2.0 pages 93–94. Formula, role costs,
automatic composition adjustments, once-only modifiers, conservative partial
minion groups and required vectors are specified in the rules contract.
Store PC count, encounter tier, canonical roles/quantities, rule profile,
GM choices and explicit cost overrides in a persistent draft.

The composer creates encounter, instances, explicit minion groups and initial
placements in one retry-safe transaction returning the real instance IDs.
Cancellation/failure leaves no partial encounter. Existing active encounters
are edited explicitly and never regenerated from a draft. The damage-budget
option records intent without silently rewriting damage text or templates.

## Layout, backup and publication

Layout history remains separate from combat operations. Persistence commits
geometry at gesture end; viewport recovery validates finite coordinates.
Use additive routes in both root and pane routers plus saved-route validation.
The next schema/export versions include boards, membership, geometry, viewport
and draft/rule identity. Import existing supported formats into default boards
and preserve their instance state and attachment references.

Boards are private GM data for this release. Full `.dhcampaign` backups include
them; filtered wiki/Markdown publishing does not. No separate OS Player View,
remote synchronization, automated initiative or automated combat is implied.
Release status depends on new migration, domain, UI and performance evidence;
accepting this design does not mark the feature implemented or verified.
