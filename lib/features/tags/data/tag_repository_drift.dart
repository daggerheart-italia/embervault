import 'package:drift/drift.dart';

import '../../../data/db/app_database.dart' as db;
import '../domain/tag.dart';
import '../domain/tag_repository.dart';

class TagRepositoryDrift implements TagRepository {
  TagRepositoryDrift(this._db);

  final db.AppDatabase _db;

  @override
  Stream<List<Tag>> watchAllForCampaign(String campaignId) {
    final query = _db.select(_db.tags)
      ..where((t) => t.campaignId.equals(campaignId))
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Stream<List<Tag>> watchTagsForEntity(String entityType, String entityId) {
    final query =
        _db.select(_db.tags).join([
            innerJoin(
              _db.entityTags,
              _db.entityTags.tagId.equalsExp(_db.tags.id),
            ),
          ])
          ..where(
            _db.entityTags.entityType.equals(entityType) &
                _db.entityTags.entityId.equals(entityId),
          )
          ..orderBy([OrderingTerm.asc(_db.tags.name)]);

    return query.watch().map(
      (rows) => rows.map((row) => _toDomain(row.readTable(_db.tags))).toList(),
    );
  }

  @override
  Future<void> setTagsForEntity({
    required String campaignId,
    required String entityType,
    required String entityId,
    required List<String> tagNames,
  }) {
    final normalized = tagNames
        .map((name) => name.trim())
        .where((name) => name.isNotEmpty)
        .toSet()
        .toList();

    return _db.transaction(() async {
      await (_db.delete(_db.entityTags)..where(
            (t) =>
                t.entityType.equals(entityType) & t.entityId.equals(entityId),
          ))
          .go();

      for (final name in normalized) {
        final tagId = await _findOrCreateTag(campaignId, name);
        await _db
            .into(_db.entityTags)
            .insert(
              db.EntityTagsCompanion.insert(
                tagId: tagId,
                entityType: entityType,
                entityId: entityId,
              ),
            );
      }
    });
  }

  Future<String> _findOrCreateTag(String campaignId, String name) async {
    final existing =
        await (_db.select(_db.tags)..where(
              (t) => t.campaignId.equals(campaignId) & t.name.equals(name),
            ))
            .getSingleOrNull();
    if (existing != null) return existing.id;

    final created = await _db
        .into(_db.tags)
        .insertReturning(
          db.TagsCompanion.insert(campaignId: campaignId, name: name),
        );
    return created.id;
  }

  Tag _toDomain(db.Tag row) =>
      Tag(id: row.id, campaignId: row.campaignId, name: row.name);
}
