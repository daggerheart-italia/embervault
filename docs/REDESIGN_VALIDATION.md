**English** | [Italiano](REDESIGN_VALIDATION.it.md)

# R0/R1 validation record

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
