# ADR-009: Shared design system and appearance

Status: accepted. Date: 2026-12-07. Scope: redesign R0/R1.

Both themes use the same component specifications. `AppPalette`, a lerpable
`ThemeExtension`, owns ink/parchment surfaces, ember actions and semantic
hope/fear/arcane colors. `AppSpacing`, `AppRadii` and `AppMotion` centralize
spacing, shape and motion. Feature widgets obtain colors from the active theme.
Headings use a local serif stack; controls use the system sans stack. No network
font request is needed, preserving offline operation.

`AppearanceController` persists `app.themeMode` (system/light/dark) and
`app.reduceTransparency` in the existing settings store. Invalid mode values
fall back to system. Theme changes keep the router and database alive.
First-launch language selection uses the same themes.

`GlassPanel` only enables clipped blur on desktop-sized windows. Small windows,
high contrast, reduced motion and the explicit transparency preference use
opaque surfaces. Ordinary cards are opaque and hover changes paint, not layout.
Animations are finite, use 150/240/300 ms tokens and respect reduced motion.
The component gallery is available from Settings > Appearance.

No additional animation or chart dependencies are needed for R0/R1:
`flutter_animate` and `animations` duplicate the finite fades and standard
Material transitions available in Flutter. `fl_chart` is deferred until a
milestone actually introduces charts. No reference-site code or assets are reused.

Validation covers WCAG AA text pairs, functional boundaries, preference reload,
light/dark rendering at phone/desktop sizes and large text with reduced motion.
Engine frame timings must be measured in profile mode; debug/widget-test
timings do not prove the 16 ms transition acceptance criterion.
