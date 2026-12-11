import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../data/db/app_database.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/design_system.dart';
import '../../../shared/widgets/entity_peek.dart';
import '../../attachments/data/attachment_providers.dart';
import '../../entity_links/presentation/entity_type_display.dart';
import '../../world/data/world_providers.dart';
import '../../world/domain/world_entry.dart';
import '../data/map_providers.dart';
import '../domain/map_clusters.dart';

const mapPinIcons = <String, IconData>{
  'place': Icons.place,
  'flag': Icons.flag,
  'castle': Icons.castle,
  'home': Icons.home,
  'warning': Icons.warning_amber,
  'star': Icons.star,
};

/// (fill, foreground) per stored pin color index; see `MapPins.color`.
List<(Color, Color)> mapPinColors(AppPalette p) => [
  (p.ember, p.onEmber),
  (p.fear, p.onFear),
  (p.arcane, p.background),
  (p.hope, p.background),
  (p.border, p.background),
];

const _contentWidth = 1000.0;
const _pinRadius = 14.0; // screen px, independent of zoom

final _imageSizeProvider = FutureProvider.autoDispose
    .family<Size?, AttachmentRow>((ref, row) async {
      final service = await ref.watch(attachmentServiceProvider.future);
      final bytes = await service.readBytes(row);
      if (bytes == null) return null;
      final codec = await ui.instantiateImageCodec(bytes);
      final image = (await codec.getNextFrame()).image;
      return Size(image.width.toDouble(), image.height.toDouble());
    });

class MapViewScreen extends ConsumerStatefulWidget {
  const MapViewScreen({
    super.key,
    required this.campaignId,
    required this.mapId,
  });
  final String campaignId, mapId;

  @override
  ConsumerState<MapViewScreen> createState() => _MapViewScreenState();
}

class _MapViewScreenState extends ConsumerState<MapViewScreen> {
  final _controller = TransformationController();
  Size _viewport = Size.zero;

  double get _zoom => _controller.value.getMaxScaleOnAxis();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _focus(Offset content, double zoom) {
    final z = zoom.clamp(0.5, 8.0);
    _controller.value = Matrix4.identity()
      ..translateByDouble(
        _viewport.width / 2 - content.dx * z,
        _viewport.height / 2 - content.dy * z,
        0,
        1,
      )
      ..scaleByDouble(z, z, 1, 1);
  }

  List<PinCluster<MapPinRow>> _clusters(List<MapPinRow> pins, Size content) =>
      clusterPins(
        pins,
        (p) => Offset(p.x * content.width, p.y * content.height),
        _pinRadius * 2.4 / _zoom,
      );

  PinCluster<MapPinRow>? _hit(Offset at, List<MapPinRow> pins, Size content) {
    PinCluster<MapPinRow>? best;
    var bestD = _pinRadius / _zoom * 1.4;
    for (final c in _clusters(pins, content)) {
      final d = (c.center - at).distance;
      if (d <= bestD) {
        best = c;
        bestD = d;
      }
    }
    return best;
  }

  void _onTap(Offset at, List<MapPinRow> pins, Size content) {
    final hit = _hit(at, pins, content);
    if (hit == null) return;
    if (hit.items.length > 1) {
      _focus(hit.center, _zoom * 2.2);
    } else {
      _editPin(hit.items.single);
    }
  }

  Future<void> _addPin(Offset at, Size content) async {
    if (at.dx < 0 ||
        at.dy < 0 ||
        at.dx > content.width ||
        at.dy > content.height) {
      return;
    }
    final pin = await ref
        .read(mapRepositoryProvider)
        .addPin(
          widget.mapId,
          x: at.dx / content.width,
          y: at.dy / content.height,
        );
    if (mounted) await _editPin(pin, isNew: true);
  }

