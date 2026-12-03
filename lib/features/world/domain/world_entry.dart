enum WorldEntryKind { npc, place, faction }

class WorldEntry {
  const WorldEntry({
    required this.id,
    required this.campaignId,
    required this.kind,
    required this.name,
    required this.description,
  });

  final String id;
  final String campaignId;
  final WorldEntryKind kind;
  final String name;
  final String description;
}
