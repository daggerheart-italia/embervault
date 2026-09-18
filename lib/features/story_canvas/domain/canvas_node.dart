import 'package:flutter/foundation.dart';

/// A card on a campaign's Story Canvas — either backed by a real entity
/// ([entityType]/[entityId] set) or a freeform sticky note ([stickyText]
/// set, no entity). Connections between two entity-backed nodes come from
/// the existing `EntityLinks` graph rather than being stored here — see
/// ARCHITECTURE.md.
@immutable
class CanvasNode {
  const CanvasNode({
    required this.id,
    required this.campaignId,
    this.entityType,
    this.entityId,
    required this.stickyText,
    required this.x,
    required this.y,
  });

  final String id;
  final String campaignId;
  final String? entityType;
  final String? entityId;
  final String stickyText;
  final double x;
  final double y;

  bool get isSticky => entityType == null;
}
