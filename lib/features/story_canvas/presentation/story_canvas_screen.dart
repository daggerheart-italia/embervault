import 'dart:async';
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
import '../../encounter_board/data/encounter_board_providers.dart';
import '../../encounter_board/domain/encounter_board.dart';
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

/// Below this zoom, cards can drop controls that are unusable at that size.
const canvasFarScale = 0.5;

/// Tells cards whether the canvas is zoomed out. Dependents rebuild only when
/// the value flips, not on every zoom tick.
class CanvasZoomFar extends InheritedWidget {
  const CanvasZoomFar({super.key, required this.far, required super.child});
  final bool far;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CanvasZoomFar>()?.far ?? false;

  @override
  bool updateShouldNotify(CanvasZoomFar oldWidget) => far != oldWidget.far;
}

typedef CanvasEntityBuilder =
    Widget? Function(
      BuildContext context,
      CanvasNode node,
      Widget dragHandle,
      Future<void> Function() removePlacement,
    );

/// A freeform, pannable/zoomable corkboard for spatially arranging a
/// campaign's entities, sticky notes, images and groups.
///
/// Only nodes intersecting the viewport are built (ADR-014), entity-backed
/// nodes are connected from the `EntityLinks` graph, and edits are undoable for
/// the lifetime of the screen.
class StoryCanvasScreen extends ConsumerStatefulWidget {
  const StoryCanvasScreen({
    super.key,
    required this.campaignId,
    this.boardId,
    this.title,
    this.embedded = false,
    this.extraActions = const [],
    this.entityBuilder,
    this.focusEntityId,
  });

  final String campaignId;
  final String? boardId, title, focusEntityId;
  final bool embedded;
  final List<Widget> extraActions;
  final CanvasEntityBuilder? entityBuilder;

  @override
  ConsumerState<StoryCanvasScreen> createState() => _StoryCanvasScreenState();
}

class _StoryCanvasScreenState extends ConsumerState<StoryCanvasScreen> {
  /// In-progress drag/resize rectangles, keyed by node id — kept out of the
  /// database until the gesture ends so dragging doesn't write per frame.
  final Map<String, Offset> _dragOverrides = {};
  final Map<String, Size> _sizeOverrides = {};
  final _controller = TransformationController();
  var _history = CanvasHistory();
  Size _viewport = Size.zero;
  Offset _sceneShift = Offset.zero;
  BoardViewport? _pendingCamera;
  bool _cameraApplied = false, _cameraScheduled = false, _focusApplied = false;
  final _cardCache = <String, (CanvasNode, Widget)>{};
  ThemeData? _cacheTheme;
  Locale? _cacheLocale;
  TextScaler? _cacheTextScale;
  int _cameraRequest = 0;

  AsyncValue<List<CanvasNode>> get _nodes => widget.boardId == null
      ? ref.read(canvasNodesProvider(widget.campaignId))
      : ref.read(boardCanvasNodesProvider(widget.boardId!));

  bool get _boardMode => widget.boardId != null;

  /// Nodes moving together with the dragged one (group members), with their
  /// start positions.
  Map<String, Offset> _dragStart = {};
  Offset? _lastDragGlobal;

  @override
  void initState() {
    super.initState();
    _history.addListener(_historyChanged);
    _loadCamera();
  }

  void _historyChanged() {
    if (mounted) setState(() {});
  }

