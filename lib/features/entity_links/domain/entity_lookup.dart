/// Minimal display info for an entity reachable from an `EntityLink` —
/// enough to render a label in the backlinks list, Graph View, or Story
/// Canvas without each of those needing to know about every feature's
/// domain model.
class EntityLookup {
  const EntityLookup({required this.name, required this.campaignId});

  final String name;

  /// Null for global library entries (builtin Adversaries/Environments),
  /// which aren't scoped to any one campaign.
  final String? campaignId;
}
