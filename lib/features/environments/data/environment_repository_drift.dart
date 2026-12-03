import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../data/db/app_database.dart' as db;
import '../../../data/db/tables/adversaries_table.dart' as db;
import '../../../shared/models/feat.dart';
import '../domain/environment.dart';
import '../domain/environment_repository.dart';

class EnvironmentRepositoryDrift implements EnvironmentRepository {
  EnvironmentRepositoryDrift(this._db);

  final db.AppDatabase _db;

  @override
  Stream<List<Environment>> watchLibraryForCampaign(
    String campaignId, {
    String locale = 'en',
  }) {
    final translationAlias = _db.alias(_db.environmentTranslations, 'tr');
    final query =
        _db.select(_db.environments).join([
          leftOuterJoin(
            translationAlias,
            translationAlias.environmentId.equalsExp(_db.environments.id) &
                translationAlias.locale.equals(locale),
          ),
        ])..where(
          _db.environments.campaignId.isNull() |
              _db.environments.campaignId.equals(campaignId),
        );
    query.where(_db.environments.isArchived.equals(false));

    return query.watch().map((rows) {
      final list = rows.map((row) {
        final envRow = row.readTable(_db.environments);
        final tr = row.readTableOrNull(translationAlias);
        return _toDomain(envRow, tr, activeLocale: locale);
      }).toList();
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return list;
    });
  }

  @override
  Stream<Environment?> watchById(String id, {String locale = 'en'}) {
    final translationAlias = _db.alias(_db.environmentTranslations, 'tr');
    final query = _db.select(_db.environments).join([
      leftOuterJoin(
        translationAlias,
        translationAlias.environmentId.equalsExp(_db.environments.id) &
            translationAlias.locale.equals(locale),
      ),
    ])..where(_db.environments.id.equals(id));

    return query.watchSingleOrNull().map((row) {
      if (row == null) return null;
      final envRow = row.readTable(_db.environments);
      final tr = row.readTableOrNull(translationAlias);
      return _toDomain(envRow, tr, activeLocale: locale);
    });
  }

