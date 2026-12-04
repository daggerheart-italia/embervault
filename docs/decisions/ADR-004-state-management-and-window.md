**English** | [Italiano](ADR-004-state-management-and-window.it.md)

# ADR-004: Riverpod, go_router and window_manager

## Status
Accepted

## State management: Riverpod
`flutter_riverpod` (3.x) gives compile-safe dependency injection, providers
that don't need `BuildContext`, and first-class support for the
stream-based, reactive queries Drift produces. Bloc was considered and
rejected as too much ceremony for CRUD-heavy screens; GetX was rejected for
its untyped global state and poor testability.

Convention (see `ARCHITECTURE.md`): plain hand-written providers for simple
DI (database, logger, settings, window manager), `@riverpod` codegen
reserved for feature notifiers with actual behavior.

## Routing: go_router
First-party, `StatefulShellRoute.indexedStack` fits the persistent
multi-section navigation model out of the box, and it's the natural path to
deep links later. The Flutter team describes it as feature-complete
(bugfix-only maintenance) — acceptable for our needs, since we're not
waiting on new go_router features.

## Desktop windowing: window_manager
Handles fullscreen/maximized/windowed state, size presets, bounds
persistence and multi-monitor positioning on Windows/macOS/Linux. Actively
maintained by the leanflutter org, but publicly migrating towards a new
native core (`libnativeapi`) in a future major version — something to
re-verify before any major-version upgrade, since the basic API surface we
depend on (`setFullScreen`, `setBounds`, `maximize`) could change shape.

## Rejected: flutter_adaptive_scaffold
Initially considered for the desktop/tablet/phone shell (it's Flutter-team
published), but verified as **discontinued** on pub.dev before adding it.
Replaced with a small hand-rolled `AdaptiveShell`
(`lib/shared/widgets/adaptive_shell.dart`) driven by the same
`Breakpoints` used everywhere else, at no real cost since the shell only
needs a rail/bottom-nav switch.

## A note on verification
Both `flutter_adaptive_scaffold` (discontinued) and `sqlite3_flutter_libs`
(emptied out, "no longer does anything" as of 0.6.0) were caught by checking
pub.dev directly before committing to them, not by trusting prior
familiarity with the package. `go_router` 18.x also turned out to require a
newer Flutter SDK than was initially installed (it pulls in the new
`material_ui`/`cupertino_ui` packages) — resolved by upgrading Flutter to
current stable (3.47.4) rather than downgrading go_router. Re-verify
maintenance status for any new dependency before adding it.
