**English** | [Italiano](ADR-007-sync-and-player-view-groundwork.it.md)

# ADR-007: Sync architecture and Player View — groundwork only

## Status
Accepted

## Context
Milestone 8 in `ROADMAP.md` reads: "groundwork for a future cloud sync /
Player View (no cloud backend shipped here)." Everything before this
milestone assumes a single local SQLite database on one device (ADR-002);
nothing in the app talks to a network for campaign data, and that remains
true after this milestone too.

"Groundwork" needs a concrete, bounded meaning rather than turning into an
open-ended architecture exercise. This ADR defines what actually shipped and
what's deliberately deferred.

## Decision
1. **A `SyncService` seam** (`features/sync/domain/sync_service.dart`):
   `watchStatus()` (a `SyncStatus` stream: `localOnly | connected | syncing |
   error`) and `connect()`. The only implementation is
   `LocalOnlySyncService`, which always reports `localOnly` and makes
   `connect()` throw `UnsupportedError` — there is no backend to connect to.
   Settings > Sync surfaces this status with an explanation, so "is my data
   going anywhere?" has an honest answer in the UI instead of being
   unanswerable. Every feature already works fully offline regardless of
   this seam; nothing depends on `SyncStatus` for correctness today.
2. **A read-only Player View** (`features/player_view`): a real, working
   screen — not a stub — listing a campaign's characters with HP/Stress/
   Armor/Hope, no edit controls, no GM-only fields (no notes). Reached from
   a campaign's "Player View" entry. This is useful *today*, with zero
   networking: a GM puts it on a second monitor or shares that window.
   It's also the natural shape a networked Player View would eventually
   reuse — same read-only projection, just fed from a synced replica instead
   of the local database directly.
3. **Deliberately not done**, and why:
   - **No new `updatedAt` columns.** A real last-write-wins sync needs
     every campaign-scoped table to carry consistent modification
     timestamps, and several tables don't yet (`Adversaries`,
     `Environments`, `Tags`, `EntityTags`, `EntityLinks` has `createdAt`
     only, `CanvasNodes`, `EncounterAdversaries`, `Countdowns`,
     `Sessions`). Retrofitting ~8 tables and every repository's update path
     for a backend that doesn't exist yet was judged not worth doing
     speculatively — add the column to a table when the sync work that
     actually needs it lands, migration-by-migration, not all at once now.
   - **No actual network sync.** No backend, no auth, no conflict
     resolution, no `connect()` implementation. Building a toy backend
     just to have "something" would be worse than an honest seam + a
     `LocalOnlySyncService` stub — it would need to be thrown away anyway
     once a real backend/protocol is chosen.
   - **Player View is same-window, not a separate OS window.** Real
     multi-window support needs a dedicated package (e.g.
     `desktop_multi_window`) with its own IPC/state-sharing concerns. Adding
     that dependency for one screen, this late, was judged higher risk than
     value; a GM can move/resize the existing window today, which covers
     the "second screen" use case without it.

## Consequences
- Adding a real sync backend later touches: `SyncService` (new
  implementation, e.g. backed by a websocket/HTTP client), the missing
  `updatedAt` columns (added per-table, each its own migration, as that
  table's data starts needing to sync), and a conflict-resolution layer
  that doesn't exist in any form yet. None of that is designed here beyond
  "last-write-wins via timestamps is the assumed default" — a real design
  should revisit that assumption against whatever backend gets chosen.
- Player View's read-only character list only reads
  `charactersForCampaignProvider` — if it needs more (NPCs, a shared map,
  session notes) later, that's additive, not a rewrite.
- `SyncStatus.connected`/`.syncing`/`.error` are unreachable today (no
  implementation ever produces them) — they exist so `SyncStatus` doesn't
  need a breaking shape change once a real backend lands.
