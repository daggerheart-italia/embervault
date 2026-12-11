import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../data/db/app_database.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/design_system.dart';
import '../../entity_links/presentation/entity_type_display.dart';
import '../../maps/presentation/map_view_screen.dart' show mapPinColors;
import '../../world/data/world_providers.dart';
import '../../world/domain/world_entry.dart';
import '../data/timeline_repository.dart';
import '../domain/timeline_layout.dart';

const _gutter = 140.0;
const _ruler = 32.0;
const _rowHeight = 56.0;
const _pillHeight = 28.0;

class TimelineScreen extends ConsumerStatefulWidget {
  const TimelineScreen({super.key, required this.campaignId});
  final String campaignId;

  @override
  ConsumerState<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends ConsumerState<TimelineScreen> {
  double _ppd = 8; // pixels per day
  double _origin = -5; // day at the left edge of the plot
  double _scrollY = 0;
  Size _size = Size.zero;
  double _startPpd = 8;
  Offset _startFocal = Offset.zero;
  double _startOrigin = 0;

  double get _plotWidth => _size.width - _gutter;

  double _dayAt(double x) => _origin + (x - _gutter) / _ppd;

  void _zoomAround(double factor, double x) {
    final day = _dayAt(x);
    _ppd = (_ppd * factor).clamp(0.05, 400);
    _origin = day - (x - _gutter) / _ppd;
  }

  void _fit(List<TimelineEventRow> events) {
    if (events.isEmpty || _plotWidth <= 0) return;
    final first = events.map((e) => e.startDay).reduce(math.min);
    final last = events.map((e) => e.endDay ?? e.startDay).reduce(math.max);
    final span = math.max(last - first, 1);
    setState(() {
      _ppd = ((_plotWidth - 120) / span).clamp(0.05, 400);
      _origin = first - 60 / _ppd;
      _scrollY = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tracks =
        ref.watch(timelineTracksProvider(widget.campaignId)).value ?? const [];
    final events =
        ref.watch(timelineEventsProvider(widget.campaignId)).value ?? const [];
    final palette = AppPalette.of(context);
    final trackIndex = {for (final (i, t) in tracks.indexed) t.id: i};
    final byId = {for (final e in events) e.id: e};
    final colors = mapPinColors(palette);

    final items = layoutTimeline(
      [
        for (final e in events)
          if (trackIndex[e.trackId] != null)
            TimelineSpan(
              id: e.id,
              trackIndex: trackIndex[e.trackId]!,
              startDay: e.startDay,
              endDay: e.endDay,
            ),
      ],
      pixelsPerDay: _ppd,
      originDay: _origin,
      rowHeight: _rowHeight,
      pillHeight: _pillHeight,
    );

    return AppScaffold(
      fullBleed: true,
      appBar: AppBar(
        title: Text(l10n.timelineTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.fit_screen_outlined),
            tooltip: l10n.fitViewAction,
            onPressed: () => _fit(events),
          ),
          IconButton(
            icon: const Icon(Icons.playlist_add),
            tooltip: l10n.addTrackAction,
            onPressed: () => _editTrack(null),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: tracks.isEmpty
          ? AppEmptyState(icon: Icons.timeline, title: l10n.noTracksYet)
          : LayoutBuilder(
              builder: (context, constraints) {
                _size = constraints.biggest;
                return Listener(
                  onPointerSignal: (e) {
                    if (e is PointerScrollEvent) {
                      setState(
                        () => _zoomAround(
                          e.scrollDelta.dy < 0 ? 1.15 : 1 / 1.15,
                          e.localPosition.dx,
                        ),
                      );
                    }
                  },
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onScaleStart: (d) {
                      _startPpd = _ppd;
                      _startFocal = d.localFocalPoint;
                      _startOrigin = _origin;
                    },
                    onScaleUpdate: (d) => setState(() {
                      _ppd = (_startPpd * d.scale).clamp(0.05, 400);
                      // Keep the day under the initial focal point under the
                      // current one: handles pan and pinch together.
                      final day =
                          _startOrigin + (_startFocal.dx - _gutter) / _startPpd;
                      _origin = day - (d.localFocalPoint.dx - _gutter) / _ppd;
                      _scrollY = (_scrollY - d.focalPointDelta.dy).clamp(
                        0.0,
                        math.max(
                          0.0,
                          tracks.length * _rowHeight - (_size.height - _ruler),
                        ),
                      );
                    }),
                    onTapUp: (d) =>
                        _onTap(d.localPosition, tracks, items, byId),
                    onLongPressStart: (d) => _addAt(d.localPosition, tracks),
                    onSecondaryTapUp: (d) => _addAt(d.localPosition, tracks),
                    child: ClipRect(
                      child: CustomPaint(
                        size: _size,
                        painter: _TimelinePainter(
                          tracks: tracks,
                          items: items,
                          events: byId,
                          trackIndex: trackIndex,
                          colors: colors,
                          palette: palette,
                          textColor: Theme.of(context).colorScheme.onSurface,
                          ppd: _ppd,
                          origin: _origin,
                          scrollY: _scrollY,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  /// Pixel position inside the plot for an item rect (see [_TimelinePainter]).
  Offset _plotOrigin() => Offset(_gutter, _ruler - _scrollY);

  void _onTap(
    Offset at,
    List<TimelineTrackRow> tracks,
    List<TimelineItem> items,
    Map<String, TimelineEventRow> byId,
  ) {
    if (at.dy < _ruler) return;
    if (at.dx < _gutter) {
      final i = ((at.dy - _ruler + _scrollY) / _rowHeight).floor();
      if (i >= 0 && i < tracks.length) _editTrack(tracks[i]);
      return;
    }
    final local = at - _plotOrigin();
    for (final item in items) {
      if (!item.rect.contains(local)) continue;
      if (item.isCluster) {
        // Zoom so the cluster's pills separate.
        setState(() => _zoomAround(2.5, at.dx));
      } else {
        _editEvent(byId[item.ids.single]!, tracks);
      }
      return;
    }
  }

  void _addAt(Offset at, List<TimelineTrackRow> tracks) {
    if (at.dx < _gutter || at.dy < _ruler) return;
    final i = ((at.dy - _ruler + _scrollY) / _rowHeight).floor();
    if (i < 0 || i >= tracks.length) return;
    _editEvent(null, tracks, track: tracks[i], day: _dayAt(at.dx).round());
  }

  Future<void> _editTrack(TimelineTrackRow? track) async {
    final repo = ref.read(timelineRepositoryProvider);
    final r = await showDialog<_TrackEdit>(
      context: context,
      builder: (_) => _TrackDialog(track: track),
    );
    if (r == null) return;
    if (r.delete && track != null) {
      await repo.deleteTrack(track.id);
    } else if (track == null) {
      await repo.addTrack(widget.campaignId, r.name, color: r.color);
    } else {
      await repo.updateTrack(track.id, name: r.name, color: r.color);
    }
  }

  Future<void> _editEvent(
    TimelineEventRow? event,
    List<TimelineTrackRow> tracks, {
    TimelineTrackRow? track,
    int? day,
  }) async {
    final repo = ref.read(timelineRepositoryProvider);
    final r = await showDialog<_EventEdit>(
      context: context,
      builder: (_) => _EventDialog(
        event: event,
        tracks: tracks,
        trackId: event?.trackId ?? track!.id,
        day: event?.startDay ?? day ?? 0,
        campaignId: widget.campaignId,
      ),
    );
    if (r == null) return;
    if (r.delete && event != null) {
      await repo.deleteEvent(event.id);
    } else if (event == null) {
      await repo.addEvent(
        r.trackId,
        title: r.title,
        startDay: r.startDay,
        endDay: r.endDay,
        targetType: r.targetType,
        targetId: r.targetId,
      );
    } else {
      await repo.updateEvent(
        event.id,
        title: r.title,
        startDay: r.startDay,
        endDay: r.endDay,
        trackId: r.trackId,
        targetType: r.targetType,
        targetId: r.targetId,
      );
    }
  }
}

class _TimelinePainter extends CustomPainter {
  _TimelinePainter({
    required this.tracks,
    required this.items,
    required this.events,
    required this.trackIndex,
    required this.colors,
    required this.palette,
    required this.textColor,
    required this.ppd,
    required this.origin,
    required this.scrollY,
  });

  final List<TimelineTrackRow> tracks;
  final List<TimelineItem> items;
  final Map<String, TimelineEventRow> events;
  final Map<String, int> trackIndex;
  final List<(Color, Color)> colors;
  final AppPalette palette;
  final Color textColor;
  final double ppd, origin, scrollY;

  TextPainter _text(String s, Color c, double w, {bool bold = false}) =>
      TextPainter(
        text: TextSpan(
          text: s,
          style: TextStyle(
            color: c,
            fontSize: 12,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: math.max(w, 0));

  @override
  void paint(Canvas canvas, Size size) {
    final plot = Rect.fromLTWH(
      _gutter,
      _ruler,
      size.width - _gutter,
      size.height - _ruler,
    );

    // Plot area: rows, pills, clusters.
    canvas
      ..save()
      ..clipRect(plot)
      ..translate(_gutter, _ruler - scrollY);
    final band = Paint()..color = palette.grid.withValues(alpha: 0.25);
    for (var i = 0; i < tracks.length; i += 2) {
      canvas.drawRect(
        Rect.fromLTWH(0, i * _rowHeight, plot.width, _rowHeight),
        band,
      );
    }
    final viewport = Rect.fromLTWH(
      -40,
      scrollY - 40,
      plot.width + 80,
      plot.height + 80,
    );
    final fill = Paint();
    for (final item in items) {
      if (!item.rect.overlaps(viewport)) continue;
      final trackColor = colors[_trackColor(item) % colors.length];
      final rr = RRect.fromRectAndRadius(item.rect, const Radius.circular(14));
      fill.color = item.isCluster ? palette.border : trackColor.$1;
      canvas.drawRRect(rr, fill);
      final label = item.isCluster
          ? '+${item.ids.length}'
          : events[item.ids.single]!.title;
      final fore = item.isCluster ? palette.text : trackColor.$2;
      final t = _text(label, fore, item.rect.width - 16, bold: item.isCluster);
      t.paint(
        canvas,
        Offset(
          item.rect.left +
              (item.isCluster ? (item.rect.width - t.width) / 2 : 8),
          item.rect.top + (_pillHeight - t.height) / 2,
        ),
      );
    }
    canvas.restore();

    // Gutter with track names.
    canvas
      ..save()
      ..clipRect(Rect.fromLTWH(0, _ruler, _gutter, size.height - _ruler))
      ..translate(0, _ruler - scrollY);
    for (final (i, t) in tracks.indexed) {
      final c = colors[t.color % colors.length].$1;
      canvas.drawCircle(
        Offset(14, i * _rowHeight + _rowHeight / 2),
        6,
        Paint()..color = c,
      );
      _text(
        t.name,
        textColor,
        _gutter - 36,
        bold: true,
      ).paint(canvas, Offset(28, i * _rowHeight + _rowHeight / 2 - 8));
    }
    canvas.restore();

    _paintRuler(canvas, size);
  }

  int _trackColor(TimelineItem item) {
    final e = events[item.ids.first]!;
    final i = trackIndex[e.trackId];
    return i == null ? 0 : tracks[i].color;
  }

  void _paintRuler(Canvas canvas, Size size) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, _ruler),
      Paint()..color = palette.grid.withValues(alpha: 0.5),
    );
    // Smallest 1/2/5×10^n step that keeps labels at least 80 px apart.
    var step = double.infinity;
    for (final m in [1.0, 2.0, 5.0]) {
      var s = m;
      while (s * ppd < 80) {
        s *= 10;
      }
      step = math.min(step, s);
    }
    final firstTick = (origin / step).floor() * step;
    final line = Paint()
      ..color = palette.border
      ..strokeWidth = 1;
    for (
      var d = firstTick;
      (d - origin) * ppd < size.width - _gutter;
      d += step
    ) {
      final x = _gutter + (d - origin) * ppd;
      if (x < _gutter) continue;
      canvas.drawLine(Offset(x, _ruler - 8), Offset(x, _ruler), line);
      _text('${d.round()}', textColor, 70).paint(canvas, Offset(x + 3, 8));
    }
  }

  @override
  bool shouldRepaint(_TimelinePainter old) => true;
}

class _TrackEdit {
  _TrackEdit({this.delete = false, this.name = '', this.color = 0});
  final bool delete;
  final String name;
  final int color;
}

class _TrackDialog extends StatefulWidget {
  const _TrackDialog({this.track});
  final TimelineTrackRow? track;

  @override
  State<_TrackDialog> createState() => _TrackDialogState();
}

class _TrackDialogState extends State<_TrackDialog> {
  late final _name = TextEditingController(text: widget.track?.name ?? '');
  late int _color = widget.track?.color ?? 0;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = mapPinColors(AppPalette.of(context));
    return AlertDialog(
      title: Text(l10n.trackTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _name,
            autofocus: true,
            decoration: InputDecoration(labelText: l10n.nameLabel),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (final (i, c) in colors.indexed)
                GestureDetector(
                  onTap: () => setState(() => _color = i),
                  child: CircleAvatar(
                    radius: 14,
                    backgroundColor: c.$1,
                    child: _color == i
                        ? Icon(Icons.check, size: 16, color: c.$2)
                        : null,
                  ),
                ),
            ],
          ),
        ],
      ),
      actions: [
        if (widget.track != null)
          TextButton(
            onPressed: () => Navigator.pop(context, _TrackEdit(delete: true)),
            child: Text(l10n.delete),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            final n = _name.text.trim();
            if (n.isNotEmpty) {
              Navigator.pop(context, _TrackEdit(name: n, color: _color));
            }
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

class _EventEdit {
  _EventEdit({
    this.delete = false,
    this.title = '',
    this.trackId = '',
    this.startDay = 0,
    this.endDay,
    this.targetType,
    this.targetId,
  });
  final bool delete;
  final String title, trackId;
  final int startDay;
  final int? endDay;
  final String? targetType, targetId;
}

class _EventDialog extends ConsumerStatefulWidget {
  const _EventDialog({
    required this.event,
    required this.tracks,
    required this.trackId,
    required this.day,
    required this.campaignId,
  });
  final TimelineEventRow? event;
  final List<TimelineTrackRow> tracks;
  final String trackId, campaignId;
  final int day;

  @override
  ConsumerState<_EventDialog> createState() => _EventDialogState();
}

class _EventDialogState extends ConsumerState<_EventDialog> {
  late final _title = TextEditingController(text: widget.event?.title ?? '');
  late final _start = TextEditingController(text: '${widget.day}');
  late final _end = TextEditingController(
    text: widget.event?.endDay?.toString() ?? '',
  );
  late String _trackId = widget.trackId;
  String? _type, _id;
  String? _error;

  @override
  void initState() {
    super.initState();
    _type = widget.event?.targetType;
    _id = widget.event?.targetId;
  }

  @override
  void dispose() {
    _title.dispose();
    _start.dispose();
    _end.dispose();
    super.dispose();
  }

  void _save() {
    final l10n = AppLocalizations.of(context)!;
    final start = int.tryParse(_start.text.trim());
    final endText = _end.text.trim();
    final end = endText.isEmpty ? null : int.tryParse(endText);
    if (_title.text.trim().isEmpty ||
        start == null ||
        (endText.isNotEmpty && end == null)) {
      setState(() => _error = l10n.eventInvalid);
      return;
    }
    Navigator.pop(
      context,
      _EventEdit(
        title: _title.text.trim(),
        trackId: _trackId,
        startDay: start,
        endDay: end,
        targetType: _type,
        targetId: _id,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final entries = <WorldEntry>[
      for (final k in WorldEntryKind.values)
        ...?ref
            .watch(
              worldEntriesProvider((campaignId: widget.campaignId, kind: k)),
            )
            .value,
    ];
    final linked = entries.where((e) => e.id == _id).firstOrNull;
    return AlertDialog(
      title: Text(l10n.eventTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _title,
              autofocus: true,
              decoration: InputDecoration(
                labelText: l10n.nameLabel,
                errorText: _error,
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _start,
                    keyboardType: const TextInputType.numberWithOptions(
                      signed: true,
                    ),
                    decoration: InputDecoration(labelText: l10n.eventStartDay),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _end,
                    keyboardType: const TextInputType.numberWithOptions(
                      signed: true,
                    ),
                    decoration: InputDecoration(labelText: l10n.eventEndDay),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _trackId,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.trackTitle),
              items: [
                for (final t in widget.tracks)
                  DropdownMenuItem(value: t.id, child: Text(t.name)),
              ],
              onChanged: (v) => setState(() => _trackId = v ?? _trackId),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String?>(
              initialValue: linked?.id,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.pinLinkLabel),
              items: [
                DropdownMenuItem(value: null, child: Text(l10n.pinNoLink)),
                for (final e in entries)
                  DropdownMenuItem(
                    value: e.id,
                    child: Text(e.name, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (v) => setState(() {
                _id = v;
                _type = v == null
                    ? null
                    : entries.firstWhere((e) => e.id == v).kind.entityType;
              }),
            ),
            if (linked != null)
              TextButton.icon(
                icon: const Icon(Icons.open_in_new),
                label: Text(l10n.openCard),
                onPressed: () {
                  final route = entityTypeRoute(
                    _type!,
                    _id!,
                    widget.campaignId,
                  );
                  if (route == null) return;
                  final router = GoRouter.of(context);
                  Navigator.pop(context);
                  router.push(route);
                },
              ),
          ],
        ),
      ),
      actions: [
        if (widget.event != null)
          TextButton(
            onPressed: () => Navigator.pop(context, _EventEdit(delete: true)),
            child: Text(l10n.delete),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(l10n.save)),
      ],
    );
  }
}
