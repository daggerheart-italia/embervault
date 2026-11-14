import 'package:drift/drift.dart';

import '../../../data/db/app_database.dart' as db;
import '../../../data/db/tables/encounters_table.dart' as db;
import '../domain/encounter.dart';
import '../domain/encounter_repository.dart';

class EncounterRepositoryDrift implements EncounterRepository {
  EncounterRepositoryDrift(this._db);

  final db.AppDatabase _db;

  @override
  Stream<List<Encounter>> watchAllForCampaign(String campaignId) {
    final query = _db.select(_db.encounters)
      ..where((t) => t.campaignId.equals(campaignId))
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Stream<Encounter?> watchById(String id) {
    final query = _db.select(_db.encounters)..where((t) => t.id.equals(id));
    return query.watchSingleOrNull().map(
      (row) => row == null ? null : _toDomain(row),
    );
  }

  @override
  Future<Encounter> create({required String campaignId, required String name}) {
    return _db
        .into(_db.encounters)
        .insertReturning(
          db.EncountersCompanion.insert(campaignId: campaignId, name: name),
        )
        .then(_toDomain);
  }

  @override
  Future<void> update(
    String id, {
    String? name,
    String? description,
    int? tier,
    String? objectives,
    String? notes,
    String? rewards,
  }) {
    return (_db.update(_db.encounters)..where((t) => t.id.equals(id))).write(
      db.EncountersCompanion(
        name: name == null ? const Value.absent() : Value(name),
        description: description == null
            ? const Value.absent()
            : Value(description),
        tier: tier == null ? const Value.absent() : Value(tier),
        objectives: objectives == null
            ? const Value.absent()
            : Value(objectives),
        notes: notes == null ? const Value.absent() : Value(notes),
        rewards: rewards == null ? const Value.absent() : Value(rewards),
      ),
    );
  }

  @override
  Future<void> setEnvironment(String id, String? environmentId) {
    return (_db.update(_db.encounters)..where((t) => t.id.equals(id))).write(
      db.EncountersCompanion(environmentId: Value(environmentId)),
    );
  }

  @override
  Future<void> setStatus(String id, EncounterStatus status) {
    return (_db.update(_db.encounters)..where((t) => t.id.equals(id))).write(
      db.EncountersCompanion(status: Value(_toDbStatus(status))),
    );
  }

  @override
  Future<void> delete(String id) {
    return (_db.delete(_db.encounters)..where((t) => t.id.equals(id))).go();
  }

  @override
  Stream<List<EncounterAdversaryView>> watchAdversaries(
    String encounterId, {
    String locale = 'en',
  }) {
    final activeTr = _db.alias(_db.adversaryTranslations, 'tr_active');
    final defaultTr = _db.alias(_db.adversaryTranslations, 'tr_default');
    final query =
        _db.select(_db.encounterAdversaries).join([
            innerJoin(
              _db.adversaries,
              _db.adversaries.id.equalsExp(
                _db.encounterAdversaries.adversaryId,
              ),
            ),
            leftOuterJoin(
              activeTr,
              activeTr.adversaryId.equalsExp(_db.adversaries.id) &
                  activeTr.locale.equals(locale),
            ),
            leftOuterJoin(
              defaultTr,
              defaultTr.adversaryId.equalsExp(_db.adversaries.id) &
                  defaultTr.locale.equalsExp(_db.adversaries.defaultLocale),
            ),
          ])
          ..where(_db.encounterAdversaries.encounterId.equals(encounterId))
          ..orderBy([OrderingTerm.asc(_db.encounterAdversaries.sortOrder)]);

    return query.watch().map(
      (rows) => rows.map((row) {
        final instance = row.readTable(_db.encounterAdversaries);
        final template = row.readTable(_db.adversaries);
        final active = row.readTableOrNull(activeTr);
        final fallback = row.readTableOrNull(defaultTr);
        final resolvedName = _resolveText(
          active?.name,
          fallback?.name,
          template.name,
        );
        final resolvedRole = _resolveText(
          active?.role,
          fallback?.role,
          template.role,
        );
        return EncounterAdversaryView(
          id: instance.id,
          encounterId: instance.encounterId,
          adversaryId: instance.adversaryId,
          displayName: instance.customName ?? resolvedName,
          role: resolvedRole,
          hpMax: template.hpMax,
          stressMax: template.stressMax,
          currentHp: instance.currentHp,
          currentStress: instance.currentStress,
          isDefeated: instance.isDefeated,
          sortOrder: instance.sortOrder,
        );
      }).toList(),
    );
  }

  /// Active-locale text first, then the entity's default locale, then the
  /// language-independent parent column.
  String _resolveText(String? active, String? fallback, String parent) {
    if (active != null && active.isNotEmpty) return active;
    if (fallback != null && fallback.isNotEmpty) return fallback;
    return parent;
  }

  @override
  Future<void> addAdversary(String encounterId, String adversaryId) async {
    final template = await (_db.select(
      _db.adversaries,
    )..where((t) => t.id.equals(adversaryId))).getSingle();
    final nextOrder = await _nextSortOrder(encounterId);

    await _db
        .into(_db.encounterAdversaries)
        .insert(
          db.EncounterAdversariesCompanion.insert(
            encounterId: encounterId,
            adversaryId: adversaryId,
            currentHp: Value(template.hpMax),
            currentStress: const Value(0),
            sortOrder: Value(nextOrder),
          ),
        );
  }

  @override
  Future<void> duplicateAdversary(
    String encounterAdversaryId, {
    String locale = 'en',
  }) async {
    final source = await (_db.select(
      _db.encounterAdversaries,
    )..where((t) => t.id.equals(encounterAdversaryId))).getSingle();
    final template = await (_db.select(
      _db.adversaries,
    )..where((t) => t.id.equals(source.adversaryId))).getSingle();
    final siblingCount = await _countForTemplate(
      source.encounterId,
      source.adversaryId,
    );
    final nextOrder = await _nextSortOrder(source.encounterId);

    // Resolve the template's display name in the active locale (then the
    // default locale, then the parent English column), the same way
    // watchAdversaries does — otherwise a duplicate would fall back to the
    // English parent name even while the app is in Italian.
    final activeTr = await (_db.select(_db.adversaryTranslations)
          ..where(
            (t) =>
                t.adversaryId.equals(source.adversaryId) &
                t.locale.equals(locale),
          ))
        .getSingleOrNull();
    final fallbackTr = await (_db.select(_db.adversaryTranslations)
          ..where(
            (t) =>
                t.adversaryId.equals(source.adversaryId) &
                t.locale.equals(template.defaultLocale),
          ))
        .getSingleOrNull();
    final resolvedName = _resolveText(
      activeTr?.name,
      fallbackTr?.name,
      template.name,
    );

    await _db
        .into(_db.encounterAdversaries)
        .insert(
          db.EncounterAdversariesCompanion.insert(
            encounterId: source.encounterId,
            adversaryId: source.adversaryId,
            customName: Value(
              '${source.customName ?? resolvedName} #${siblingCount + 1}',
            ),
            currentHp: Value(template.hpMax),
            currentStress: const Value(0),
            sortOrder: Value(nextOrder),
          ),
        );
  }

  @override
  Future<void> removeAdversary(String encounterAdversaryId) {
    return (_db.delete(
      _db.encounterAdversaries,
    )..where((t) => t.id.equals(encounterAdversaryId))).go();
  }

  @override
  Future<void> adjustStat(
    String encounterAdversaryId,
    EncounterAdversaryStat stat,
    int delta,
  ) async {
    final instance = await (_db.select(
      _db.encounterAdversaries,
    )..where((t) => t.id.equals(encounterAdversaryId))).getSingle();
    final template = await (_db.select(
      _db.adversaries,
    )..where((t) => t.id.equals(instance.adversaryId))).getSingle();

    final companion = switch (stat) {
      EncounterAdversaryStat.hp => db.EncounterAdversariesCompanion(
        currentHp: Value((instance.currentHp + delta).clamp(0, template.hpMax)),
      ),
      EncounterAdversaryStat.stress => db.EncounterAdversariesCompanion(
        currentStress: Value(
          (instance.currentStress + delta).clamp(0, template.stressMax),
        ),
      ),
    };

    await (_db.update(
      _db.encounterAdversaries,
    )..where((t) => t.id.equals(encounterAdversaryId))).write(companion);
  }

  @override
  Future<void> setDefeated(String encounterAdversaryId, bool isDefeated) {
    return (_db.update(_db.encounterAdversaries)
          ..where((t) => t.id.equals(encounterAdversaryId)))
        .write(db.EncounterAdversariesCompanion(isDefeated: Value(isDefeated)));
  }

  @override
  Future<void> reorderAdversaries(
    String encounterId,
    List<String> encounterAdversaryIds,
  ) {
    return _db.batch((batch) {
      for (var i = 0; i < encounterAdversaryIds.length; i++) {
        batch.update(
          _db.encounterAdversaries,
          db.EncounterAdversariesCompanion(sortOrder: Value(i)),
          where: (t) => t.id.equals(encounterAdversaryIds[i]),
        );
      }
    });
  }

  Future<int> _nextSortOrder(String encounterId) async {
    final query = _db.selectOnly(_db.encounterAdversaries)
      ..addColumns([_db.encounterAdversaries.id.count()])
      ..where(_db.encounterAdversaries.encounterId.equals(encounterId));
    final count = await query
        .map((row) => row.read(_db.encounterAdversaries.id.count()) ?? 0)
        .getSingle();
    return count;
  }

  Future<int> _countForTemplate(String encounterId, String adversaryId) async {
    final query = _db.selectOnly(_db.encounterAdversaries)
      ..addColumns([_db.encounterAdversaries.id.count()])
      ..where(
        _db.encounterAdversaries.encounterId.equals(encounterId) &
            _db.encounterAdversaries.adversaryId.equals(adversaryId),
      );
    return query
        .map((row) => row.read(_db.encounterAdversaries.id.count()) ?? 0)
        .getSingle();
  }

  db.EncounterStatus _toDbStatus(EncounterStatus status) => switch (status) {
    EncounterStatus.prepared => db.EncounterStatus.prepared,
    EncounterStatus.active => db.EncounterStatus.active,
    EncounterStatus.completed => db.EncounterStatus.completed,
  };

  Encounter _toDomain(db.Encounter row) => Encounter(
    id: row.id,
    campaignId: row.campaignId,
    sessionId: row.sessionId,
    name: row.name,
    description: row.description,
    tier: row.tier,
    environmentId: row.environmentId,
    objectives: row.objectives,
    notes: row.notes,
    rewards: row.rewards,
    status: switch (row.status) {
      db.EncounterStatus.prepared => EncounterStatus.prepared,
      db.EncounterStatus.active => EncounterStatus.active,
      db.EncounterStatus.completed => EncounterStatus.completed,
    },
  );
}
