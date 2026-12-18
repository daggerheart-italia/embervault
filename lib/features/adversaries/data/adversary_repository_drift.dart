import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../data/db/app_database.dart' as db;
import '../../../data/db/tables/adversaries_table.dart' as db;
import '../../../shared/models/feat.dart';
import '../domain/adversary.dart';
import '../domain/adversary_in_use_exception.dart';
import '../domain/adversary_repository.dart';

class AdversaryRepositoryDrift implements AdversaryRepository {
  AdversaryRepositoryDrift(this._db);

  final db.AppDatabase _db;

  @override
  Stream<List<Adversary>> watchLibraryForCampaign(
    String campaignId, {
    String locale = 'en',
  }) {
    final translationAlias = _db.alias(_db.adversaryTranslations, 'tr');
    final query =
        _db.select(_db.adversaries).join([
          leftOuterJoin(
            translationAlias,
            translationAlias.adversaryId.equalsExp(_db.adversaries.id) &
                translationAlias.locale.equals(locale),
          ),
        ])..where(
          _db.adversaries.campaignId.isNull() |
              _db.adversaries.campaignId.equals(campaignId),
        );
    query.where(_db.adversaries.isArchived.equals(false));

    return query.watch().map((rows) {
      final list = rows.map((row) {
        final adversaryRow = row.readTable(_db.adversaries);
        final tr = row.readTableOrNull(translationAlias);
        return _toDomain(adversaryRow, tr, activeLocale: locale);
      }).toList();
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return list;
    });
  }

