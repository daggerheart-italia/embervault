**English** | [Italiano](ADR-013-maps-with-pins.it.md)

# ADR-013: Maps with pins

Status: accepted. Date: 2026-12-11. Scope: redesign R5.

Schema v11 adds `campaign_maps` and `map_pins`, both cascading from the campaign
(pins from their map). A map's base image is an ADR-012 attachment (`ownerType`
`map`, role `base`), stored uncropped. Pin positions are normalized 0..1 so they
survive any image size; `MapRepository` clamps them on every write, which is
also the only path used by the UI. A pin optionally links to a world card
through `targetType`/`targetId` columns rather than `EntityLink` rows: one
record to keep consistent, at the cost of no map backlinks in the graph yet.
A pin's color is an index into palette roles (`mapPinColors`), not an ARGB value,
so it follows light/dark themes and the "tokens only" rule.

Rendering uses one `CustomPainter` inside the `InteractiveViewer`, not a widget
per pin. The canvas is scaled by `1/zoom` per marker so pins keep a constant
screen size, glyph and label layouts are cached (they do not depend on zoom),
and the painter repaints from the `TransformationController`. Pins are clustered
on a grid in screen space and re-clustered on every repaint; a test checks that
a pass over 200 pins stays far below a frame. Tapping a cluster zooms into it;
tapping a pin edits it (label, icon, color, linked card with peek and open);
long-press or right-click adds a pin; the app bar lists pins and centers on one.

`.dhcampaign` format v5 adds `maps` and `mapPins`; the base image travels as an
attachment. On import, pins of a map that is not in the file are dropped and
coordinates are clamped.

Not done: nested maps (a pin opening a child map), dragging a pin to move it
(its position is set when created), and backlinks from cards to the maps that
pin them.
