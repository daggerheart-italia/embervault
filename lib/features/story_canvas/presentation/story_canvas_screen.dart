import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/widgets/design_system.dart';
import '../../../shared/widgets/entity_peek.dart';
import '../../../core/theme/app_theme.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../campaigns/presentation/active_campaign_controller.dart';
import '../../entity_links/data/entity_link_providers.dart';
import '../../entity_links/domain/entity_link.dart';
import '../../entity_links/presentation/entity_picker_dialog.dart';
import '../../entity_links/presentation/entity_type_display.dart';
import '../data/canvas_providers.dart';
import '../domain/canvas_node.dart';

const _canvasSize = Size(3000, 2000);
const _nodeWidth = 160.0;

/// A freeform, pannable/zoomable corkboard for spatially arranging a
/// campaign's entities (and freeform sticky notes) — the manually-curated
/// counterpart to Graph View's automatic layout. Connections between two
/// entity-backed nodes are drawn straight from the `EntityLinks` graph, the
/// same data Graph View uses; the canvas only persists *positions*, not a
/// parallel connection model (see ARCHITECTURE.md).
class StoryCanvasScreen extends ConsumerStatefulWidget {
  const StoryCanvasScreen({super.key, required this.campaignId});

  final String campaignId;

  @override
  ConsumerState<StoryCanvasScreen> createState() => _StoryCanvasScreenState();
}

class _StoryCanvasScreenState extends ConsumerState<StoryCanvasScreen> {
  /// In-progress drag positions, keyed by node id — kept out of the
  /// database until the drag ends so dragging doesn't hammer it with a
  /// write per frame.
  final Map<String, Offset> _dragOverrides = {};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final nodesAsync = ref.watch(canvasNodesProvider(widget.campaignId));
    final linksAsync = ref.watch(
      allLinksForCampaignProvider(widget.campaignId),
    );

    return AppScaffold(
      fullBleed: true,
      appBar: AppBar(
        title: Text(l10n.storyCanvasTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.note_add_outlined),
            tooltip: l10n.addStickyNoteAction,
            onPressed: () => _addSticky(context),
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
          return CanvasBackdrop(
            child: InteractiveViewer(
              constrained: false,
              minScale: 0.2,
              maxScale: 3,
              boundaryMargin: const EdgeInsets.all(300),
              child: SizedBox(
                width: _canvasSize.width,
                height: _canvasSize.height,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _CanvasEdgesPainter(
                          nodes: nodes,
                          links: links,
                          overrides: Map.of(_dragOverrides),
                          color: AppPalette.of(context).border,
                        ),
                      ),
                    ),
                    for (final node in nodes) _buildNode(context, node),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNode(BuildContext context, CanvasNode node) {
    final position = _dragOverrides[node.id] ?? Offset(node.x, node.y);
    return Positioned(
      key: ValueKey(node.id),
      left: position.dx,
      top: position.dy,
      width: _nodeWidth,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            _dragOverrides[node.id] =
                (_dragOverrides[node.id] ?? Offset(node.x, node.y)) +
                details.delta;
          });
        },
        onPanEnd: (_) {
          final finalPosition = _dragOverrides[node.id];
          if (finalPosition != null) {
            ref
                .read(canvasRepositoryProvider)
                .updatePosition(node.id, finalPosition.dx, finalPosition.dy);
          }
        },
        child: node.isSticky
            ? _StickyCard(node: node)
            : _EntityCard(node: node),
      ),
    );
  }

  /// New nodes land near the canvas's origin, staggered so they don't stack
  /// exactly on top of each other — not at the geometric center of the
  /// (much larger) canvas, which would place them outside the initially
  /// visible viewport with no panning needed to find them.
  Offset _nextPlacement() {
    final count =
        ref.read(canvasNodesProvider(widget.campaignId)).value?.length ?? 0;
    return Offset(60 + (count % 5) * 180, 60 + (count ~/ 5) * 90);
  }

  Future<void> _addSticky(BuildContext context) async {
    final position = _nextPlacement();
    await ref
        .read(canvasRepositoryProvider)
        .addStickyNode(
          campaignId: widget.campaignId,
          x: position.dx,
          y: position.dy,
        );
  }

  Future<void> _addEntity(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final position = _nextPlacement();
    await showEntityPickerDialog(
      context,
      campaignId: widget.campaignId,
      title: l10n.addEntityToCanvasAction,
      onSelected: (ref, result) => ref
          .read(canvasRepositoryProvider)
          .addEntityNode(
            campaignId: widget.campaignId,
            entityType: entityTypeOfSearchResult(result.type),
            entityId: result.id,
            x: position.dx,
            y: position.dy,
          ),
    );
  }
}

class _StickyCard extends ConsumerWidget {
  const _StickyCard({required this.node});

  final CanvasNode node;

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
                onPressed: () =>
                    ref.read(canvasRepositoryProvider).removeNode(node.id),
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

class _EntityCard extends ConsumerWidget {
  const _EntityCard({required this.node});

  final CanvasNode node;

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
                      onPressed: () => ref
                          .read(canvasRepositoryProvider)
                          .removeNode(node.id),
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
    required this.overrides,
    required this.color,
  });

  final List<CanvasNode> nodes;
  final List<EntityLink> links;
  final Map<String, Offset> overrides;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;

    final byRef = <EntityRef, CanvasNode>{
      for (final node in nodes)
        if (!node.isSticky) EntityRef(node.entityType!, node.entityId!): node,
    };

    Offset centerOf(CanvasNode node) =>
        (overrides[node.id] ?? Offset(node.x, node.y)) +
        const Offset(_nodeWidth / 2, 24);

    for (final link in links) {
      final source = byRef[EntityRef(link.sourceType, link.sourceId)];
      final target = byRef[EntityRef(link.targetType, link.targetId)];
      if (source == null || target == null) continue;
      canvas.drawLine(centerOf(source), centerOf(target), paint);
    }
  }

  @override
  bool shouldRepaint(_CanvasEdgesPainter oldDelegate) =>
      oldDelegate.nodes != nodes ||
      oldDelegate.links != links ||
      oldDelegate.overrides != overrides ||
      oldDelegate.color != color;
}
