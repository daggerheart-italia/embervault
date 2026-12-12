import '../../../core/constants/entity_types.dart';
import 'world_metadata.dart';
export 'world_metadata.dart';

enum WorldEntryKind {
  npc(EntityTypes.npc),
  place(EntityTypes.location),
  faction(EntityTypes.faction);

  const WorldEntryKind(this.entityType);

  /// The polymorphic `EntityTypes` key persisted by links, tags and attachments.
  final String entityType;
}

class WorldEntry {
  const WorldEntry({
    required this.id,
    required this.campaignId,
    required this.kind,
    required this.name,
    required this.description,
    this.properties = const [],
    this.blocks = const [],
    this.deletedAt,
    this.gmOnly = false,
  });

  final String id;
  final String campaignId;
  final WorldEntryKind kind;
  final String name;
  final String description;
  final List<WorldProperty> properties;
  final List<WorldBlock> blocks;

  /// Set while the entry is in the trash.
  final DateTime? deletedAt;

  /// Never published in Markdown/HTML exports (ADR-016).
  final bool gmOnly;
  String get entityType =>
      kind == WorldEntryKind.place ? 'location' : kind.name;
}
