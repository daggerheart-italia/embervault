import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/widgets/design_system.dart';
import '../../../shared/widgets/entity_peek.dart';
import '../../../core/theme/app_theme.dart';

import '../../entity_links/data/entity_link_providers.dart';
import '../../entity_links/domain/entity_link.dart';
import '../../entity_links/presentation/entity_type_display.dart';
import '../../../l10n/generated/app_localizations.dart';

const _nodeSize = Size(168, 52);

/// Pannable/zoomable rendering shared by Graph View (auto-laid-out) and, in
/// spirit, the Story Canvas (which persists its own positions instead of
/// computing them) — both draw the same kind of node chip + connecting
/// lines, just from different position sources. No third-party graph
/// package: the layouts here are simple enough that hand-rolling avoided
/// pulling in an unmaintained-risk dependency for what's ~150 lines of
/// straightforward geometry (see ARCHITECTURE.md).
class GraphCanvas extends StatefulWidget {
  const GraphCanvas({
    super.key,
    required this.nodes,
    required this.positions,
    required this.edges,
    required this.onTapNode,
    this.canvasSize = const Size(2000, 1500),
  });

  final List<EntityRef> nodes;
  final List<Offset> positions;
  final List<(int, int)> edges;
  final ValueChanged<EntityRef> onTapNode;
  final Size canvasSize;

  @override
  State<GraphCanvas> createState() => _GraphCanvasState();
}

class _GraphCanvasState extends State<GraphCanvas> {
  final _transform = TransformationController();
  bool _fitted = false;
  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final nodes = widget.nodes;
    final positions = widget.positions;
    final edges = widget.edges;
    final canvasSize = widget.canvasSize;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (!_fitted && positions.isNotEmpty) {
          final left =
              positions.map((p) => p.dx).reduce(math.min) -
              _nodeSize.width / 2 -
              24;
          final top =
              positions.map((p) => p.dy).reduce(math.min) -
              _nodeSize.height / 2 -
              24;
          final width =
              positions.map((p) => p.dx).reduce(math.max) -
              left +
              _nodeSize.width / 2 +
              24;
          final height =
              positions.map((p) => p.dy).reduce(math.max) -
              top +
              _nodeSize.height / 2 +
              24;
          final scale = math.min(
            1.0,
            math.min(
              constraints.maxWidth / width,
              constraints.maxHeight / height,
            ),
          );
          _transform.value = Matrix4.diagonal3Values(scale, scale, 1)
            ..setTranslationRaw(
              (constraints.maxWidth - width * scale) / 2 - left * scale,
              (constraints.maxHeight - height * scale) / 2 - top * scale,
              0,
            );
          _fitted = true;
        }
        return CanvasBackdrop(
          child: InteractiveViewer(
            transformationController: _transform,
            constrained: false,
            minScale: 0.2,
            maxScale: 3,
            boundaryMargin: const EdgeInsets.all(300),
            child: SizedBox(
              width: canvasSize.width,
              height: canvasSize.height,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _EdgesPainter(
                        positions: positions,
                        edges: edges,
                        color: AppPalette.of(context).border,
                      ),
                    ),
                  ),
                  for (var i = 0; i < nodes.length; i++)
                    Positioned(
                      left: positions[i].dx - _nodeSize.width / 2,
                      top: positions[i].dy - _nodeSize.height / 2,
                      width: _nodeSize.width,
                      height: _nodeSize.height,
                      child: _GraphNodeChip(
                        ref: nodes[i],
                        onTap: () => widget.onTapNode(nodes[i]),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EdgesPainter extends CustomPainter {
  _EdgesPainter({
    required this.positions,
    required this.edges,
    required this.color,
  });

  final List<Offset> positions;
  final List<(int, int)> edges;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    for (final (a, b) in edges) {
      canvas.drawLine(positions[a], positions[b], paint);
    }
  }

  @override
  bool shouldRepaint(_EdgesPainter oldDelegate) =>
      oldDelegate.positions != positions ||
      oldDelegate.edges != edges ||
      oldDelegate.color != color;
}

class _GraphNodeChip extends ConsumerWidget {
  const _GraphNodeChip({required this.ref, required this.onTap});

  final EntityRef ref;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final l10n = AppLocalizations.of(context)!;
    final lookup = widgetRef
        .watch(entityLookupProvider((ref.type, ref.id)))
        .value;
    final theme = Theme.of(context);

    return EntityPeek(
      type: ref.type,
      id: ref.id,
      child: Material(
        color: theme.colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: theme.dividerColor),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  entityTypeIcon(ref.type),
                  size: 18,
                  color: entityTypeColor(context, ref.type),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    lookup?.name ?? l10n.loadingEllipsis,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
