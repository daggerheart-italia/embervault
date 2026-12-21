**English** | [Italiano](REDESIGN_VALIDATION.it.md)

# R0/R1 validation record

R2/R3 verification is recorded at the end of this document. The results in
this R0/R1 section describe that earlier scope.

Date: 2026-12-07. Environment: Windows, Flutter 3.50.2 stable / Dart 3.14.2.

## Implementation

- One semantic palette per mode, shared component specifications and motion.
- Appearance preferences saved in the existing settings store; router and
  campaign data survive a live theme change.
- Opaque fallback on small windows, high contrast, reduced motion or the user's
  transparency preference. No continuously animated backgrounds or skeletons.
- Existing routes and repository interfaces retained. No schema, export-format
  or dependency changes.
- Naming audit covers Windows resource/title, Linux title, Android application
  label, and macOS/iOS product/display names. Package identifiers stay lowercase.
- See [ADR-009](decisions/ADR-009-design-system-and-appearance.md) for the token
  model and the decision to use Flutter's built-in animation primitives.

## Automated and visual checks

Regression verification repeated on 2026-12-09 after theme caching, batched grid
drawing, lighter card hover and large-text layout fixes: all 195 tests passed.

| Check | Result |
|---|---|
| `flutter analyze --no-pub` | No issues found |
| Full `flutter test --no-pub` suite | 195 tests passed |
| R0 Windows debug compilation | Passed |
| Normal text and semantic foreground/background pairs | WCAG AA, at least 4.5:1, both palettes |
| Functional outline against raised surface | At least 3:1, both palettes |
| Appearance reload / System mode / live selection | Passed |
| Reduced motion, opaque fallback, large-text primitives | Passed |
| Existing campaign and knowledge-system flows | Passed |
| Live theme change preserves note route and editor | Passed |

`test/redesign_workspaces_test.dart` visits campaigns, overview, notes, editor,
session, encounter list/editor, library, graph, canvas and settings. It scrolls
lazy content as well as checking the initial viewport, in both modes at:

- 375 × 812, normal text;
- 1280 × 900, normal text;
- 375 × 812, 200% text and reduced motion;
- 812 × 375, 200% text and reduced motion.

The screenshot-enabled run creates 88 workspace images and four component
gallery images in `build/redesign/`. Review covered light/dark surfaces,
desktop and phone layouts, the compact editor toolbar, graph framing and
canvas/card legibility. Test screenshots use local system fonts and bundled
Material icons; no font binaries are added to the repository.

Reproduce on Windows PowerShell:

```powershell
$env:EMBERVAULT_SCREENSHOTS = '1'
flutter test --no-pub
```

These are logical phone/landscape form factors rendered on Windows, not
measurements from an Android/iOS device. Physical mobile GPU profiling remains
part of the release-quality work in R10.

## Profile-mode frame measurements

The initial Windows profile run completed: 24 route/theme groups, 369 frames.
Maximum build time was 58.438 ms, maximum raster time 75.709 ms, and maximum
total span 144.566 ms; 199 total spans exceeded 16 ms. This does not satisfy
R1's performance acceptance criterion.

Optimized runs completed on 2026-12-09 with timestamp-based attribution:

| Window | Frames | Max build | Max raster | Max total span | Total spans >16 ms |
|---|---:|---:|---:|---:|---:|
| Desktop, 1265.6 × 862.4 logical pixels | 439 | 51.006 ms | 41.124 ms | 93.553 ms | 107 |
| Compact, 376 × 806.4 logical pixels | 537 | 55.364 ms | 251.916 ms | 291.321 ms | 144 |

Functional and responsive verification is complete. The strict 16 ms criterion
remains unmet on this host (Impeller OpenGLESSDF); it is not marked accepted.
R2/R3 development proceeds at the owner's explicit request of 2026-12-09, with
this performance gap retained as open work. Neither run measures a mobile GPU.

The reproducible harness uses an isolated in-memory campaign with notes,
character, session, countdown, encounter, adversary, graph links and canvas
nodes. It warms each route in both themes, then records engine `FrameTiming`
for route transitions and theme changes. It never opens the user's database or
settings. Its result includes build, raster and total-span maxima, frame counts
and the number of total spans exceeding 16 ms per route.

