**English** | [Italiano](ADR-014-timeline-and-canvas.it.md)

# ADR-014: Timeline and evolved Story Canvas

Status: accepted. Date: 2026-12-11. Scope: redesign R6.

Schema v12 adds `timeline_tracks` and `timeline_events`, and four columns to
`canvas_nodes` (`kind`, `title`, `width`, `height`). Existing rows get
`kind = entity` when they have an entity type and stay `sticky` otherwise.

**Timeline.** Time is a unit-less whole day number (`startDay`, optional
`endDay`); there is no calendar, so a fantasy calendar is not modelled. A free
text date label can be added per event later without breaking the format. A
track has a name and a palette color index (shared with map pins, so it follows
light/dark themes); an event optionally links to a world card through
`targetType`/`targetId`, as map pins do. Rendering is one `CustomPainter`
(rows, ruler, pills). `layoutTimeline` is a pure function: pills of one track
that would overlap or sit within 6 px are merged into a "+N" cluster, so zooming
out collapses dense stretches and zooming in separates them. Zoom is the mouse
wheel or pinch around the pointer, pan is a drag, "fit" frames all events;
long-press or right-click on a row adds an event, a tap edits it, a tap on a
cluster zooms into it. `TimelineRepository` is the only write path and turns an
end day not after the start into a single-day event.

**Canvas.** Nodes are entity cards, sticky notes, images (an ADR-012 attachment
owned by the node, owner type `canvasNode`, role `image`) and titled group
frames. Group membership is geometric: dragging a group moves the cards whose
center lies inside it; there is no parent column, so moving or resizing a frame
re-groups naturally. Only nodes intersecting the viewport plus a 300 px margin
are built, recomputed from the `TransformationController`; edges outside the
view are skipped; the minimap is one painter. Entity and sticky cards stay
widgets so their editors keep working. Undo/redo (`CanvasHistory`, Ctrl+Z /
Ctrl+Shift+Z / Ctrl+Y and app bar buttons) is an in-memory stack of 100
commands covering move, resize, add and remove; it is lost when the screen
closes. Text edits in notes and group titles are not part of it (the text field
has its own undo). Removing an image node keeps its attachment so undo works;
the orphan sweep deletes it at the next launch if the node stays removed.

`.dhcampaign` format v6 adds `timelineTracks` and `timelineEvents`; canvas
nodes carry the new columns and image nodes travel as attachments. On import,
events of a track not in the file are dropped. Files up to v5 still import.

Not done: calendars, event dependencies and drag-to-move/resize of events (they
are edited in a dialog), multi-select on the canvas, and undo of text edits
across sessions.
