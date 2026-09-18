import '../../../core/constants/entity_types.dart';
import '../../../data/db/app_database.dart' as db;
import '../domain/entity_lookup.dart';

/// One-shot (type, id) -> display name resolution across every entity type
/// that actually has a table backing it — used by the generic backlinks
/// list, Graph View and Story Canvas so none of them need to import every
/// feature's own repository. Types with no data source yet (`npc`,
/// `location`, `faction`, `session`, `countdown`, `encounterAdversary`)
/// resolve to `null`; nothing links to them today (see ARCHITECTURE.md).
class EntityLookupRepositoryDrift {
  EntityLookupRepositoryDrift(this._db);

  final db.AppDatabase _db;

  Future<EntityLookup?> lookup(String type, String id) async {
    switch (type) {
      case EntityTypes.campaign:
        final row = await (_db.select(
          _db.campaigns,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        return row == null
            ? null
            : EntityLookup(name: row.name, campaignId: row.id);
      case EntityTypes.note:
        final row = await (_db.select(
          _db.notes,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        return row == null
            ? null
            : EntityLookup(name: row.title, campaignId: row.campaignId);
      case EntityTypes.character:
        final row = await (_db.select(
          _db.characters,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        return row == null
            ? null
            : EntityLookup(name: row.name, campaignId: row.campaignId);
      case EntityTypes.encounter:
        final row = await (_db.select(
          _db.encounters,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        return row == null
            ? null
            : EntityLookup(name: row.name, campaignId: row.campaignId);
      case EntityTypes.adversary:
        final row = await (_db.select(
          _db.adversaries,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        return row == null
            ? null
            : EntityLookup(name: row.name, campaignId: row.campaignId);
      case EntityTypes.environment:
        final row = await (_db.select(
          _db.environments,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        return row == null
            ? null
            : EntityLookup(name: row.name, campaignId: row.campaignId);
      default:
        return null;
    }
  }
}