```powershell
flutter run --profile -d windows -t tool/redesign_profile.dart
flutter run --profile -d windows -t tool/redesign_profile.dart --dart-define=COMPACT_PREVIEW=true
```

Results are written to `build/redesign/profile-desktop.json` and
`build/redesign/profile-phone.json`. The compact run is still a desktop GPU
measurement. Debug/widget-test durations are never used as performance proof.

## R2/R3 implementation and verification — 2026-12-09

| Check | Result |
|---|---|
| Full suite, `flutter test --no-pub --concurrency=1` | 209 passed |
| `flutter analyze --no-pub` | No issues found |
| FTS, 10,000 notes, seven warm samples | 64.868–93.383 ms; conservative p95 93.383 ms, below 100 ms |
| Windows debug build, `lib/main.dart` | Passed; `build/windows/x64/runner/Debug/embervault.exe` |
| v8→v9 preservation, earlier migrations, export/import | Passed |
| R2/R3 desktop/phone logical layouts, light/dark | Passed; eight screenshots inspected |
| Physical Android/iOS device and mobile GPU | Not measured |

Raw final-run logs: `build/redesign/full-tests.log`,
`build/redesign/analyze.log`, `build/redesign/fts-benchmark.json`,
`build/redesign/windows-build.log`.

The campaign overview opens the additive workspace route. Tests cover three
panes, resizing, editor retention, focusing existing tabs, legacy deep links,
folders, launcher recents, campaign isolation and persistence reload. Compact
windows show one pane and retain the saved split layout. Folders and filing
are device-local organization, excluded from campaign exports.

World entries now support typed properties and titled Markdown sections,
including links, tags, graph/canvas lookup and campaign format v3 round trips.
Migration tests preserve v8 IDs, text and timestamps and backfill the derived
FTS5 index. Earlier migration and export formats remain supported. Invalid
imported metadata is rejected before campaign insertion.

The search benchmark inserts 10,000 notes, queries a common prefix matching
all records, warms once and records seven repository calls with campaign scope.
It includes SQLite ranking and result mapping. The maximum sample is the
conservative p95 estimate for seven samples; the test keeps the 100 ms limit.
Run without concurrent rendering or builds:

```powershell
flutter test --no-pub --concurrency=1 test/features/global_search/fts_search_test.dart
```

`test/features/world/world_ui_test.dart` exercises numeric validation, property
and section persistence, repeated inline links, mouse previews, long-press
sheets and workspace composition in both themes at 1600 × 1000 and 375 × 812.
With `EMBERVAULT_SCREENSHOTS=1`, it writes eight R2/R3 images to
`build/redesign/`. These are logical form factors on Windows, not physical
Android/iOS device or mobile GPU verification. The R1 frame-time gap above
remains open.

## Encounter Board (1.0.5+5)

Date: 2026-12-21. Environment: Windows, Flutter 3.50.3 stable.

Measured results: `flutter analyze` reports no issues; `flutter test` passes
343 tests, including `test/features/encounter_board/` (Battle Points, board
persistence, portability, service, composer, board and builder screens).

**Not verified** (release requirements still open): p95/p99 frame-time
measurements on desktop and a physical device, package build checks, two full
encounter-management sessions and physical mobile usability. The release stays
in preview until these are recorded.

### Encounter Board desktop performance

Measured with `tool/encounter_board_profile.dart` in profile mode on Windows,
1280×900 window, synthetic mouse input, warm route, total frame time. Raw data in
`build/redesign/profile-encounter-board.json`.

Before the reduced card, 48 instances, zoom out (3× → 0.1×): p95 66.7 ms, worst
80.1 ms, 25 of 42 frames over 16 ms (build p95 19.9 ms, raster p95 22.3 ms). Pan
and zoom in were smooth (p95 ≤ 10 ms).

After (below 0.5× the card shows only name, HP and Stress), two runs: p95 15.6
and 13.0 ms, worst 28.8 and 21.1 ms, 3 and 2 frames over 16 ms of 54 and 56
(build p95 6.6 and 5.7 ms, raster p95 7.1 and 5.6 ms).