  void _loadCamera() {
    final request = ++_cameraRequest;
    if (_boardMode) {
      _sceneShift = const Offset(50000, 50000);
      final repository = ref.read(encounterBoardRepositoryProvider);
      unawaited(
        repository.getById(widget.boardId!).then((board) {
          if (!mounted || request != _cameraRequest) return;
          setState(
            () => _pendingCamera = board?.viewport ?? const BoardViewport(),
          );
        }),
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context);
    final scale = MediaQuery.textScalerOf(context);
    if (_cacheTheme != theme ||
        _cacheLocale != locale ||
        _cacheTextScale != scale) {
      _cardCache.clear();
      _cacheTheme = theme;
      _cacheLocale = locale;
      _cacheTextScale = scale;
    }
  }

  @override
  void didUpdateWidget(StoryCanvasScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.boardId != widget.boardId ||
        oldWidget.campaignId != widget.campaignId) {
      _history.removeListener(_historyChanged);
      _history.dispose();
      _history = CanvasHistory()..addListener(_historyChanged);
      _cardCache.clear();
      _dragOverrides.clear();
      _sizeOverrides.clear();
      _dragStart = {};
      _pendingCamera = null;
      _cameraApplied = false;
      _cameraScheduled = false;
      _focusApplied = false;
      _sceneShift = Offset.zero;
      _controller.value = Matrix4.identity();
      _loadCamera();
    } else {
      if (oldWidget.entityBuilder != widget.entityBuilder) _cardCache.clear();
      if (oldWidget.focusEntityId != widget.focusEntityId) {
        _focusApplied = false;
      }
    }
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
    if (o != null) return o;
    if (_boardMode && n.kind == CanvasNodeKind.entity) {
      return Size(
        n.width.clamp(320, boardDimensionLimit),
        n.collapsed ? 230 : (n.height > 0 ? n.height : 620),
      );
    }
    return Size(n.width, n.height);
  }

  Rect _rect(CanvasNode n) {
    final p = _pos(n);
    final s = _size(n);
    return Rect.fromLTWH(p.dx, p.dy, s.width, s.height > 0 ? s.height : 110);
  }

  /// Visible zoom. Not getMaxScaleOnAxis: our matrices keep z at 1, so it
  /// would report 1 for any zoom below 1.
  double get _zoom => _controller.value.entry(0, 0).abs();