  @override
  Future<Environment> createHomebrew({
    required String campaignId,
    required String name,
    int tier = 1,
    String type = '',
    String description = '',
    String locale = 'en',
    String sourceBook = 'homebrew',
  }) async {
    final id = const Uuid().v4();
    final row = await _db
        .into(_db.environments)
        .insertReturning(
          db.EnvironmentsCompanion.insert(
            id: Value(id),
            campaignId: Value(campaignId),
            name: name,
            tier: Value(tier),
            type: Value(type),
            description: Value(description),
            source: Value(db.AdversarySource.homebrew),
            sourceBook: Value(sourceBook),
            defaultLocale: Value(locale),
          ),
        );

    final translation = await _db
        .into(_db.environmentTranslations)
        .insertReturning(
          db.EnvironmentTranslationsCompanion.insert(
            environmentId: id,
            locale: locale,
            name: name,
            originalName: Value(name),
            type: Value(type),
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
    String? type,
    String? description,
    String? impulses,
    String? difficulty,
    String? potentialAdversaries,
    List<Feat>? feats,
  }) async {
    final existing = await (_db.select(
      _db.environments,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (existing == null) return;

    final targetLocale = locale ?? existing.defaultLocale;

    // Update parent table mechanics and fallback text
    await (_db.update(_db.environments)..where((t) => t.id.equals(id))).write(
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

    // Update translation row for targetLocale
    final existingTr =
        await (_db.select(_db.environmentTranslations)..where(
              (t) => t.environmentId.equals(id) & t.locale.equals(targetLocale),
            ))
            .getSingleOrNull();

    if (existingTr != null) {
      await (_db.update(_db.environmentTranslations)..where(
            (t) => t.environmentId.equals(id) & t.locale.equals(targetLocale),
          ))
          .write(
            db.EnvironmentTranslationsCompanion(
              name: name != null ? Value(name) : const Value.absent(),
              type: type != null ? Value(type) : const Value.absent(),
              description: description != null
                  ? Value(description)
                  : const Value.absent(),
              impulses: impulses != null
                  ? Value(impulses)
                  : const Value.absent(),
              potentialAdversaries: potentialAdversaries != null
                  ? Value(potentialAdversaries)
                  : const Value.absent(),
              featsJson: feats != null
                  ? Value(Feat.encodeList(feats))
                  : const Value.absent(),
            ),
          );
    } else {
      await _db
          .into(_db.environmentTranslations)
          .insert(
            db.EnvironmentTranslationsCompanion.insert(
              environmentId: id,
              locale: targetLocale,
              name: name ?? existing.name,
              originalName: Value(existing.name),
              type: Value(type ?? existing.type),
              description: Value(description ?? existing.description),
              impulses: Value(impulses ?? existing.impulses),
              potentialAdversaries: Value(
                potentialAdversaries ?? existing.potentialAdversaries,
              ),
              featsJson: Value(
                feats != null ? Feat.encodeList(feats) : existing.featsJson,
              ),
            ),
          );
    }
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
  Future<void> upsertBuiltin(
    Environment environment, {
    String locale = 'en',
  }) async {
    final existing = environment.id.isNotEmpty
        ? await (_db.select(
            _db.environments,
          )..where((t) => t.id.equals(environment.id))).getSingleOrNull()
        : await (_db.select(_db.environments)..where(
                (t) =>
                    t.campaignId.isNull() &
                    t.source.equalsValue(db.AdversarySource.builtin) &
                    t.name.equals(environment.name),
              ))
              .getSingleOrNull();

    final targetId = environment.id.isNotEmpty
        ? environment.id
        : (existing?.id ?? const Uuid().v4());

    final isDefaultLocale =
        locale == environment.defaultLocale || existing == null;

    if (existing == null) {
      await _db
          .into(_db.environments)
          .insert(
            db.EnvironmentsCompanion(
              id: Value(targetId),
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
              sourceBook: Value(environment.sourceBook),
              defaultLocale: Value(environment.defaultLocale),
            ),
          );
    } else if (isDefaultLocale) {
      await (_db.update(
        _db.environments,
      )..where((t) => t.id.equals(targetId))).write(
        db.EnvironmentsCompanion(
          name: Value(environment.name),
          tier: Value(environment.tier),
          type: Value(environment.type),
          description: Value(environment.description),
          impulses: Value(environment.impulses),
          difficulty: Value(environment.difficulty),
          potentialAdversaries: Value(environment.potentialAdversaries),
          featsJson: Value(Feat.encodeList(environment.feats)),
          sourceBook: Value(environment.sourceBook),
          defaultLocale: Value(environment.defaultLocale),
        ),
      );
    }

    // Upsert translation row for this locale
    await _db
        .into(_db.environmentTranslations)
        .insertOnConflictUpdate(
          db.EnvironmentTranslationsCompanion(
            environmentId: Value(targetId),
            locale: Value(locale),
            name: Value(environment.name),
            originalName: Value(
              environment.originalName.isNotEmpty
                  ? environment.originalName
                  : environment.name,
            ),
            type: Value(environment.type),
            description: Value(environment.description),
            impulses: Value(environment.impulses),
            potentialAdversaries: Value(environment.potentialAdversaries),
            featsJson: Value(Feat.encodeList(environment.feats)),
          ),
        );
  }

  Environment _toDomain(
    db.Environment row,
    db.EnvironmentTranslation? tr, {
    String activeLocale = 'en',
  }) => Environment(
    id: row.id,
    campaignId: row.campaignId,
    name: (tr != null && tr.name.isNotEmpty) ? tr.name : row.name,
    originalName: tr?.originalName ?? '',
    tier: row.tier,
    type: (tr != null && tr.type.isNotEmpty) ? tr.type : row.type,
    description: (tr != null && tr.description.isNotEmpty)
        ? tr.description
        : row.description,
    impulses: (tr != null && tr.impulses.isNotEmpty)
        ? tr.impulses
        : row.impulses,
    difficulty: row.difficulty,
    potentialAdversaries: (tr != null && tr.potentialAdversaries.isNotEmpty)
        ? tr.potentialAdversaries
        : row.potentialAdversaries,
    feats: tr != null
        ? Feat.listFromJsonString(tr.featsJson)
        : Feat.listFromJsonString(row.featsJson),
    source: switch (row.source) {
      db.AdversarySource.builtin => EnvironmentSource.builtin,
      db.AdversarySource.homebrew => EnvironmentSource.homebrew,
    },
    sourceBook: row.sourceBook,
    defaultLocale: row.defaultLocale,
    activeLocale: activeLocale,
    isFavorite: row.isFavorite,
    isArchived: row.isArchived,
  );
}
