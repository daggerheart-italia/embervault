**English** | [Italiano](ADR-016-publishing-and-gm-only.it.md)

# ADR-016: Publishing and the GM-only flag

Status: accepted. Date: 2026-12-12. Scope: redesign R8.

Schema v14 adds `gm_only` to `notes` and `world_entries`. The flag is not a
content edit, so setting it records no revision and leaves `updatedAt` alone.

`PublishingService` produces a Markdown zip or a self-contained read-only HTML
wiki (one page per entry, an index with kind filters and client-side search,
no network access, no scripts that load anything). Both outputs are built from
one filtered snapshot: trashed items and GM-only items are removed *before*
rendering, so no later step can leak them. Wikilinks to hidden pages are written
as plain text, and the search index is built from the same filtered snapshot.
Markdown is HTML-escaped first and formatted afterwards (`markdownToHtml`), so
raw HTML typed into a note never reaches the output.

The campaign backup format (`.dhcampaign`, v8) keeps GM-only items: it is a
backup, not a publication. Older files import with `gmOnly` defaulting to false.

Not done: the Player View in a separate OS window. `window_manager` 0.7's
multi-window API could not be verified here and needs native runner changes,
so the Player View stays an in-app screen.