  Future<void> _editPin(MapPinRow pin, {bool isNew = false}) async {
    final repo = ref.read(mapRepositoryProvider);
    final result = await showDialog<_PinEdit>(
      context: context,
      builder: (_) => _PinDialog(pin: pin, campaignId: widget.campaignId),
    );
    if (result == null) {
      if (isNew) await repo.deletePin(pin.id); // cancelled right after creation
    } else if (result.delete) {
      await repo.deletePin(pin.id);
    } else {
      await repo.updatePin(
        pin.id,
        label: result.label,
        icon: result.icon,
        color: result.color,
        targetType: Value(result.targetType),
        targetId: Value(result.targetId),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final map = ref.watch(mapProvider(widget.mapId)).value;
    final base = ref
        .watch(
          attachmentProvider((
            ownerType: 'map',
            ownerId: widget.mapId,
            role: 'base',
          )),
        )
        .value;
    final service = ref.watch(attachmentServiceProvider).value;
    final pins = ref.watch(mapPinsProvider(widget.mapId)).value ?? const [];
    final size = base == null
        ? null
        : ref.watch(_imageSizeProvider(base)).value;
    final content = size == null
        ? null
        : Size(_contentWidth, _contentWidth * size.height / size.width);

    return AppScaffold(
      appBar: AppBar(
        title: Text(map?.name ?? ''),
        actions: [
          IconButton(
            icon: const Icon(Icons.list),
            tooltip: l10n.mapPinsCount(pins.length),
            onPressed: content == null
                ? null
                : () => _showPinList(pins, content),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: base == null || service == null || content == null
          ? AppLoadingState(label: l10n.loadingEllipsis)
          : LayoutBuilder(
              builder: (context, constraints) {
                _viewport = constraints.biggest;
                return Stack(
                  children: [
                    InteractiveViewer(
                      transformationController: _controller,
                      constrained: false,
                      minScale: 0.2,
                      maxScale: 8,
                      boundaryMargin: const EdgeInsets.all(200),
                      child: GestureDetector(
                        onTapUp: (d) => _onTap(d.localPosition, pins, content),
                        onLongPressStart: (d) =>
                            _addPin(d.localPosition, content),
                        onSecondaryTapUp: (d) =>
                            _addPin(d.localPosition, content),
                        child: SizedBox.fromSize(
                          size: content,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.file(
                                service.fileOf(base),
                                fit: BoxFit.fill,
                              ),
                              RepaintBoundary(
                                child: _PinLayer(
                                  pins: pins,
                                  content: content,
                                  controller: _controller,
                                  clusters: _clusters,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 12,
                      bottom: 12,
                      child: Chip(label: Text(l10n.mapHint)),
                    ),
                  ],
                );
              },
            ),
    );
  }

  void _showPinList(List<MapPinRow> pins, Size content) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => ListView(
        children: [
          for (final p in pins)
            ListTile(
              leading: Icon(
                mapPinIcons[p.icon] ?? Icons.place,
                color: mapPinColors(
                  AppPalette.of(context),
                )[p.color % mapPinColors(AppPalette.of(context)).length].$1,
              ),
              title: Text(p.label.isEmpty ? l10n.pinLabelTitle : p.label),
              onTap: () {
                Navigator.pop(context);
                _focus(Offset(p.x * content.width, p.y * content.height), 3);
              },
            ),
        ],
      ),
    );
  }
}

typedef _Clusterer =
    List<PinCluster<MapPinRow>> Function(List<MapPinRow>, Size);

class _PinLayer extends StatefulWidget {
  const _PinLayer({
    required this.pins,
    required this.content,
    required this.controller,
    required this.clusters,
  });
  final List<MapPinRow> pins;
  final Size content;
  final TransformationController controller;
  final _Clusterer clusters;

  @override
  State<_PinLayer> createState() => _PinLayerState();
}

class _PinLayerState extends State<_PinLayer> {
  // Glyph/label layouts are zoom-independent (the painter scales the canvas),
  // so they are laid out once, not per frame.
  final _glyphs = <String, TextPainter>{};

  @override
  void dispose() {
    for (final t in _glyphs.values) {
      t.dispose();
    }
    super.dispose();
  }

  TextPainter _text(String key, String text, TextStyle style) =>
      _glyphs.putIfAbsent(
        key,
        () => TextPainter(
          text: TextSpan(text: text, style: style),
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: 160),
      );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = AppPalette.of(context);
    return CustomPaint(
      size: widget.content,
      painter: _PinPainter(
        widget.pins,
        widget.content,
        widget.controller,
        widget.clusters,
        _text,
        scheme.surface,
        scheme.onSurface,
        palette,
      ),
    );
  }
}

class _PinPainter extends CustomPainter {
  _PinPainter(
    this.pins,
    this.content,
    this.controller,
    this.clusters,
    this.text,
    this.surface,
    this.onSurface,
    this.palette,
  ) : super(repaint: controller);

  final List<MapPinRow> pins;
  final Size content;
  final TransformationController controller;
  final _Clusterer clusters;
  final TextPainter Function(String, String, TextStyle) text;
  final Color surface, onSurface;
  final AppPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final zoom = controller.value.getMaxScaleOnAxis();
    final paint = Paint();
    final colors = mapPinColors(palette);
    for (final c in clusters(pins, content)) {
      canvas
        ..save()
        ..translate(c.center.dx, c.center.dy)
        ..scale(1 / zoom); // from here on, units are screen pixels
      if (c.items.length > 1) {
        paint.color = palette.text;
        canvas.drawCircle(Offset.zero, _pinRadius, paint);
        final t = text(
          'n${c.items.length}-${palette.background.toARGB32()}',
          '${c.items.length}',
          TextStyle(
            color: palette.background,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        );
        t.paint(canvas, Offset(-t.width / 2, -t.height / 2));
      } else {
        final p = c.items.single;
        final (fill, fore) = colors[p.color % colors.length];
        paint.color = fill;
        canvas.drawCircle(Offset.zero, _pinRadius, paint);
        final icon = mapPinIcons[p.icon] ?? Icons.place;
        final g = text(
          'i${icon.codePoint}-${fore.toARGB32()}',
          String.fromCharCode(icon.codePoint),
          TextStyle(
            fontFamily: icon.fontFamily,
            package: icon.fontPackage,
            color: fore,
            fontSize: 18,
          ),
        );
        g.paint(canvas, Offset(-g.width / 2, -g.height / 2));
        if (p.label.isNotEmpty) {
          final l = text(
            'l${p.label}',
            p.label,
            TextStyle(
              color: onSurface,
              fontSize: 12,
              backgroundColor: surface.withValues(alpha: 0.75),
            ),
          );
          l.paint(canvas, Offset(-l.width / 2, _pinRadius + 2));
        }
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_PinPainter old) =>
      old.pins != pins ||
      old.surface != surface ||
      old.onSurface != onSurface ||
      old.palette != palette;
}

class _PinEdit {
  _PinEdit({
    this.delete = false,
    this.label = '',
    this.icon = 'place',
    this.color = 0,
    this.targetType,
    this.targetId,
  });
  final bool delete;
  final String label, icon;
  final int color;
  final String? targetType, targetId;
}

class _PinDialog extends ConsumerStatefulWidget {
  const _PinDialog({required this.pin, required this.campaignId});
  final MapPinRow pin;
  final String campaignId;

  @override
  ConsumerState<_PinDialog> createState() => _PinDialogState();
}

class _PinDialogState extends ConsumerState<_PinDialog> {
  late final _label = TextEditingController(text: widget.pin.label);
  late String _icon = widget.pin.icon;
  late int _color = widget.pin.color;
  late String? _type = widget.pin.targetType;
  late String? _id = widget.pin.targetId;

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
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
      title: Text(l10n.pinLabelTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _label,
              autofocus: true,
              decoration: InputDecoration(labelText: l10n.pinLabel),
            ),
            const SizedBox(height: 12),
            Text(l10n.pinIcon),
            Wrap(
              spacing: 4,
              children: [
                for (final e in mapPinIcons.entries)
                  IconButton(
                    isSelected: _icon == e.key,
                    icon: Icon(e.value),
                    onPressed: () => setState(() => _icon = e.key),
                  ),
              ],
            ),
            Text(l10n.pinColor),
            Wrap(
              spacing: 8,
              children: [
                for (final (i, c) in mapPinColors(
                  AppPalette.of(context),
                ).indexed)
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
            const SizedBox(height: 12),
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
              EntityPeek(
                type: _type,
                id: _id,
                child: TextButton.icon(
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
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, _PinEdit(delete: true)),
          child: Text(l10n.delete),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(
            context,
            _PinEdit(
              label: _label.text.trim(),
              icon: _icon,
              color: _color,
              targetType: _type,
              targetId: _id,
            ),
          ),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
