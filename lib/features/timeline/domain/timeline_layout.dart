import 'dart:ui';

/// Minimal event shape needed for layout, so the algorithm is independent of
/// the database row.
class TimelineSpan {
  const TimelineSpan({
    required this.id,
    required this.trackIndex,
    required this.startDay,
    this.endDay,
  });

  final String id;
  final int trackIndex;
  final int startDay;
  final int? endDay;

  int get lastDay =>
      (endDay != null && endDay! > startDay) ? endDay! : startDay;
}

/// A drawn pill (one event) or a "+N" cluster (several overlapping pills).
class TimelineItem {
  const TimelineItem(this.rect, this.ids);

  final Rect rect;
  final List<String> ids;

  bool get isCluster => ids.length > 1;
}

const timelineMinPillWidth = 56.0;
const timelineClusterGap = 6.0;

/// Places events on their track rows. [pixelsPerDay] and [originDay] define the
/// horizontal view; [rowHeight] and [pillHeight] the vertical one. Events on
/// one track whose pills would overlap (or sit within [timelineClusterGap])
/// are merged into one cluster item spanning them, so zooming out collapses
/// dense stretches to "+N" instead of overdrawing. O(n log n).
List<TimelineItem> layoutTimeline(
  List<TimelineSpan> events, {
  required double pixelsPerDay,
  required double originDay,
  required double rowHeight,
  required double pillHeight,
}) {
  final byTrack = <int, List<TimelineSpan>>{};
  for (final e in events) {
    (byTrack[e.trackIndex] ??= []).add(e);
  }
  final items = <TimelineItem>[];
  for (final entry in byTrack.entries) {
    final spans = entry.value..sort((a, b) => a.startDay.compareTo(b.startDay));
    final top = entry.key * rowHeight + (rowHeight - pillHeight) / 2;
    double left = 0, right = 0;
    var ids = <String>[];
    void flush() {
      if (ids.isNotEmpty) {
        items.add(
          TimelineItem(Rect.fromLTRB(left, top, right, top + pillHeight), ids),
        );
      }
      ids = [];
    }

    for (final e in spans) {
      final l = (e.startDay - originDay) * pixelsPerDay;
      final w = (e.lastDay - e.startDay) * pixelsPerDay;
      final r = l + (w > timelineMinPillWidth ? w : timelineMinPillWidth);
      if (ids.isNotEmpty && l <= right + timelineClusterGap) {
        if (r > right) right = r;
        ids.add(e.id);
      } else {
        flush();
        left = l;
        right = r;
        ids = [e.id];
      }
    }
    flush();
  }
  return items;
}
