import 'package:drift/drift.dart';

import '../../../data/db/app_database.dart' as db;
import '../../../data/db/tables/encounters_table.dart' as db;
import '../../../shared/models/feat.dart';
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
    final englishTr = _db.alias(_db.adversaryTranslations, 'tr_english');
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
            leftOuterJoin(
              englishTr,
              englishTr.adversaryId.equalsExp(_db.adversaries.id) &
                  englishTr.locale.equals('en'),
            ),
          ])
          ..where(_db.encounterAdversaries.encounterId.equals(encounterId))
          ..orderBy([OrderingTerm.asc(_db.encounterAdversaries.sortOrder)]);

    return query.watch().map((rows) {
      // Per-template copy counters, computed over the whole encounter in
      // sort order so a clone is labelled with its 1-based position among
      // all instances sharing the same adversaryId.
      final totalByTemplate = <String, int>{};
      for (final row in rows) {
        final id = row.readTable(_db.encounterAdversaries).adversaryId;
        totalByTemplate[id] = (totalByTemplate[id] ?? 0) + 1;
      }
      final seenByTemplate = <String, int>{};

      final list = rows.map((row) {
        final instance = row.readTable(_db.encounterAdversaries);
        final template = row.readTable(_db.adversaries);
        final active = row.readTableOrNull(activeTr);
        final fallback = row.readTableOrNull(defaultTr);
        final english = row.readTableOrNull(englishTr);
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
        final displayName = instance.customName ?? resolvedName;

        final seen = (seenByTemplate[instance.adversaryId] ?? 0) + 1;
        seenByTemplate[instance.adversaryId] = seen;

        return EncounterAdversaryView(
          id: instance.id,
          encounterId: instance.encounterId,
          adversaryId: instance.adversaryId,
          displayName: displayName,
          copyIndex: seen,
          copyCount: totalByTemplate[instance.adversaryId] ?? 1,
          role: resolvedRole,
          hpMax: template.hpMax,
          stressMax: template.stressMax,
          currentHp: instance.currentHp,
          currentStress: instance.currentStress,
          isDefeated: instance.isDefeated,
          sortOrder: instance.sortOrder,
          tier: template.tier,
          difficulty: template.difficulty,
          thresholds: template.thresholds,
          attackModifier: template.attackModifier,
          attackName: _resolveText(
            active?.attackName,
            fallback?.attackName,
            template.attackName,
          ),
          attackRange: _resolveText(
            active?.attackRange,
            fallback?.attackRange,
            template.attackRange,
          ),
          damage: template.damage,
          experience: _resolveText(
            active?.experience,
            fallback?.experience,
            template.experience,
          ),
          description: _resolveText(
            active?.description,
            fallback?.description,
            template.description,
          ),
          motivesAndTactics: _resolveText(
            active?.motivesAndTactics,
            fallback?.motivesAndTactics,
            template.motivesAndTactics,
          ),
          sourceRole: _resolveText(english?.role, null, template.role),
          sourceBook: template.sourceBook,
          feats: List.unmodifiable(
            Feat.listFromJsonString(
              (active ?? fallback)?.featsJson ?? template.featsJson,
            ),
          ),
        );
      }).toList();
      return list;
    });
  }

  /// Active-locale text first, then the entity's default locale, then the
  /// language-independent parent column.
  String _resolveText(String? active, String? fallback, String parent) {
    if (active != null && active.isNotEmpty) return active;
    if (fallback != null && fallback.isNotEmpty) return fallback;
    return parent;
  }

  @override
  Future<void> addAdversary(String encounterId, String adversaryId) =>
      _db.transaction(() async {
        final encounter = await (_db.select(
          _db.encounters,
        )..where((t) => t.id.equals(encounterId))).getSingle();
        final template = await (_db.select(
          _db.adversaries,
        )..where((t) => t.id.equals(adversaryId))).getSingle();
        if (template.campaignId != null &&
            template.campaignId != encounter.campaignId) {
          throw ArgumentError('Adversary does not belong to this campaign');
        }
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
      });

  @override
  Future<void> duplicateAdversary(String encounterAdversaryId) =>
      _db.transaction(() async {
        final source = await (_db.select(
          _db.encounterAdversaries,
        )..where((t) => t.id.equals(encounterAdversaryId))).getSingle();
        final template = await (_db.select(
          _db.adversaries,
        )..where((t) => t.id.equals(source.adversaryId))).getSingle();
        final nextOrder = await _nextSortOrder(source.encounterId);

        await _db
            .into(_db.encounterAdversaries)
            .insert(
              db.EncounterAdversariesCompanion.insert(
                encounterId: source.encounterId,
                adversaryId: source.adversaryId,
                // No customName: clones are told apart at read time by a
                // per-template copy counter (watchAdversaries), so the name
                // keeps following the active locale. customName stays free for
                // explicit reskin overrides.
                currentHp: Value(template.hpMax),
                currentStress: const Value(0),
                sortOrder: Value(nextOrder),
              ),
            );
      });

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
  ) => _db.transaction(() async {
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
  });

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
  ) => _db.transaction(() async {
    if (encounterAdversaryIds.toSet().length != encounterAdversaryIds.length) {
      throw ArgumentError('Duplicate encounter instances');
    }
    await (_db.select(
      _db.encounters,
    )..where((t) => t.id.equals(encounterId))).getSingle();
    final instances = await (_db.select(
      _db.encounterAdversaries,
    )..where((t) => t.id.isIn(encounterAdversaryIds))).get();
    if (instances.length != encounterAdversaryIds.length ||
        instances.any((row) => row.encounterId != encounterId)) {
      throw ArgumentError('Foreign or missing encounter instance');
    }
    await _db.batch((batch) {
      for (var i = 0; i < encounterAdversaryIds.length; i++) {
        batch.update(
          _db.encounterAdversaries,
          db.EncounterAdversariesCompanion(sortOrder: Value(i)),
          where: (t) =>
              t.encounterId.equals(encounterId) &
              t.id.equals(encounterAdversaryIds[i]),
        );
      }
    });
  });

  Future<int> _nextSortOrder(String encounterId) async {
    final maximum = _db.encounterAdversaries.sortOrder.max();
    final query = _db.selectOnly(_db.encounterAdversaries)
      ..addColumns([maximum])
      ..where(_db.encounterAdversaries.encounterId.equals(encounterId));
    final last = await query.map((row) => row.read(maximum) ?? -1).getSingle();
    return last + 1;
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
