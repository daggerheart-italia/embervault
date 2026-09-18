import '../../entity_links/domain/entity_link.dart';

/// A graph ready to lay out: [nodes] is the ordered, de-duplicated list of
/// entities involved, [edges] are index pairs into [nodes] (not `EntityRef`
/// pairs) so the layout code never has to hash/compare refs per iteration.
class GraphData {
  const GraphData(this.nodes, this.edges);

  final List<EntityRef> nodes;
  final List<(int, int)> edges;
}

/// Builds the node/edge set for Graph View.
///
/// - Global (`focus == null`): every entity that appears in at least one
///   link, plus every link between them. An entity with no links simply
///   doesn't appear — Graph View shows the *connections*, not a full
///   entity roster (that's what each feature's own list screen is for).
/// - Local (`focus` given): [focus] plus its direct (1-hop) neighbors in
///   either direction, plus any links that happen to exist among that set
///   (so two neighbors linked to each other still show a connecting edge).
GraphData buildGraphData(List<EntityLink> links, {EntityRef? focus}) {
  if (focus == null) {
    final nodes = <EntityRef>[];
    final indexOf = <EntityRef, int>{};
    int addNode(EntityRef ref) => indexOf.putIfAbsent(ref, () {
      nodes.add(ref);
      return nodes.length - 1;
    });

    final edges = <(int, int)>[];
    for (final link in links) {
      final a = addNode(EntityRef(link.sourceType, link.sourceId));
      final b = addNode(EntityRef(link.targetType, link.targetId));
      edges.add((a, b));
    }
    return GraphData(nodes, edges);
  }

  final neighbors = <EntityRef>{};
  for (final link in links) {
    final source = EntityRef(link.sourceType, link.sourceId);
    final target = EntityRef(link.targetType, link.targetId);
    if (source == focus) neighbors.add(target);
    if (target == focus) neighbors.add(source);
  }
  neighbors.remove(focus);

  final nodes = [focus, ...neighbors];
  final indexOf = {for (var i = 0; i < nodes.length; i++) nodes[i]: i};
  final edges = <(int, int)>[];
  for (final link in links) {
    final a = indexOf[EntityRef(link.sourceType, link.sourceId)];
    final b = indexOf[EntityRef(link.targetType, link.targetId)];
    if (a != null && b != null) edges.add((a, b));
  }
  return GraphData(nodes, edges);
}
