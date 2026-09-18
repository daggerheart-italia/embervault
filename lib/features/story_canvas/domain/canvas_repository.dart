import 'canvas_node.dart';

abstract class CanvasRepository {
  Stream<List<CanvasNode>> watchAllForCampaign(String campaignId);

  /// A no-op (returns the existing node) if this entity is already on the
  /// canvas — placing the same entity twice would just be clutter.
  Future<CanvasNode> addEntityNode({
    required String campaignId,
    required String entityType,
    required String entityId,
    required double x,
    required double y,
  });

  Future<CanvasNode> addStickyNode({
    required String campaignId,
    required double x,
    required double y,
  });

  Future<void> updatePosition(String id, double x, double y);

  Future<void> updateStickyText(String id, String text);

  Future<void> removeNode(String id);
}
