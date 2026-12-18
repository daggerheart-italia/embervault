import 'dart:ui';

import 'canvas_node.dart';

abstract class CanvasRepository {
  Stream<List<CanvasNode>> watchAllForCampaign(String campaignId);
  Stream<List<CanvasNode>> watchForBoard(String boardId);

  /// A no-op (returns the existing node) if this entity is already on the
  /// canvas — placing the same entity twice would just be clutter.
  Future<CanvasNode> addEntityNode({
    required String campaignId,
    String? boardId,
    required String entityType,
    required String entityId,
    required double x,
    required double y,
  });

  Future<CanvasNode> addStickyNode({
    required String campaignId,
    String? boardId,
    required double x,
    required double y,
  });

  /// An empty image node; the caller attaches the image (owner type
  /// `canvasNode`, role `image`) using the returned id.
  Future<CanvasNode> addImageNode({
    required String campaignId,
    String? boardId,
    required double x,
    required double y,
  });

  Future<CanvasNode> addGroupNode({
    required String campaignId,
    String? boardId,
    required double x,
    required double y,
    required String title,
  });

  /// Re-inserts [node] with its original id (undo of a removal, redo of an add).
  Future<void> restore(CanvasNode node);

  Future<void> updatePosition(String id, double x, double y);

  /// Moves several nodes atomically (group drags, undo of a group drag).
  Future<void> moveMany(Map<String, Offset> positions);

  Future<void> updateSize(String id, double width, double height);

  Future<void> updateTitle(String id, String title);

  Future<void> updateStickyText(String id, String text);
  Future<void> updatePresentation(String id, {bool? locked, bool? collapsed});

  Future<void> removeNode(String id);
}
