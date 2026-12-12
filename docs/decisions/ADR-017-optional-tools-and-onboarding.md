**English** | [Italiano](ADR-017-optional-tools-and-onboarding.it.md)

# ADR-017: Optional tools, Fear trend and first-run tour

Status: accepted. Date: 2026-12-12. Scope: redesign R9/R10.

Settings > Tools switches the dashboard cards for the Knowledge Graph, Story
Canvas, Timeline, Maps and Player View. The choice is stored as the list of
*disabled* modules (`tools.disabled` in the local settings file), so every
existing user keeps everything and unknown names are ignored. Hiding a module
removes only its card: routes and data stay, deep links keep working.

The campaign overview shows a `CustomPainter` sparkline of the last 40 Fear
changes from `fear_history` (nothing until there are two points). The first-run
tour is a four-step dialog shown once (`onboarding.seen`); any dismissal counts.

Not done: local ambient audio (needs an audio dependency and licensed assets),
HP/Stress heatmaps, and the optional relationship tree/radar/dictionary tools.
R10's pixel-compared golden tests were not added: renders are font- and
platform-dependent and would be flaky on CI; the existing light/dark render
tests and the color-token audit remain.