**Limits:** desktop only, two runs, 48 simple adversaries. Still to measure: the
plan's fixture (100 instances, 20 expanded cards, 500 mixed nodes), the physical
mobile fixture and input-to-response. The 0.5× threshold was not compared with
alternatives.

### Encounter Board: plan fixture on desktop

Measured with `tool/encounter_board_profile.dart --dart-define=PLAN=true` in
profile mode on Windows, 1280×900 window, synthetic mouse input. Fixture: 100
instances (20 expanded, 80 collapsed) and 500 nodes (400 sticky notes and
groups). Three 10 s phases: pan, zoom, mixed (alternating pan and zoom toward the
extra nodes). Plan target: p95 build and raster ≤16.7 ms, each.

**Before the reduced sticky/group rendering:** the mixed phase collapsed (309
frames in 10 s, build p95 48.2 ms, raster p95 50.9 ms, worst 191.6 ms). Variants
showed the 400 extra nodes were the cause (without them: build 4.4 ms, raster
14.8 ms), all mounted at once when zoomed far out.

**After** (below 0.5× sticky notes show static text, groups only the title), two
runs:

| Phase | frames | build p95 | raster p95 | total p95 | worst |
|---|---|---|---|---|---|
| pan (run 1 / 2) | 783 / 510 | 2.0 / 2.2 ms | 7.6 / 8.1 ms | 11.8 / 22.7 ms | 18.8 / 29.7 ms |
| zoom (run 1 / 2) | 563 / 358 | 5.7 / 6.7 ms | 8.3 / 8.6 ms | 13.7 / 26.3 ms | 36.4 / 40.6 ms |
| mixed (run 1 / 2) | 607 / 457 | 10.7 / 11.1 ms | **21.1 / 21.9 ms** | 37.0 / 50.6 ms | 82.9 / 85.3 ms |

Pan and zoom meet the target for build and raster. **The mixed phase does not:**
raster stays above 16.7 ms in both runs, so the plan target is not met. Groups
only (400): raster p95 26.1 ms, build p95 32.9 ms.

**Limits:** noisy measurements (run 2 has many more slow frames even in pan), one
machine, identical adversaries. Not measured: dragging, input-to-response time,
memory, physical mobile device, rebuilds of expanded cards when an enemy changes.
The cause of the remaining raster cost is not investigated.

#### Residual raster cost of the mixed phase: inconclusive investigation

Goal: find why the mixed-phase raster p95 stayed above 16.7 ms. Experiment: same
plan fixture, mixed phase only, two runs per variant in alternating order.
Raster p95 (run 1 / run 2):

| Variant | Raster p95 |
|---|---|
| current code | 16.7 / 8.5 ms |
| no `Clip.antiAlias` on the reduced cards | 15.7 / 25.7 ms |
| `RepaintBoundary` on every node | 13.0 / 41.9 ms |
| far nodes reduced to a grey rectangle (lower bound) | 6.8 / 15.4 ms |

**Outcome:** run-to-run noise on identical code (8.5 to 21.9 ms for the current
code across the three runs overall; 6.8 to 15.4 ms even for plain grey
rectangles) exceeds the differences between variants. No cause can be
attributed and no fix was applied. Only shadows are ruled out (theme elevation
is 0).

**Consequence:** the earlier measurement (raster 21.1 and 21.9 ms) stands as a
measurement, but "target not met" is not demonstrated on this machine. The
laptop has two GPUs (Intel UHD and RTX 3060), a "Balanced" power plan and other
applications open; their effect is not verified. A decision needs many repeats
with the median, on an idle machine with the app on the dedicated GPU, or a
reference device. The tool supports `--dart-define=PHASE=mixed`.

### Final 1.0.5 verification (Flutter 3.50.4)

Date: 2026-12-22. Environment: Windows, Flutter 3.50.4 stable (upgraded from the
3.50.3 used for the earlier measurements) with an updated `pubspec.lock` (17
transitive packages). `flutter analyze` reports no issues; `flutter test` passes
345 tests. The release workflow uses Flutter 3.50.4; the v1.0.5 release was
built by CI on all platforms. The earlier performance measurements still refer to
Flutter 3.50.3.
