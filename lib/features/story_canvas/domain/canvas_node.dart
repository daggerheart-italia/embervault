import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

enum CanvasNodeKind { entity, sticky, image, group }

/// A node on a campaign's Story Canvas: a card backed by a real entity
/// ([entityType]/[entityId] set), a freeform sticky note, an image (an
/// attachment owned by this node) or a titled group frame. Connections between
/// two entity-backed nodes come from the existing `EntityLinks` graph rather
/// than being stored here — see ARCHITECTURE.md and ADR-014.
@immutable
class CanvasNode {
  const CanvasNode({
    required this.id,
    required this.campaignId,
    this.boardId,
    this.locked = false,
    this.collapsed = false,
    this.entityType,
    this.entityId,
    required this.stickyText,
    required this.x,
    required this.y,
    this.kind = CanvasNodeKind.sticky,
    this.title = '',
    this.width = defaultWidth,
    this.height = 0,
  });

  static const defaultWidth = 160.0;

  final String id;
  final String campaignId;
  final String? boardId;
  final bool locked, collapsed;
  final String? entityType;
  final String? entityId;
  final String stickyText;
  final double x;
  final double y;
  final CanvasNodeKind kind;
  final String title;
  final double width;

  /// 0 means "fit content" (entity and sticky cards).
  final double height;

  bool get isSticky => kind == CanvasNodeKind.sticky;

  /// Bounds used for culling, hit-testing and the minimap. Fit-content cards
  /// are assumed to be [fallbackHeight] tall.
  Rect rect({double fallbackHeight = 110}) =>
      Rect.fromLTWH(x, y, width, height > 0 ? height : fallbackHeight);

  CanvasNode copyWith({
    double? x,
    double? y,
    double? width,
    double? height,
    bool? locked,
    bool? collapsed,
  }) => CanvasNode(
    id: id,
    campaignId: campaignId,
    boardId: boardId,
    locked: locked ?? this.locked,
    collapsed: collapsed ?? this.collapsed,
    entityType: entityType,
    entityId: entityId,
    stickyText: stickyText,
    x: x ?? this.x,
    y: y ?? this.y,
    kind: kind,
    title: title,
    width: width ?? this.width,
    height: height ?? this.height,
  );
}
