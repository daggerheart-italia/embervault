import 'package:drift/drift.dart';

import '../../../data/db/app_database.dart' as db;
import '../../../data/db/tables/adversaries_table.dart' as db;
import '../../../shared/models/feat.dart';
import '../domain/adversary.dart';
import '../domain/adversary_repository.dart';

class AdversaryRepositoryDrift implements AdversaryRepository {
  AdversaryRepositoryDrift(this._db);

  final db.AppDatabase _db;

  @override
  Stream<List<Adversary>> watchLibraryForCampaign(String campaignId) {
    final query = _db.select(_db.adversaries)
      ..where((t) => t.campaignId.isNull() | t.campaignId.equals(campaignId))
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Stream<Adversary?> watchById(String id) {
    final query = _db.select(_db.adversaries)..where((t) => t.id.equals(id));
    return query.watchSingleOrNull().map(
      (row) => row == null ? null : _toDomain(row),
    );
  }

  @override
  Future<Adversary> createHomebrew({
    required String campaignId,
    required String name,
    int tier = 1,
    String role = '',
    String description = '',
    int hpMax = 0,
    int stressMax = 0,
    int difficulty = 0,
  }) {
    return _db
        .into(_db.adversaries)
        .insertReturning(
          db.AdversariesCompanion.insert(
            campaignId: Value(campaignId),
            name: name,
            tier: Value(tier),
            role: Value(role),
            description: Value(description),
            hpMax: Value(hpMax),
            stressMax: Value(stressMax),
            difficulty: Value(difficulty),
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
    String? role,
    String? description,
    String? motivesAndTactics,
    int? difficulty,
    String? thresholds,
    int? hpMax,
    int? stressMax,
    String? attackModifier,
    String? attackName,
    String? attackRange,
    String? damage,
    String? experience,
    List<Feat>? feats,
  }) {
    return (_db.update(_db.adversaries)..where((t) => t.id.equals(id))).write(
      db.AdversariesCompanion(
        name: name == null ? const Value.absent() : Value(name),
        tier: tier == null ? const Value.absent() : Value(tier),
        role: role == null ? const Value.absent() : Value(role),
        description: description == null
            ? const Value.absent()
            : Value(description),
        motivesAndTactics: motivesAndTactics == null
            ? const Value.absent()
            : Value(motivesAndTactics),
        difficulty: difficulty == null
            ? const Value.absent()
            : Value(difficulty),
        thresholds: thresholds == null
            ? const Value.absent()
            : Value(thresholds),
        hpMax: hpMax == null ? const Value.absent() : Value(hpMax),
        stressMax: stressMax == null ? const Value.absent() : Value(stressMax),
        attackModifier: attackModifier == null
            ? const Value.absent()
            : Value(attackModifier),
        attackName: attackName == null
            ? const Value.absent()
            : Value(attackName),
        attackRange: attackRange == null
            ? const Value.absent()
            : Value(attackRange),
        damage: damage == null ? const Value.absent() : Value(damage),
        experience: experience == null
            ? const Value.absent()
            : Value(experience),
        featsJson: feats == null
            ? const Value.absent()
            : Value(Feat.encodeList(feats)),
      ),
    );
  }

  @override
  Future<void> setFavorite(String id, bool isFavorite) {
    return (_db.update(_db.adversaries)..where((t) => t.id.equals(id))).write(
      db.AdversariesCompanion(isFavorite: Value(isFavorite)),
    );
  }

  @override
  Future<void> delete(String id) {
    return (_db.delete(_db.adversaries)..where((t) => t.id.equals(id))).go();
  }

  @override
  Future<void> upsertBuiltin(Adversary adversary) async {
    final existing =
        await (_db.select(_db.adversaries)..where(
              (t) =>
                  t.campaignId.isNull() &
                  t.source.equalsValue(db.AdversarySource.builtin) &
                  t.name.equals(adversary.name),
            ))
            .getSingleOrNull();

    final companion = db.AdversariesCompanion(
      campaignId: const Value(null),
      name: Value(adversary.name),
      tier: Value(adversary.tier),
      role: Value(adversary.role),
      description: Value(adversary.description),
      motivesAndTactics: Value(adversary.motivesAndTactics),
      difficulty: Value(adversary.difficulty),
      thresholds: Value(adversary.thresholds),
      hpMax: Value(adversary.hpMax),
      stressMax: Value(adversary.stressMax),
      attackModifier: Value(adversary.attackModifier),
      attackName: Value(adversary.attackName),
      attackRange: Value(adversary.attackRange),
      damage: Value(adversary.damage),
      experience: Value(adversary.experience),
      featsJson: Value(Feat.encodeList(adversary.feats)),
      source: const Value(db.AdversarySource.builtin),
    );

    if (existing == null) {
      await _db.into(_db.adversaries).insert(companion);
    } else {
      await (_db.update(
        _db.adversaries,
      )..where((t) => t.id.equals(existing.id))).write(companion);
    }
  }

  Adversary _toDomain(db.Adversary row) => Adversary(
    id: row.id,
    campaignId: row.campaignId,
    name: row.name,
    tier: row.tier,
    role: row.role,
    description: row.description,
    motivesAndTactics: row.motivesAndTactics,
    difficulty: row.difficulty,
    thresholds: row.thresholds,
    hpMax: row.hpMax,
    stressMax: row.stressMax,
    attackModifier: row.attackModifier,
    attackName: row.attackName,
    attackRange: row.attackRange,
    damage: row.damage,
    experience: row.experience,
    feats: Feat.listFromJsonString(row.featsJson),
    source: switch (row.source) {
      db.AdversarySource.builtin => AdversarySource.builtin,
      db.AdversarySource.homebrew => AdversarySource.homebrew,
    },
    isFavorite: row.isFavorite,
  );
}
