**English** | [Italiano](ADR-011-world-knowledge-and-search.it.md)

# ADR-011: World metadata and derived full-text search

Status: accepted. Date: 2026-12-09. Scope: redesign R3.

Schema v9 adds two JSON arrays to world entries: typed properties and titled
Markdown sections. Existing fields, IDs and timestamps survive migration.
Property values support text, finite numbers, booleans and valid calendar dates.
Transactional read-modify-write operations preserve unrelated metadata changes.

World entries participate in tags, manual relations, wikilinks, graph/canvas
lookups, search and campaign export. Campaign format v3 includes these entries
and metadata; older formats remain readable. Imports validate metadata before
inserting campaign data. Deletion removes polymorphic references.

SQLite FTS5 indexes campaign content and the global SRD. Triggers keep the
derived index current, including import and seed writes. Stable rowid ranges
make updates independent of corpus size. Type tokens are indexed so per-type
ranking intersects postings before loading display metadata. Search terms are
quoted Unicode prefix tokens; user text cannot supply FTS syntax. Campaign
scope includes global library documents. Canonical identities deduplicate
translations and results display the preferred available locale.

The FTS index is rebuildable and is excluded from exports. It is not authoritative
campaign data. Entity lookups are live auto-disposed streams. Hover previews
and long-press sheets remain read-only, cancel pending overlays on disposal,
scroll or hidden panes, and offer navigation through the existing routes.
