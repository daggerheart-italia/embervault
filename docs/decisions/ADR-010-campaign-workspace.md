**English** | [Italiano](ADR-010-campaign-workspace.it.md)

# ADR-010: Campaign workspace

Status: accepted. Date: 2026-12-09. Scope: redesign R2.

The workspace is an additive route, `/campaigns/:id/workspace`. Existing routes
remain valid. Each visited tab retains its own navigator and editor state;
hidden tabs stop tickers and cannot receive focus. Restored tabs mount lazily.
Inner navigators suppress system route reports so their history does not replace
the workspace URL. Navigation to an already open card activates its tab.

Layouts contain at most 32 tabs and three visible, resizable panes. Compact
windows show the active pane while preserving the saved split layout. Tabs,
ratios, folders, filing and recent creation kinds are saved per campaign in
the existing local settings store. Folders organize this device's workspace;
they do not introduce domain subpages or alter campaign exports. Settings writes
are serialized and replace the file atomically.

The sidebar unifies campaign cards with filtering, sorting and multiple
selection. A searchable launcher creates existing entity types. Maps remain R5.
Pane scope supplies open-beside actions to links and previews without coupling
the domain repositories to navigation.
