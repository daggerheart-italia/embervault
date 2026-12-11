import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/widgets/design_system.dart';
import '../../../shared/widgets/entity_peek.dart';
import '../../../core/constants/entity_types.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../attachments/data/attachment_providers.dart';
import '../../attachments/data/attachment_service.dart';
import '../../campaigns/presentation/active_campaign_controller.dart';
import '../../entity_links/data/entity_link_providers.dart';
import '../../entity_links/domain/entity_link.dart';
import '../../entity_links/presentation/entity_picker_dialog.dart';
import '../../entity_links/presentation/entity_type_display.dart';
import '../data/canvas_providers.dart';
import '../domain/canvas_history.dart';
import '../domain/canvas_node.dart';

/// Minimum canvas extent; it grows to fit the nodes (plus [_canvasPadding]).
const _minCanvasSize = Size(3000, 2000);
const _canvasPadding = 600.0;

/// Nodes within this distance of the viewport stay built, so a fast pan does
/// not reveal empty space before the next frame.
const _cullMargin = 300.0;
const _minNodeSize = Size(80, 60);

/// A freeform, pannable/zoomable corkboard for spatially arranging a
/// campaign's entities, sticky notes, images and groups.
///
/// Only nodes intersecting the viewport are built (ADR-014), entity-backed
/// nodes are connected from the `EntityLinks` graph, and edits are undoable for
/// the lifetime of the screen.
class StoryCanvasScreen extends ConsumerStatefulWidget {
  const StoryCanvasScreen({super.key, required this.campaignId});

  final String campaignId;

  @override
  ConsumerState<StoryCanvasScreen> createState() => _StoryCanvasScreenState();
}

class _StoryCanvasScreenState extends ConsumerState<StoryCanvasScreen> {
  /// In-progress drag/resize rectangles, keyed by node id — kept out of the
  /// database until the gesture ends so dragging doesn't write per frame.
  final Map<String, Offset> _dragOverrides = {};
  final Map<String, Size> _sizeOverrides = {};
  final _controller = TransformationController();
  final _history = CanvasHistory();
  Size _viewport = Size.zero;

  /// Nodes moving together with the dragged one (group members), with their
  /// start positions.
  Map<String, Offset> _dragStart = {};

  @override
  void initState() {
    super.initState();
    _history.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    _history.dispose();
    super.dispose();
  }

  Offset _pos(CanvasNode n) => _dragOverrides[n.id] ?? Offset(n.x, n.y);

  Size _size(CanvasNode n) {
    final o = _sizeOverrides[n.id];
    return o ?? Size(n.width, n.height);
  }

  Rect _rect(CanvasNode n) {
    final p = _pos(n);
    final s = _size(n);
    return Rect.fromLTWH(p.dx, p.dy, s.width, s.height > 0 ? s.height : 110);
  }

  Rect _visibleScene() {
    final inverse = Matrix4.tryInvert(_controller.value);
    if (inverse == null || _viewport.isEmpty) return Rect.largest;
    return MatrixUtils.transformRect(
      inverse,
      Offset.zero & _viewport,
    ).inflate(_cullMargin);
  }

  Rect _boundsOf(Iterable<CanvasNode> nodes) {
    Rect? r;
    for (final n in nodes) {
      r = r == null ? _rect(n) : r.expandToInclude(_rect(n));
    }
    return r ?? Offset.zero & _minCanvasSize;
  }

  void _fit(List<CanvasNode> nodes) {
    if (nodes.isEmpty || _viewport.isEmpty) return;
    final b = _boundsOf(nodes).inflate(40);
    final z = (_viewport.width / b.width)
        .clamp(0.0, _viewport.height / b.height)
        .clamp(0.2, 1.5);
    _controller.value = Matrix4.identity()
      ..translateByDouble(
        _viewport.width / 2 - b.center.dx * z,
        _viewport.height / 2 - b.center.dy * z,
        0,
        1,
      )
      ..scaleByDouble(z, z, 1, 1);
  }