  @override
  Stream<Adversary?> watchById(String id, {String locale = 'en'}) {
    final translationAlias = _db.alias(_db.adversaryTranslations, 'tr');
    final query = _db.select(_db.adversaries).join([
      leftOuterJoin(
        translationAlias,
        translationAlias.adversaryId.equalsExp(_db.adversaries.id) &
            translationAlias.locale.equals(locale),
      ),
    ])..where(_db.adversaries.id.equals(id));

    return query.watchSingleOrNull().map((row) {
      if (row == null) return null;
      final adversaryRow = row.readTable(_db.adversaries);
      final tr = row.readTableOrNull(translationAlias);
      return _toDomain(adversaryRow, tr, activeLocale: locale);
    });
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
    String locale = 'en',
    String sourceBook = 'homebrew',
  }) async {
    final id = const Uuid().v4();
    final row = await _db
        .into(_db.adversaries)
        .insertReturning(
          db.AdversariesCompanion.insert(
            id: Value(id),
            campaignId: Value(campaignId),
            name: name,
            tier: Value(tier),
            role: Value(role),
            description: Value(description),
            hpMax: Value(hpMax),
            stressMax: Value(stressMax),
            difficulty: Value(difficulty),
            source: Value(db.AdversarySource.homebrew),
            sourceBook: Value(sourceBook),
            defaultLocale: Value(locale),
          ),
        );

    final translation = await _db
        .into(_db.adversaryTranslations)
        .insertReturning(
          db.AdversaryTranslationsCompanion.insert(
            adversaryId: id,
            locale: locale,
            name: name,
            originalName: Value(name),
            role: Value(role),
            description: Value(description),
          ),
        );

    return _toDomain(row, translation, activeLocale: locale);
  }

  @override
  Future<void> update(
    String id, {
    String? locale,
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
  }) async {
    final existing = await (_db.select(
      _db.adversaries,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (existing == null) return;

    final targetLocale = locale ?? existing.defaultLocale;

    // Update parent table mechanics and fallback text
    await (_db.update(_db.adversaries)..where((t) => t.id.equals(id))).write(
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

    // Update translation row for targetLocale
    final existingTr =
        await (_db.select(_db.adversaryTranslations)..where(
              (t) => t.adversaryId.equals(id) & t.locale.equals(targetLocale),
            ))
            .getSingleOrNull();

    if (existingTr != null) {
      await (_db.update(_db.adversaryTranslations)..where(
            (t) => t.adversaryId.equals(id) & t.locale.equals(targetLocale),
          ))
          .write(
            db.AdversaryTranslationsCompanion(
              name: name != null ? Value(name) : const Value.absent(),
              role: role != null ? Value(role) : const Value.absent(),
              description: description != null
                  ? Value(description)
                  : const Value.absent(),
              motivesAndTactics: motivesAndTactics != null
                  ? Value(motivesAndTactics)
                  : const Value.absent(),
              attackName: attackName != null
                  ? Value(attackName)
                  : const Value.absent(),
              attackRange: attackRange != null
                  ? Value(attackRange)
                  : const Value.absent(),
              experience: experience != null
                  ? Value(experience)
                  : const Value.absent(),
              featsJson: feats != null
                  ? Value(Feat.encodeList(feats))
                  : const Value.absent(),
            ),
          );
    } else {
      await _db
          .into(_db.adversaryTranslations)
          .insert(
            db.AdversaryTranslationsCompanion.insert(
              adversaryId: id,
              locale: targetLocale,
              name: name ?? existing.name,
              originalName: Value(existing.name),
              role: Value(role ?? existing.role),
              description: Value(description ?? existing.description),
              motivesAndTactics: Value(
                motivesAndTactics ?? existing.motivesAndTactics,
              ),
              attackName: Value(attackName ?? existing.attackName),
              attackRange: Value(attackRange ?? existing.attackRange),
              experience: Value(experience ?? existing.experience),
              featsJson: Value(
                feats != null ? Feat.encodeList(feats) : existing.featsJson,
              ),
            ),
          );
    }
  }

  @override
  Future<void> setFavorite(String id, bool isFavorite) {
    return (_db.update(_db.adversaries)..where((t) => t.id.equals(id))).write(
      db.AdversariesCompanion(isFavorite: Value(isFavorite)),
    );
  }

  @override
  Future<void> delete(String id) => _db.transaction(() async {
    final used =
        await (_db.select(_db.encounterAdversaries)
              ..where((t) => t.adversaryId.equals(id))
              ..limit(1))
            .get();
    if (used.isNotEmpty) throw AdversaryInUseException(id);
    await (_db.delete(_db.adversaries)..where((t) => t.id.equals(id))).go();
  });

  @override
  Future<void> upsertBuiltin(
    Adversary adversary, {
    String locale = 'en',
  }) async {
    final existing = adversary.id.isNotEmpty
        ? await (_db.select(
            _db.adversaries,
          )..where((t) => t.id.equals(adversary.id))).getSingleOrNull()
        : await (_db.select(_db.adversaries)..where(
                (t) =>
                    t.campaignId.isNull() &
                    t.source.equalsValue(db.AdversarySource.builtin) &
                    t.name.equals(adversary.name),
              ))
              .getSingleOrNull();

    final targetId = adversary.id.isNotEmpty
        ? adversary.id
        : (existing?.id ?? const Uuid().v4());

    final isDefaultLocale =
        locale == adversary.defaultLocale || existing == null;

    if (existing == null) {
      await _db
          .into(_db.adversaries)
          .insert(
            db.AdversariesCompanion(
              id: Value(targetId),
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
              sourceBook: Value(adversary.sourceBook),
              defaultLocale: Value(adversary.defaultLocale),
            ),
          );
    } else if (isDefaultLocale) {
      await (_db.update(
        _db.adversaries,
      )..where((t) => t.id.equals(targetId))).write(
        db.AdversariesCompanion(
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
          sourceBook: Value(adversary.sourceBook),
          defaultLocale: Value(adversary.defaultLocale),
        ),
      );
    }

    // Upsert translation row for this locale
    await _db
        .into(_db.adversaryTranslations)
        .insertOnConflictUpdate(
          db.AdversaryTranslationsCompanion(
            adversaryId: Value(targetId),
            locale: Value(locale),
            name: Value(adversary.name),
            originalName: Value(
              adversary.originalName.isNotEmpty
                  ? adversary.originalName
                  : adversary.name,
            ),
            role: Value(adversary.role),
            description: Value(adversary.description),
            motivesAndTactics: Value(adversary.motivesAndTactics),
            attackName: Value(adversary.attackName),
            attackRange: Value(adversary.attackRange),
            experience: Value(adversary.experience),
            featsJson: Value(Feat.encodeList(adversary.feats)),
          ),
        );
  }

  Adversary _toDomain(
    db.Adversary row,
    db.AdversaryTranslation? tr, {
    String activeLocale = 'en',
  }) => Adversary(
    id: row.id,
    campaignId: row.campaignId,
    name: (tr != null && tr.name.isNotEmpty) ? tr.name : row.name,
    originalName: tr?.originalName ?? '',
    tier: row.tier,
    role: (tr != null && tr.role.isNotEmpty) ? tr.role : row.role,
    description: (tr != null && tr.description.isNotEmpty)
        ? tr.description
        : row.description,
    motivesAndTactics: (tr != null && tr.motivesAndTactics.isNotEmpty)
        ? tr.motivesAndTactics
        : row.motivesAndTactics,
    difficulty: row.difficulty,
    thresholds: row.thresholds,
    hpMax: row.hpMax,
    stressMax: row.stressMax,
    attackModifier: row.attackModifier,
    attackName: (tr != null && tr.attackName.isNotEmpty)
        ? tr.attackName
        : row.attackName,
    attackRange: (tr != null && tr.attackRange.isNotEmpty)
        ? tr.attackRange
        : row.attackRange,
    damage: row.damage,
    experience: (tr != null && tr.experience.isNotEmpty)
        ? tr.experience
        : row.experience,
    feats: tr != null
        ? Feat.listFromJsonString(tr.featsJson)
        : Feat.listFromJsonString(row.featsJson),
    source: switch (row.source) {
      db.AdversarySource.builtin => AdversarySource.builtin,
      db.AdversarySource.homebrew => AdversarySource.homebrew,
    },
    sourceBook: row.sourceBook,
    defaultLocale: row.defaultLocale,
    activeLocale: activeLocale,
    isFavorite: row.isFavorite,
    isArchived: row.isArchived,
  );
}
