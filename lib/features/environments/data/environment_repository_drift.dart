import 'package:drift/drift.dart';

import '../../../data/db/app_database.dart' as db;
import '../../../data/db/tables/adversaries_table.dart' as db;
import '../../../shared/models/feat.dart';
import '../domain/environment.dart';
import '../domain/environment_repository.dart';

class EnvironmentRepositoryDrift implements EnvironmentRepository {
  EnvironmentRepositoryDrift(this._db);

  final db.AppDatabase _db;

  @override
  Stream<List<Environment>> watchLibraryForCampaign(String campaignId) {
    final query = _db.select(_db.environments)
      ..where((t) => t.campaignId.isNull() | t.campaignId.equals(campaignId))
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Stream<Environment?> watchById(String id) {
    final query = _db.select(_db.environments)..where((t) => t.id.equals(id));
    return query.watchSingleOrNull().map(
      (row) => row == null ? null : _toDomain(row),
    );
  }

  @override
  Future<Environment> createHomebrew({
    required String campaignId,
    required String name,
    int tier = 1,
    String type = '',
    String description = '',
  }) {
    return _db
        .into(_db.environments)
        .insertReturning(
          db.EnvironmentsCompanion.insert(
            campaignId: Value(campaignId),
            name: name,
            tier: Value(tier),
            type: Value(type),
            description: Value(description),
            source: Value(db.AdversarySource.homebrew),
          ),
        )
        .then(_toDomain);
  }

  @override
  Future<void> update(
    String id, {
    String? name,
    int? tier,
    String? type,
    String? description,
    String? impulses,
    String? difficulty,
    String? potentialAdversaries,
    List<Feat>? feats,
  }) {
    return (_db.update(_db.environments)..where((t) => t.id.equals(id))).write(
      db.EnvironmentsCompanion(
        name: name == null ? const Value.absent() : Value(name),
        tier: tier == null ? const Value.absent() : Value(tier),
        type: type == null ? const Value.absent() : Value(type),
        description: description == null
            ? const Value.absent()
            : Value(description),
        impulses: impulses == null ? const Value.absent() : Value(impulses),
        difficulty: difficulty == null
            ? const Value.absent()
            : Value(difficulty),
        potentialAdversaries: potentialAdversaries == null
            ? const Value.absent()
            : Value(potentialAdversaries),
        featsJson: feats == null
            ? const Value.absent()
            : Value(Feat.encodeList(feats)),
      ),
    );
  }

  @override
  Future<void> setFavorite(String id, bool isFavorite) {
    return (_db.update(_db.environments)..where((t) => t.id.equals(id))).write(
      db.EnvironmentsCompanion(isFavorite: Value(isFavorite)),
    );
  }

  @override
  Future<void> delete(String id) {
    return (_db.delete(_db.environments)..where((t) => t.id.equals(id))).go();
  }

  @override
  Future<void> upsertBuiltin(Environment environment) async {
    final existing =
        await (_db.select(_db.environments)..where(
              (t) =>
                  t.campaignId.isNull() &
                  t.source.equalsValue(db.AdversarySource.builtin) &
                  t.name.equals(environment.name),
            ))
            .getSingleOrNull();

    final companion = db.EnvironmentsCompanion(
      campaignId: const Value(null),
      name: Value(environment.name),
      tier: Value(environment.tier),
      type: Value(environment.type),
      description: Value(environment.description),
      impulses: Value(environment.impulses),
      difficulty: Value(environment.difficulty),
      potentialAdversaries: Value(environment.potentialAdversaries),
      featsJson: Value(Feat.encodeList(environment.feats)),
      source: const Value(db.AdversarySource.builtin),
    );

    if (existing == null) {
      await _db.into(_db.environments).insert(companion);
    } else {
      await (_db.update(
        _db.environments,
      )..where((t) => t.id.equals(existing.id))).write(companion);
    }
  }

  Environment _toDomain(db.Environment row) => Environment(
    id: row.id,
    campaignId: row.campaignId,
    name: row.name,
    tier: row.tier,
    type: row.type,
    description: row.description,
    impulses: row.impulses,
    difficulty: row.difficulty,
    potentialAdversaries: row.potentialAdversaries,
    feats: Feat.listFromJsonString(row.featsJson),
    source: switch (row.source) {
      db.AdversarySource.builtin => EnvironmentSource.builtin,
      db.AdversarySource.homebrew => EnvironmentSource.homebrew,
    },
    isFavorite: row.isFavorite,
  );
}
