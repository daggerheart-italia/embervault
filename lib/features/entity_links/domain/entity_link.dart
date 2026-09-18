import 'package:flutter/foundation.dart';

/// A directed relationship between two entities identified by
/// (`type`, `id`) pairs — see `core/constants/entity_types.dart` for the
/// allowed type strings. Backbone for backlinks and the future Graph View
/// (ADR-003).
@immutable
class EntityLink {
  const EntityLink({
    required this.id,
    required this.campaignId,
    required this.sourceType,
    required this.sourceId,
    required this.targetType,
    required this.targetId,
    this.relationLabel,
  });

  final String id;
  final String campaignId;
  final String sourceType;
  final String sourceId;
  final String targetType;
  final String targetId;
  final String? relationLabel;
}

/// A single (type, id) reference to another entity — used both as the
/// target of a link and to describe what a repository should link to.
@immutable
class EntityRef {
  const EntityRef(this.type, this.id);

  final String type;
  final String id;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EntityRef && type == other.type && id == other.id;

  @override
  int get hashCode => Object.hash(type, id);
}
