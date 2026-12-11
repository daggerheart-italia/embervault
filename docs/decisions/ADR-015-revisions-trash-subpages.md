**English** | [Italiano](ADR-015-revisions-trash-subpages.it.md)

# ADR-015: Revisions, trash and subpages

Status: accepted. Date: 2026-12-11. Scope: redesign R7.

Schema v13. Covers notes and world entries only (the entities with free text).

**Revisions.** `revisions` holds earlier titles and texts with a polymorphic
owner (`ownerType`, `ownerId`) and no foreign key, like ADR-003. Edits within 5
minutes of the newest revision are folded into it, so a writing session yields
one revision per window instead of one per autosave; identical content is never
recorded twice; at most 50 per entity are kept. The first edit of an entity also
stores the text it had before, so the original is recoverable. The history screen
shows a line diff between the current text and a chosen version. Restoring writes
that version back without recording a revision, so restoring the same version
twice changes nothing. Revisions are local history and are **not** exported.

**Trash.** `deletedAt` on `notes` and `world_entries`. Deleting sets it. Lists,
wikilink resolution, the workspace catalog, entity lookups and the FTS index
ignore trashed rows (the index triggers carry the `deleted_at IS NULL`
condition, so a soft delete drops the document and a restore re-adds it).
`Trash.purge` is the single hard delete: it removes links, tags, canvas nodes
and revisions that point at the item. Items are purged automatically 30 days
after deletion, on database open. The trash travels with `.dhcampaign` v7, so an
import does not bring back deleted items.

**Subpages.** `parentId` on notes only, at most 5 levels, cycles refused by
`setParent`. Deleting or purging a note lifts its children one level instead of
trashing them with it, so nothing disappears unnoticed. The editor shows a
breadcrumb and the subpages; "Move under…" re-parents. On import, a `parentId`
that is missing from the file or part of a cycle is dropped.

Migration: the columns are added only where missing, because a chained upgrade
can reach this step after an earlier step already created the table with the
current definition (same lesson as v12). The FTS triggers are rebuilt after the
columns exist.

Not done: revisions for other entities, a trash view across campaigns, and
restoring a note's old parent (a restored note returns to the top level).
