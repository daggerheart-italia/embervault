/// Single source of truth for the polymorphic entity type keys used by
/// [EntityLink], [EntityTag] and [Attachment].
///
/// These strings are persisted in the database. They must never be renamed
/// without a migration, since existing rows reference them by value.
class EntityTypes {
  const EntityTypes._();

  static const String campaign = 'campaign';
  static const String session = 'session';
  static const String character = 'character';
  static const String npc = 'npc';
  static const String location = 'location';
  static const String faction = 'faction';
  static const String note = 'note';
  static const String encounter = 'encounter';
  static const String adversary = 'adversary';
  static const String environment = 'environment';
  static const String srdReference = 'srdReference';
  static const String countdown = 'countdown';
  static const String map = 'map';
  static const String canvasNode = 'canvasNode';

  /// A single adversary *instance* inside an encounter (`EncounterAdversary`)
  /// — distinct from [adversary], which is the reusable library template.
  /// Conditions ("Poisoned", "Restrained") tag the instance, not the
  /// template.
  static const String encounterAdversary = 'encounterAdversary';
  static const String encounterMinionGroup = 'encounterMinionGroup';

  static const List<String> all = [
    campaign,
    session,
    character,
    npc,
    location,
    faction,
    note,
    encounter,
    adversary,
    environment,
    srdReference,
    countdown,
    map,
    canvasNode,
    encounterAdversary,
    encounterMinionGroup,
  ];
}
