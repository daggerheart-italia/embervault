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
  });

  final String id;
  final String campaignId;
  final WorldEntryKind kind;
  final String name;
  final String description;
  final List<WorldProperty> properties;
  final List<WorldBlock> blocks;
  String get entityType =>
      kind == WorldEntryKind.place ? 'location' : kind.name;
}