  void _centerOn(Offset scene) {
    final z = _controller.value.getMaxScaleOnAxis();
    _controller.value = Matrix4.identity()
      ..translateByDouble(
        _viewport.width / 2 - scene.dx * z,
        _viewport.height / 2 - scene.dy * z,
        0,
        1,
      )
      ..scaleByDouble(z, z, 1, 1);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final nodesAsync = ref.watch(canvasNodesProvider(widget.campaignId));
    final linksAsync = ref.watch(
      allLinksForCampaignProvider(widget.campaignId),
    );
    final nodes = nodesAsync.value ?? const <CanvasNode>[];

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyZ, control: true):
            _history.undo,
        const SingleActivator(
          LogicalKeyboardKey.keyZ,
          control: true,
          shift: true,
        ): _history.redo,
        const SingleActivator(LogicalKeyboardKey.keyY, control: true):
            _history.redo,
      },
      child: Focus(
        autofocus: true,
        child: AppScaffold(
          fullBleed: true,
          appBar: AppBar(
            title: Text(l10n.storyCanvasTitle),
            actions: [
              IconButton(
                icon: const Icon(Icons.undo),
                tooltip: l10n.undoAction,
                onPressed: _history.canUndo ? _history.undo : null,
              ),
              IconButton(
                icon: const Icon(Icons.redo),
                tooltip: l10n.redoAction,
                onPressed: _history.canRedo ? _history.redo : null,
              ),
              IconButton(
                icon: const Icon(Icons.fit_screen_outlined),
                tooltip: l10n.fitViewAction,
                onPressed: () => _fit(nodes),
              ),
              IconButton(
                icon: const Icon(Icons.note_add_outlined),
                tooltip: l10n.addStickyNoteAction,
                onPressed: () => _addSticky(context),
              ),
              IconButton(
                icon: const Icon(Icons.add_photo_alternate_outlined),
                tooltip: l10n.addImageNodeAction,
                onPressed: () => _addImage(context),
              ),
              IconButton(
                icon: const Icon(Icons.crop_square),
                tooltip: l10n.addGroupAction,
                onPressed: () => _addGroup(context),
              ),
              IconButton(
                icon: const Icon(Icons.add_link),
                tooltip: l10n.addEntityToCanvasAction,
                onPressed: () => _addEntity(context),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: nodesAsync.when(
            loading: () => AppLoadingState(label: l10n.loadingEllipsis),
            error: (error, stackTrace) => Center(child: Text('$error')),
            data: (nodes) {
              if (nodes.isEmpty) {
                return AppEmptyState(
                  icon: Icons.dashboard_customize_outlined,
                  title: l10n.emptyCanvasHint,
                );
              }
              final links = linksAsync.value ?? const [];
              final extent = _boundsOf(nodes);
              final canvas = Size(
                extent.right + _canvasPadding > _minCanvasSize.width
                    ? extent.right + _canvasPadding
                    : _minCanvasSize.width,
                extent.bottom + _canvasPadding > _minCanvasSize.height
                    ? extent.bottom + _canvasPadding
                    : _minCanvasSize.height,
              );
              return LayoutBuilder(
                builder: (context, constraints) {
                  _viewport = constraints.biggest;
                  return Stack(
                    children: [
                      CanvasBackdrop(
                        child: InteractiveViewer(
                          transformationController: _controller,
                          constrained: false,
                          minScale: 0.1,
                          maxScale: 3,
                          boundaryMargin: const EdgeInsets.all(300),
                          child: SizedBox(
                            width: canvas.width,
                            height: canvas.height,
                            child: ListenableBuilder(
                              listenable: _controller,
                              builder: (context, _) =>
                                  _buildScene(context, nodes, links),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 12,
                        bottom: 12,
                        child: _Minimap(
                          nodes: nodes,
                          rectOf: _rect,
                          controller: _controller,
                          viewport: _viewport,
                          onTap: _centerOn,
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildScene(
    BuildContext context,
    List<CanvasNode> nodes,
    List<EntityLink> links,
  ) {
    final visible = _visibleScene();
    final shown = [
      for (final n in nodes)
        if (_rect(n).overlaps(visible)) n,
    ];
    // Groups are drawn first so they sit behind the cards they contain.
    final ordered = [
      ...shown.where((n) => n.kind == CanvasNodeKind.group),
      ...shown.where((n) => n.kind != CanvasNodeKind.group),
    ];
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _CanvasEdgesPainter(
              nodes: nodes,
              links: links,
              positionOf: _pos,
              color: AppPalette.of(context).border,
              visible: visible,
            ),
          ),
        ),
        for (final node in ordered) _buildNode(context, node),
      ],
    );
  }

  Widget _buildNode(BuildContext context, CanvasNode node) {
    final position = _pos(node);
    final size = _size(node);
    final isBox =
        node.kind == CanvasNodeKind.group || node.kind == CanvasNodeKind.image;
    final card = switch (node.kind) {
      CanvasNodeKind.sticky => _StickyCard(node: node, onRemove: _remove),
      CanvasNodeKind.entity => _EntityCard(node: node, onRemove: _remove),
      CanvasNodeKind.image => _ImageCard(node: node, onRemove: _remove),
      CanvasNodeKind.group => _GroupFrame(node: node, onRemove: _remove),
    };
    return Positioned(
      key: ValueKey(node.id),
      left: position.dx,
      top: position.dy,
      width: size.width,
      height: size.height > 0 ? size.height : null,
      child: GestureDetector(
        onPanStart: (_) => _startDrag(node),
        onPanUpdate: (details) => setState(() {
          for (final id in _dragStart.keys) {
            _dragOverrides[id] = _dragOverrides[id]! + details.delta;
          }
        }),
        onPanEnd: (_) => _endDrag(),
        onPanCancel: () => _endDrag(),
        child: isBox
            ? Stack(
                clipBehavior: Clip.none,
                fit: StackFit.expand,
                children: [
                  card,
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: _ResizeHandle(
                      onStart: () => _sizeOverrides[node.id] = size,
                      onDelta: (d) => setState(() {
                        final s = _sizeOverrides[node.id] ?? size;
                        _sizeOverrides[node.id] = Size(
                          (s.width + d.dx).clamp(
                            _minNodeSize.width,
                            double.infinity,
                          ),
                          (s.height + d.dy).clamp(
                            _minNodeSize.height,
                            double.infinity,
                          ),
                        );
                      }),
                      onEnd: () => _endResize(node),
                    ),
                  ),
                ],
              )
            : card,
      ),
    );
  }

  /// Starts a drag. Dragging a group also drags the cards whose center lies in
  /// it; membership is geometric, there is no parent column (ADR-014).
  void _startDrag(CanvasNode node) {
    final nodes = ref.read(canvasNodesProvider(widget.campaignId)).value ?? [];
    final moving = <CanvasNode>[node];
    if (node.kind == CanvasNodeKind.group) {
      final frame = _rect(node);
      moving.addAll(
        nodes.where(
          (n) =>
              n.id != node.id &&
              n.kind != CanvasNodeKind.group &&
              frame.contains(_rect(n).center),
        ),
      );
    }
    _dragStart = {for (final n in moving) n.id: Offset(n.x, n.y)};
    for (final n in moving) {
      _dragOverrides[n.id] = Offset(n.x, n.y);
    }
  }

  Future<void> _endDrag() async {
    final before = _dragStart;
    if (before.isEmpty) return;
    final after = {for (final id in before.keys) id: _dragOverrides[id]!};
    _dragStart = {};
    final repo = ref.read(canvasRepositoryProvider);
    if (!after.entries.any((e) => e.value != before[e.key])) {
      _dragOverrides.removeWhere((k, _) => before.containsKey(k));
      return;
    }
    // Overrides are cleared only after the write lands, so the cards do not
    // jump back for the frame between the gesture end and the stream update.
    await repo.moveMany(after);
    if (!mounted) return;
    setState(() => _dragOverrides.removeWhere((k, _) => before.containsKey(k)));
    _history.push(
      CanvasCommand(
        undo: () => repo.moveMany(before),
        redo: () => repo.moveMany(after),
      ),
    );
  }

  Future<void> _endResize(CanvasNode node) async {
    final after = _sizeOverrides[node.id];
    if (after == null) return;
    final before = Size(node.width, node.height);
    final repo = ref.read(canvasRepositoryProvider);
    await repo.updateSize(node.id, after.width, after.height);
    if (!mounted) return;
    setState(() => _sizeOverrides.remove(node.id));
    _history.push(
      CanvasCommand(
        undo: () => repo.updateSize(node.id, before.width, before.height),
        redo: () => repo.updateSize(node.id, after.width, after.height),
      ),
    );
  }

  Future<void> _remove(CanvasNode node) async {
    final repo = ref.read(canvasRepositoryProvider);
    await repo.removeNode(node.id);
    // An image's attachment is left in place so undo can bring it back; the
    // orphan sweep at the next launch removes it if the node stays deleted.
    _history.push(
      CanvasCommand(
        undo: () => repo.restore(node),
        redo: () => repo.removeNode(node.id),
      ),
    );
  }

  /// Records an add so it can be undone (remove) and redone (restore).
  void _pushAdded(CanvasNode node) {
    final repo = ref.read(canvasRepositoryProvider);
    _history.push(
      CanvasCommand(
        undo: () => repo.removeNode(node.id),
        redo: () => repo.restore(node),
      ),
    );
  }

  /// New nodes land near the canvas's origin, staggered so they don't stack
  /// exactly on top of each other.
  Offset _nextPlacement() {
    final count =
        ref.read(canvasNodesProvider(widget.campaignId)).value?.length ?? 0;
    return Offset(60 + (count % 5) * 180, 60 + (count ~/ 5) * 90);
  }

  Future<void> _addSticky(BuildContext context) async {
    final position = _nextPlacement();
    final node = await ref
        .read(canvasRepositoryProvider)
        .addStickyNode(
          campaignId: widget.campaignId,
          x: position.dx,
          y: position.dy,
        );
    _pushAdded(node);
  }

  Future<void> _addGroup(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final position = _nextPlacement();
    final node = await ref
        .read(canvasRepositoryProvider)
        .addGroupNode(
          campaignId: widget.campaignId,
          x: position.dx,
          y: position.dy,
          title: l10n.groupDefaultTitle,
        );
    _pushAdded(node);
  }

  Future<void> _addImage(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final service = await ref.read(attachmentServiceProvider.future);
    final picked = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: attachmentExtensions.toList(),
    );
    final path = picked.isEmpty ? null : picked.first.path;
    if (path == null) return;
    final repo = ref.read(canvasRepositoryProvider);
    final position = _nextPlacement();
    final node = await repo.addImageNode(
      campaignId: widget.campaignId,
      x: position.dx,
      y: position.dy,
    );
    try {
      await service.put(
        campaignId: widget.campaignId,
        ownerType: EntityTypes.canvasNode,
        ownerId: node.id,
        role: 'image',
        extension: path.split('.').last.toLowerCase(),
        bytes: await File(path).readAsBytes(),
      );
      _pushAdded(node);
    } on InvalidAttachmentException {
      await repo.removeNode(node.id);
      messenger.showSnackBar(SnackBar(content: Text(l10n.attachmentInvalid)));
    }
  }

  Future<void> _addEntity(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final position = _nextPlacement();
    await showEntityPickerDialog(
      context,
      campaignId: widget.campaignId,
      title: l10n.addEntityToCanvasAction,
      onSelected: (ref, result) async {
        final node = await ref
            .read(canvasRepositoryProvider)
            .addEntityNode(
              campaignId: widget.campaignId,
              entityType: entityTypeOfSearchResult(result.type),
              entityId: result.id,
              x: position.dx,
              y: position.dy,
            );
        _pushAdded(node);
      },
    );
  }
}

class _ResizeHandle extends StatelessWidget {
  const _ResizeHandle({
    required this.onStart,
    required this.onDelta,
    required this.onEnd,
  });

  final VoidCallback onStart;
  final ValueChanged<Offset> onDelta;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanStart: (_) => onStart(),
      onPanUpdate: (d) => onDelta(d.delta),
      onPanEnd: (_) => onEnd(),
      onPanCancel: onEnd,
      child: MouseRegion(
        cursor: SystemMouseCursors.resizeDownRight,
        child: SizedBox(
          width: 24,
          height: 24,
          child: Icon(
            Icons.open_in_full,
            size: 14,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _StickyCard extends ConsumerWidget {
  const _StickyCard({required this.node, required this.onRemove});

  final CanvasNode node;
  final ValueChanged<CanvasNode> onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return AppCard(
      color: theme.colorScheme.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.topRight,
              child: IconButton(
                icon: const Icon(Icons.close, size: 16),
                tooltip: l10n.removeFromCanvasAction,
                visualDensity: VisualDensity.compact,
                onPressed: () => onRemove(node),
              ),
            ),
            TextFormField(
              initialValue: node.stickyText,
              maxLines: null,
              style: theme.textTheme.bodySmall,
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                hintText: l10n.stickyNoteHint,
              ),
              onChanged: (value) => ref
                  .read(canvasRepositoryProvider)
                  .updateStickyText(node.id, value),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImageCard extends ConsumerWidget {
  const _ImageCard({required this.node, required this.onRemove});

  final CanvasNode node;
  final ValueChanged<CanvasNode> onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final row = ref
        .watch(
          attachmentProvider((
            ownerType: EntityTypes.canvasNode,
            ownerId: node.id,
            role: 'image',
          )),
        )
        .value;
    final service = ref.watch(attachmentServiceProvider).value;
    return AppCard(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.panel),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (row != null && service != null)
              Image.file(
                service.fileOf(row),
                key: ValueKey(row.id),
                fit: BoxFit.cover,
                cacheWidth: 800,
                errorBuilder: (_, _, _) => const Icon(Icons.broken_image),
              )
            else
              const Center(child: Icon(Icons.image_outlined)),
            Positioned(
              top: 0,
              right: 0,
              child: IconButton(
                icon: const Icon(Icons.close, size: 16),
                tooltip: l10n.removeFromCanvasAction,
                visualDensity: VisualDensity.compact,
                onPressed: () => onRemove(node),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupFrame extends ConsumerWidget {
  const _GroupFrame({required this.node, required this.onRemove});

  final CanvasNode node;
  final ValueChanged<CanvasNode> onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final palette = AppPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.ember.withValues(alpha: 0.06),
        border: Border.all(color: palette.border, width: 1.5),
        borderRadius: BorderRadius.circular(AppRadii.panel),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 4, 0),
        child: Align(
          alignment: Alignment.topLeft,
          child: Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: node.title,
                  style: Theme.of(context).textTheme.titleSmall,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    hintText: l10n.groupDefaultTitle,
                  ),
                  onChanged: (v) => ref
                      .read(canvasRepositoryProvider)
                      .updateTitle(node.id, v),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 16),
                tooltip: l10n.removeFromCanvasAction,
                visualDensity: VisualDensity.compact,
                onPressed: () => onRemove(node),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EntityCard extends ConsumerWidget {
  const _EntityCard({required this.node, required this.onRemove});

  final CanvasNode node;
  final ValueChanged<CanvasNode> onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final lookup = ref
        .watch(entityLookupProvider((node.entityType!, node.entityId!)))
        .value;
    final theme = Theme.of(context);

    return EntityPeek(
      type: node.entityType!,
      id: node.entityId!,
      child: AppCard(
        child: InkWell(
          onTap: () => _open(context, ref),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      entityTypeIcon(node.entityType!),
                      color: entityTypeColor(context, node.entityType!),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close, size: 16),
                      tooltip: l10n.removeFromCanvasAction,
                      visualDensity: VisualDensity.compact,
                      onPressed: () => onRemove(node),
                    ),
                  ],
                ),
                Tooltip(
                  message: lookup?.name ?? l10n.loadingEllipsis,
                  child: Text(
                    lookup?.name ?? l10n.loadingEllipsis,
                    style: theme.textTheme.titleSmall,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final lookup = await ref
        .read(entityLookupRepositoryProvider)
        .lookup(node.entityType!, node.entityId!);
    final route = entityTypeRoute(
      node.entityType!,
      node.entityId!,
      lookup?.campaignId,
    );
    if (route == null || !context.mounted) return;
    if (lookup?.campaignId != null) {
      ref
          .read(activeCampaignControllerProvider.notifier)
          .setActive(lookup!.campaignId!);
    }
    context.push(route);
  }
}

class _CanvasEdgesPainter extends CustomPainter {
  _CanvasEdgesPainter({
    required this.nodes,
    required this.links,
    required this.positionOf,
    required this.color,
    required this.visible,
  });

  final List<CanvasNode> nodes;
  final List<EntityLink> links;
  final Offset Function(CanvasNode) positionOf;
  final Color color;
  final Rect visible;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;

    final byRef = <EntityRef, CanvasNode>{
      for (final node in nodes)
        if (node.kind == CanvasNodeKind.entity)
          EntityRef(node.entityType!, node.entityId!): node,
    };

    Offset centerOf(CanvasNode node) =>
        positionOf(node) + Offset(node.width / 2, 24);

    for (final link in links) {
      final source = byRef[EntityRef(link.sourceType, link.sourceId)];
      final target = byRef[EntityRef(link.targetType, link.targetId)];
      if (source == null || target == null) continue;
      final a = centerOf(source);
      final b = centerOf(target);
      // Skip segments whose bounding box misses the viewport.
      if (!Rect.fromPoints(a, b).overlaps(visible)) continue;
      canvas.drawLine(a, b, paint);
    }
  }

  // Positions change during drags without a new list instance, so repaint
  // whenever the widget is rebuilt (it only rebuilds on pan/zoom or edits).
  @override
  bool shouldRepaint(_CanvasEdgesPainter oldDelegate) => true;
}

/// Overview of every node with the current viewport outlined. Tapping centers
/// the main view there. One painter, so it stays cheap at hundreds of nodes.
class _Minimap extends StatelessWidget {
  const _Minimap({
    required this.nodes,
    required this.rectOf,
    required this.controller,
    required this.viewport,
    required this.onTap,
  });

  static const _size = Size(180, 120);

  final List<CanvasNode> nodes;
  final Rect Function(CanvasNode) rectOf;
  final TransformationController controller;
  final Size viewport;
  final ValueChanged<Offset> onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: 0.85),
        border: Border.all(color: palette.border),
        borderRadius: BorderRadius.circular(AppRadii.panel),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.panel),
        child: SizedBox.fromSize(
          size: _size,
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              final world = _world();
              final scale = _scaleFor(world);
              return GestureDetector(
                onTapDown: (d) => onTap(
                  world.topLeft +
                      (d.localPosition - _offsetFor(world, scale)) / scale,
                ),
                onPanUpdate: (d) => onTap(
                  world.topLeft +
                      (d.localPosition - _offsetFor(world, scale)) / scale,
                ),
                child: CustomPaint(
                  painter: _MinimapPainter(
                    rects: [for (final n in nodes) rectOf(n)],
                    world: world,
                    view: _viewRect(),
                    nodeColor: palette.border,
                    viewColor: palette.ember,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Rect _viewRect() {
    final inverse = Matrix4.tryInvert(controller.value);
    if (inverse == null || viewport.isEmpty) return Rect.zero;
    return MatrixUtils.transformRect(inverse, Offset.zero & viewport);
  }

  // The minimap shows all nodes and the viewport, whichever is larger.
  Rect _world() {
    var r = _viewRect();
    for (final n in nodes) {
      r = r.expandToInclude(rectOf(n));
    }
    return r.inflate(40);
  }

  double _scaleFor(Rect world) {
    final sx = _size.width / world.width;
    final sy = _size.height / world.height;
    return sx < sy ? sx : sy;
  }

  Offset _offsetFor(Rect world, double scale) => Offset(
    (_size.width - world.width * scale) / 2,
    (_size.height - world.height * scale) / 2,
  );
}

class _MinimapPainter extends CustomPainter {
  _MinimapPainter({
    required this.rects,
    required this.world,
    required this.view,
    required this.nodeColor,
    required this.viewColor,
  });

  final List<Rect> rects;
  final Rect world, view;
  final Color nodeColor, viewColor;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / world.width;
    final sy = size.height / world.height;
    final scale = sx < sy ? sx : sy;
    final offset = Offset(
      (size.width - world.width * scale) / 2,
      (size.height - world.height * scale) / 2,
    );
    Rect map(Rect r) => Rect.fromLTWH(
      offset.dx + (r.left - world.left) * scale,
      offset.dy + (r.top - world.top) * scale,
      r.width * scale,
      r.height * scale,
    );
    final fill = Paint()..color = nodeColor;
    for (final r in rects) {
      canvas.drawRect(map(r), fill);
    }
    canvas.drawRect(
      map(view),
      Paint()
        ..color = viewColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_MinimapPainter old) => true;
}