  Rect _visibleScene() {
    final inverse = Matrix4.tryInvert(_controller.value);
    if (inverse == null || _viewport.isEmpty) return Rect.largest;
    return MatrixUtils.transformRect(
      inverse,
      Offset.zero & _viewport,
    ).shift(-_sceneShift).inflate(_cullMargin);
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
        _viewport.width / 2 - (b.center.dx + _sceneShift.dx) * z,
        _viewport.height / 2 - (b.center.dy + _sceneShift.dy) * z,
        0,
        1,
      )
      ..scaleByDouble(z, z, 1, 1);
    _saveCamera();
  }

  void _centerOn(Offset scene) {
    final z = _zoom;
    _controller.value = Matrix4.identity()
      ..translateByDouble(
        _viewport.width / 2 - (scene.dx + _sceneShift.dx) * z,
        _viewport.height / 2 - (scene.dy + _sceneShift.dy) * z,
        0,
        1,
      )
      ..scaleByDouble(z, z, 1, 1);
    _saveCamera();
  }

  BoardViewport _camera() {
    final center =
        _controller.toScene(_viewport.center(Offset.zero)) - _sceneShift;
    return BoardViewport(
      x: center.dx,
      y: center.dy,
      scale: _zoom.clamp(0.1, 3),
    );
  }

  void _saveCamera() {
    if (!mounted || !_boardMode || _viewport.isEmpty || !_cameraApplied) return;
    final camera = _camera();
    if (!camera.valid) return;
    // Rebase before large coordinates reach the rasterizer. The visible world
    // center stays unchanged; only the finite render surface's origin moves.
    final sceneCenter = _controller.toScene(_viewport.center(Offset.zero));
    if ((sceneCenter - const Offset(50000, 50000)).distance > 20000) {
      setState(() {
        _sceneShift = Offset(50000 - camera.x, 50000 - camera.y);
        _controller.value = Matrix4.identity()
          ..translateByDouble(
            _viewport.width / 2 - 50000 * camera.scale,
            _viewport.height / 2 - 50000 * camera.scale,
            0,
            1,
          )
          ..scaleByDouble(camera.scale, camera.scale, 1, 1);
      });
    }
    unawaited(
      _run(
        () => ref
            .read(encounterBoardRepositoryProvider)
            .saveViewport(widget.boardId!, camera),
      ),
    );
  }

  void _restoreCamera(List<CanvasNode> nodes) {
    if (!_boardMode || _viewport.isEmpty || _cameraScheduled) return;
    if (!_cameraApplied && _pendingCamera != null) {
      _cameraScheduled = true;
      final request = _cameraRequest;
      final camera = _pendingCamera!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || request != _cameraRequest) return;
        _cameraScheduled = false;
        _sceneShift = Offset(50000 - camera.x, 50000 - camera.y);
        _controller.value = Matrix4.identity()
          ..translateByDouble(
            _viewport.width / 2 - 50000 * camera.scale,
            _viewport.height / 2 - 50000 * camera.scale,
            0,
            1,
          )
          ..scaleByDouble(camera.scale, camera.scale, 1, 1);
        setState(() => _cameraApplied = true);
      });
    } else if (_cameraApplied &&
        !_focusApplied &&
        widget.focusEntityId != null) {
      final targets = nodes.where(
        (node) => node.entityId == widget.focusEntityId,
      );
      if (targets.isNotEmpty) {
        _focusApplied = true;
        final request = _cameraRequest;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && request == _cameraRequest) {
            _centerOn(_rect(targets.first).center);
          }
        });
      }
    }
  }

  Future<void> _run(Future<void> Function() operation) async {
    try {
      await operation();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.encounterBoardActionFailed,
            ),
          ),
        );
      }
    }
  }

  Future<void> _arrange(List<CanvasNode> nodes) async {
    final movable = nodes
        .where((node) => !node.locked && node.kind != CanvasNodeKind.group)
        .toList();
    if (movable.isEmpty) return;
    final before = {
      for (final node in movable) node.id: Offset(node.x, node.y),
    };
    final columns = (_viewport.width / 400).floor().clamp(1, 4);
    final center = _boardMode ? _camera() : const BoardViewport(x: 400, y: 300);
    final after = {
      for (var index = 0; index < movable.length; index++)
        movable[index].id: Offset(
          center.x - 350 + (index % columns) * 400,
          center.y - 220 + (index ~/ columns) * 660,
        ),
    };
    final repo = ref.read(canvasRepositoryProvider);
    final request = _cameraRequest;
    await repo.moveMany(after);
    if (!mounted || request != _cameraRequest) return;
    _history.push(
      CanvasCommand(
        undo: () => repo.moveMany(before),
        redo: () => repo.moveMany(after),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final nodesAsync = widget.boardId == null
        ? ref.watch(canvasNodesProvider(widget.campaignId))
        : ref.watch(boardCanvasNodesProvider(widget.boardId!));
    final links = _boardMode
        ? const <EntityLink>[]
        : ref.watch(allLinksForCampaignProvider(widget.campaignId)).value ??
              const <EntityLink>[];
    final nodes = nodesAsync.value ?? const <CanvasNode>[];

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyZ, control: true): () =>
            unawaited(_run(_history.undo)),
        const SingleActivator(
          LogicalKeyboardKey.keyZ,
          control: true,
          shift: true,
        ): () =>
            unawaited(_run(_history.redo)),
        const SingleActivator(LogicalKeyboardKey.keyY, control: true): () =>
            unawaited(_run(_history.redo)),
      },
      child: Focus(
        autofocus: true,
        child: _CanvasContainer(
          embedded: widget.embedded,
          appBar: AppBar(
            title: Text(widget.title ?? l10n.storyCanvasTitle),
            actions: [
              ...widget.extraActions,
              if (_boardMode)
                IconButton(
                  icon: const Icon(Icons.auto_awesome_mosaic_outlined),
                  tooltip: l10n.encounterBoardArrange,
                  onPressed: () => _run(() => _arrange(nodes)),
                ),
              IconButton(
                icon: const Icon(Icons.undo),
                tooltip: l10n.undoAction,
                onPressed: _history.canUndo ? () => _run(_history.undo) : null,
              ),
              IconButton(
                icon: const Icon(Icons.redo),
                tooltip: l10n.redoAction,
                onPressed: _history.canRedo ? () => _run(_history.redo) : null,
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
              if (nodes.isEmpty && !_boardMode) {
                return AppEmptyState(
                  icon: Icons.dashboard_customize_outlined,
                  title: l10n.emptyCanvasHint,
                );
              }
              final extent = _boundsOf(nodes);
              final canvas = _boardMode
                  ? const Size(100000, 100000)
                  : Size(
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
                  _restoreCamera(nodes);
                  return Stack(
                    children: [
                      CanvasBackdrop(
                        child: InteractiveViewer(
                          transformationController: _controller,
                          constrained: false,
                          minScale: 0.1,
                          maxScale: 3,
                          boundaryMargin: EdgeInsets.all(
                            _boardMode ? double.infinity : 300,
                          ),
                          onInteractionEnd: (_) => _saveCamera(),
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
                          sceneShift: _sceneShift,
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
    final existingIds = nodes.map((node) => node.id).toSet();
    _cardCache.removeWhere((id, _) => !existingIds.contains(id));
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
    return CanvasZoomFar(
      far: _zoom < canvasFarScale,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _CanvasEdgesPainter(
                nodes: nodes,
                links: links,
                positionOf: (node) => _pos(node) + _sceneShift,
                color: AppPalette.of(context).border,
                visible: visible.shift(_sceneShift),
              ),
            ),
          ),
          for (final node in ordered) _buildNode(context, node),
        ],
      ),
    );
  }

  Widget _buildNode(BuildContext context, CanvasNode node) {
    final position = _pos(node) + _sceneShift;
    final size = _size(node);
    final isBox =
        node.kind == CanvasNodeKind.group || node.kind == CanvasNodeKind.image;
    final cached = _cardCache[node.id];
    final card = cached != null && identical(cached.$1, node)
        ? cached.$2
        : _makeCard(context, node);
    _cardCache[node.id] = (node, card);
    final custom = _boardMode && node.kind == CanvasNodeKind.entity;
    return Positioned(
      key: ValueKey(node.id),
      left: position.dx,
      top: position.dy,
      width: size.width,
      height: size.height > 0 ? size.height : null,
      child: custom
          ? Stack(
              fit: StackFit.expand,
              clipBehavior: Clip.none,
              children: [
                card,
                if (!node.locked && !node.collapsed) _resizeNode(node, size),
              ],
            )
          : GestureDetector(
              onPanStart: node.locked
                  ? null
                  : (details) => _startDrag(node, details.globalPosition),
              onPanUpdate: node.locked ? null : _dragUpdate,
              onPanEnd: node.locked ? null : (_) => _run(_endDrag),
              onPanCancel: node.locked ? null : () => _run(_endDrag),
              child: isBox
                  ? Stack(
                      clipBehavior: Clip.none,
                      fit: StackFit.expand,
                      children: [
                        card,
                        if (!node.locked) _resizeNode(node, size),
                      ],
                    )
                  : card,
            ),
    );
  }

  Widget _resizeNode(CanvasNode node, Size size) => Positioned(
    right: 0,
    bottom: 0,
    child: _ResizeHandle(
      onStart: () => _sizeOverrides[node.id] = size,
      onDelta: (delta) => setState(() {
        final old = _sizeOverrides[node.id] ?? size;
        final change = delta / _zoom;
        _sizeOverrides[node.id] = Size(
          (old.width + change.dx).clamp(
            _boardMode && node.kind == CanvasNodeKind.entity
                ? 320
                : _minNodeSize.width,
            boardDimensionLimit,
          ),
          (old.height + change.dy).clamp(
            _minNodeSize.height,
            boardDimensionLimit,
          ),
        );
      }),
      onEnd: () => _run(() => _endResize(node)),
    ),
  );

  void _dragUpdate(DragUpdateDetails details) => setState(() {
    final scale = _zoom;
    final delta = _lastDragGlobal == null
        ? details.delta
        : details.globalPosition - _lastDragGlobal!;
    _lastDragGlobal = details.globalPosition;
    for (final id in _dragStart.keys) {
      _dragOverrides[id] = _dragOverrides[id]! + delta / scale;
    }
  });

  Widget _makeCard(BuildContext context, CanvasNode node) {
    if (node.kind == CanvasNodeKind.entity && widget.entityBuilder != null) {
      final handle = Tooltip(
        message: AppLocalizations.of(context)!.encounterBoardDrag,
        child: GestureDetector(
          key: ValueKey("canvasDrag-${node.id}"),
          behavior: HitTestBehavior.opaque,
          onPanStart: node.locked
              ? null
              : (details) => _startDrag(node, details.globalPosition),
          onPanUpdate: node.locked ? null : _dragUpdate,
          onPanEnd: node.locked ? null : (_) => _run(_endDrag),
          onPanCancel: node.locked ? null : () => _run(_endDrag),
          child: MouseRegion(
            cursor: node.locked
                ? SystemMouseCursors.basic
                : SystemMouseCursors.move,
            child: SizedBox(
              width: 48,
              height: 48,
              child: Icon(
                node.locked ? Icons.lock_outline : Icons.drag_indicator,
              ),
            ),
          ),
        ),
      );
      final custom = widget.entityBuilder!(
        context,
        node,
        handle,
        () => _remove(node),
      );
      if (custom != null) return RepaintBoundary(child: custom);
      return AppCard(
        child: Column(
          children: [
            handle,
            Expanded(
              child: SingleChildScrollView(
                child: _EntityCard(node: node, onRemove: _remove),
              ),
            ),
          ],
        ),
      );
    }
    return switch (node.kind) {
      CanvasNodeKind.sticky => _StickyCard(node: node, onRemove: _remove),
      CanvasNodeKind.entity => _EntityCard(node: node, onRemove: _remove),
      CanvasNodeKind.image => _ImageCard(node: node, onRemove: _remove),
      CanvasNodeKind.group => _GroupFrame(node: node, onRemove: _remove),
    };
  }

  /// Starts a drag. Dragging a group also drags the cards whose center lies in
  /// it; membership is geometric, there is no parent column (ADR-014).
  void _startDrag(CanvasNode node, Offset globalPosition) {
    _lastDragGlobal = globalPosition;
    final nodes = _nodes.value ?? [];
    if (node.locked) return;
    final moving = <CanvasNode>[node];
    if (node.kind == CanvasNodeKind.group) {
      final frame = _rect(node);
      moving.addAll(
        nodes.where(
          (n) =>
              n.id != node.id &&
              !n.locked &&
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
    final request = _cameraRequest;
    await repo.moveMany(after);
    if (!mounted || request != _cameraRequest) return;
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
    final request = _cameraRequest;
    await repo.updateSize(node.id, after.width, after.height);
    if (!mounted || request != _cameraRequest) return;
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
    final request = _cameraRequest;
    await repo.removeNode(node.id);
    if (!mounted || request != _cameraRequest) return;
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
    if (!mounted ||
        node.campaignId != widget.campaignId ||
        (_boardMode
            ? node.boardId != widget.boardId
            : node.boardId != null &&
                  node.boardId != storyBoardId(widget.campaignId))) {
      return;
    }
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
    final count = _nodes.value?.length ?? 0;
    if (_boardMode && !_viewport.isEmpty) {
      final camera = _camera();
      return Offset(
        camera.x - 100 + (count % 3) * 40,
        camera.y - 100 + (count % 3) * 40,
      );
    }
    return Offset(60 + (count % 5) * 180, 60 + (count ~/ 5) * 90);
  }

  Future<void> _addSticky(BuildContext context) async {
    final position = _nextPlacement();
    final node = await ref
        .read(canvasRepositoryProvider)
        .addStickyNode(
          campaignId: widget.campaignId,
          boardId: widget.boardId,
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
          boardId: widget.boardId,
          x: position.dx,
          y: position.dy,
          title: l10n.groupDefaultTitle,
        );
    _pushAdded(node);
  }

  Future<void> _addImage(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final request = _cameraRequest;
    final campaignId = widget.campaignId;
    final service = await ref.read(attachmentServiceProvider.future);
    if (!mounted || request != _cameraRequest) return;
    final picked = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: attachmentExtensions.toList(),
    );
    final path = picked.isEmpty ? null : picked.first.path;
    if (path == null || !mounted || request != _cameraRequest) return;
    final repo = ref.read(canvasRepositoryProvider);
    final position = _nextPlacement();
    final node = await repo.addImageNode(
      campaignId: widget.campaignId,
      boardId: widget.boardId,
      x: position.dx,
      y: position.dy,
    );
    try {
      await service.put(
        campaignId: campaignId,
        ownerType: EntityTypes.canvasNode,
        ownerId: node.id,
        role: 'image',
        extension: path.split('.').last.toLowerCase(),
        bytes: await File(path).readAsBytes(),
      );
      _pushAdded(node);
    } on InvalidAttachmentException {
      await repo.removeNode(node.id);
      if (mounted && request == _cameraRequest) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.attachmentInvalid)));
      }
    }
  }

  Future<void> _addEntity(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final position = _nextPlacement();
    final request = _cameraRequest;
    final campaignId = widget.campaignId;
    final boardId = widget.boardId;
    await showEntityPickerDialog(
      context,
      campaignId: widget.campaignId,
      title: l10n.addEntityToCanvasAction,
      onSelected: (ref, result) async {
        if (!mounted || request != _cameraRequest) return;
        final node = await ref
            .read(canvasRepositoryProvider)
            .addEntityNode(
              campaignId: campaignId,
              boardId: boardId,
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

class _CanvasContainer extends StatelessWidget {
  const _CanvasContainer({
    required this.embedded,
    required this.appBar,
    required this.body,
  });
  final bool embedded;
  final AppBar appBar;
  final Widget body;
  @override
  Widget build(BuildContext context) => embedded
      ? Column(
          children: [
            Material(
              color: Theme.of(context).colorScheme.surface,
              child: SizedBox(
                height: 56,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(children: appBar.actions ?? const []),
                ),
              ),
            ),
            Expanded(child: body),
          ],
        )
      : AppScaffold(fullBleed: true, appBar: appBar, body: body);
}

class _ResizeHandle extends StatefulWidget {
  const _ResizeHandle({
    required this.onStart,
    required this.onDelta,
    required this.onEnd,
  });
  final VoidCallback onStart, onEnd;
  final ValueChanged<Offset> onDelta;
  @override
  State<_ResizeHandle> createState() => _ResizeHandleState();
}

class _ResizeHandleState extends State<_ResizeHandle> {
  Offset? _last;
  @override
  Widget build(BuildContext context) => Tooltip(
    message: AppLocalizations.of(context)!.encounterBoardResize,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanStart: (details) {
        _last = details.globalPosition;
        widget.onStart();
      },
      onPanUpdate: (details) {
        final delta = _last == null
            ? Offset.zero
            : details.globalPosition - _last!;
        _last = details.globalPosition;
        widget.onDelta(delta);
      },
      onPanEnd: (_) {
        _last = null;
        widget.onEnd();
      },
      onPanCancel: () {
        _last = null;
        widget.onEnd();
      },
      child: MouseRegion(
        cursor: SystemMouseCursors.resizeDownRight,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Align(
            alignment: Alignment.bottomRight,
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Icon(
                Icons.open_in_full,
                size: 16,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _StickyCard extends ConsumerWidget {
  const _StickyCard({required this.node, required this.onRemove});

  final CanvasNode node;
  final ValueChanged<CanvasNode> onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    // Zoomed out: static text; hundreds of live TextFormFields are too heavy.
    if (CanvasZoomFar.of(context)) {
      return AppCard(
        color: theme.colorScheme.tertiaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Text(
            node.stickyText,
            overflow: TextOverflow.fade,
            style: theme.textTheme.titleMedium,
          ),
        ),
      );
    }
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
    // Zoomed out: a static title instead of a live TextFormField.
    final far = CanvasZoomFar.of(context);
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
          child: far
              ? Text(
                  node.title.isEmpty ? l10n.groupDefaultTitle : node.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge,
                )
              : Row(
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
    this.sceneShift = Offset.zero,
  });

  static const _size = Size(180, 120);

  final List<CanvasNode> nodes;
  final Rect Function(CanvasNode) rectOf;
  final TransformationController controller;
  final Size viewport;
  final ValueChanged<Offset> onTap;
  final Offset sceneShift;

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
    return MatrixUtils.transformRect(
      inverse,
      Offset.zero & viewport,
    ).shift(-sceneShift);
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
