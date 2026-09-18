import 'package:drift/drift.dart';

import '../../../data/db/app_database.dart' as db;
import '../domain/character.dart';
import '../domain/character_repository.dart';

class CharacterRepositoryDrift implements CharacterRepository {
  CharacterRepositoryDrift(this._db);

  final db.AppDatabase _db;

  @override
  Stream<List<Character>> watchAllForCampaign(String campaignId) {
    final query = _db.select(_db.characters)
      ..where((t) => t.campaignId.equals(campaignId))
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Stream<Character?> watchById(String id) {
    final query = _db.select(_db.characters)..where((t) => t.id.equals(id));
    return query.watchSingleOrNull().map(
      (row) => row == null ? null : _toDomain(row),
    );
  }

  @override
  Future<Character> create({
    required String campaignId,
    required String name,
    String className = '',
    int level = 1,
    int hpMax = 0,
    int stressMax = 0,
    int armorMax = 0,
    int hope = 0,
  }) {
    return _db
        .into(_db.characters)
        .insertReturning(
          db.CharactersCompanion.insert(
            campaignId: campaignId,
            name: name,
            className: Value(className),
            level: Value(level),
            hp: Value(hpMax),
            hpMax: Value(hpMax),
            stress: Value(0),
            stressMax: Value(stressMax),
            armor: Value(armorMax),
            armorMax: Value(armorMax),
            hope: Value(hope),
          ),
        )
        .then(_toDomain);
  }

  @override
  Future<void> update(
    String id, {
    String? name,
    String? className,
    int? level,
    int? hpMax,
    int? stressMax,
    int? armorMax,
    String? notes,
  }) {
    return (_db.update(_db.characters)..where((t) => t.id.equals(id))).write(
      db.CharactersCompanion(
        name: name == null ? const Value.absent() : Value(name),
        className: className == null ? const Value.absent() : Value(className),
        level: level == null ? const Value.absent() : Value(level),
        hpMax: hpMax == null ? const Value.absent() : Value(hpMax),
        stressMax: stressMax == null ? const Value.absent() : Value(stressMax),
        armorMax: armorMax == null ? const Value.absent() : Value(armorMax),
        notes: notes == null ? const Value.absent() : Value(notes),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  @override
  Future<void> adjustStat(String id, CharacterStat stat, int delta) async {
    final character = await (_db.select(
      _db.characters,
    )..where((t) => t.id.equals(id))).getSingle();

    final companion = switch (stat) {
      CharacterStat.hp => db.CharactersCompanion(
        hp: Value((character.hp + delta).clamp(0, character.hpMax)),
      ),
      CharacterStat.stress => db.CharactersCompanion(
        stress: Value((character.stress + delta).clamp(0, character.stressMax)),
      ),
      CharacterStat.armor => db.CharactersCompanion(
        armor: Value((character.armor + delta).clamp(0, character.armorMax)),
      ),
      CharacterStat.hope => db.CharactersCompanion(
        hope: Value((character.hope + delta).clamp(0, 99)),
      ),
    };

    await (_db.update(
      _db.characters,
    )..where((t) => t.id.equals(id))).write(companion);
  }

  @override
  Future<void> delete(String id) {
    return (_db.delete(_db.characters)..where((t) => t.id.equals(id))).go();
  }

  Character _toDomain(db.Character row) => Character(
    id: row.id,
    campaignId: row.campaignId,
    name: row.name,
    className: row.className,
    level: row.level,
    hp: row.hp,
    hpMax: row.hpMax,
    stress: row.stress,
    stressMax: row.stressMax,
    armor: row.armor,
    armorMax: row.armorMax,
    hope: row.hope,
    portraitPath: row.portraitPath,
    notes: row.notes,
  );
}
