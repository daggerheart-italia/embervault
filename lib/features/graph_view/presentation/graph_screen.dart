import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/design_system.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../campaigns/presentation/active_campaign_controller.dart';
import '../../entity_links/data/entity_link_providers.dart';
import '../../entity_links/domain/entity_link.dart';
import '../../entity_links/presentation/entity_type_display.dart';
import '../domain/graph_data.dart';
import '../domain/graph_layout.dart';
import 'graph_canvas.dart';

/// Graph View: global (the whole campaign's knowledge graph, force-laid-out)
/// or local (one entity + its direct connections, laid out radially around
/// it). Local mode is entered with a focus entity (from
/// `EntityLinksSection`'s "View in graph" action); from there a GM can jump
/// to the global view, but not back the other way by tapping a node — see
/// ARCHITECTURE.md for why that's a deliberate v1 scope cut.
class GraphScreen extends ConsumerWidget {
  const GraphScreen({
    super.key,
    required this.campaignId,
    this.focusType,
    this.focusId,
  });

  final String campaignId;
  final String? focusType;
  final String? focusId;

  bool get isLocal => focusType != null && focusId != null;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final linksAsync = ref.watch(allLinksForCampaignProvider(campaignId));

    return AppScaffold(
      fullBleed: true,
      appBar: AppBar(
        title: Text(isLocal ? l10n.localGraphTitle : l10n.graphViewTitle),
        actions: [
          if (isLocal)
            TextButton(
              onPressed: () =>
                  context.pushReplacement('/campaigns/$campaignId/graph'),
              child: Text(l10n.showFullGraphAction),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: linksAsync.when(
        loading: () => AppLoadingState(label: l10n.loadingEllipsis),
        error: (error, stackTrace) => Center(child: Text('$error')),
        data: (links) {
          final focus = isLocal ? EntityRef(focusType!, focusId!) : null;
          final graph = buildGraphData(links, focus: focus);
          if (graph.nodes.isEmpty) {
            return AppEmptyState(
              icon: Icons.hub_outlined,
              title: l10n.noGraphDataYet,
            );
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              final size = Size(constraints.maxWidth, constraints.maxHeight);
              final layoutSize = Size(
                math.max(120, size.width - 200),
                math.max(120, size.height - 160),
              );
              final positions = isLocal
                  ? layoutRadial(
                      graph.nodes.length,
                      size: layoutSize,
                      radius: math.min(160, layoutSize.shortestSide / 2),
                    )
                  : layoutForceDirected(
                      graph.nodes.length,
                      graph.edges,
                      size: layoutSize,
                    );

              return GraphCanvas(
                nodes: graph.nodes,
                positions: [
                  for (final position in positions)
                    position + const Offset(100, 80),
                ],
                edges: graph.edges,
                canvasSize: size,
                onTapNode: (nodeRef) => _openNode(context, ref, nodeRef),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _openNode(
    BuildContext context,
    WidgetRef ref,
    EntityRef nodeRef,
  ) async {
    final lookup = await ref
        .read(entityLookupRepositoryProvider)
        .lookup(nodeRef.type, nodeRef.id);
    final route = entityTypeRoute(nodeRef.type, nodeRef.id, lookup?.campaignId);
    if (route == null || !context.mounted) return;
    if (lookup?.campaignId != null) {
      ref
          .read(activeCampaignControllerProvider.notifier)
          .setActive(lookup!.campaignId!);
    }
    context.push(route);
  }
}
