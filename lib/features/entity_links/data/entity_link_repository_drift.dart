import 'package:drift/drift.dart';

import '../../../data/db/app_database.dart' as db;
import '../domain/entity_link.dart';
import '../domain/entity_link_repository.dart';

const _manualRelationLabel = 'manual';

class EntityLinkRepositoryDrift implements EntityLinkRepository {
  EntityLinkRepositoryDrift(this._db);

  final db.AppDatabase _db;

  @override
  Stream<List<EntityLink>> watchBacklinks(String targetType, String targetId) {
    final query = _db.select(_db.entityLinks)
      ..where(
        (t) => t.targetType.equals(targetType) & t.targetId.equals(targetId),
      );
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Stream<List<EntityLink>> watchOutgoingLinks(
    String sourceType,
    String sourceId,
  ) {
    final query = _db.select(_db.entityLinks)
      ..where(
        (t) => t.sourceType.equals(sourceType) & t.sourceId.equals(sourceId),
      );
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Stream<List<EntityLink>> watchAllForCampaign(String campaignId) {
    final query = _db.select(_db.entityLinks)
      ..where((t) => t.campaignId.equals(campaignId));
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Future<void> replaceLinksFrom({
    required String campaignId,
    required String sourceType,
    required String sourceId,
    required List<EntityRef> targets,
    String? relationLabel,
  }) {
    return _db.transaction(() async {
      await (_db.delete(_db.entityLinks)..where(
            (t) =>
                t.sourceType.equals(sourceType) &
                t.sourceId.equals(sourceId) &
                (relationLabel == null
                    ? t.relationLabel.isNull()
                    : t.relationLabel.equals(relationLabel)),
          ))
          .go();

      for (final target in targets) {
        await _db
            .into(_db.entityLinks)
            .insert(
              db.EntityLinksCompanion.insert(
                campaignId: campaignId,
                sourceType: sourceType,
                sourceId: sourceId,
                targetType: target.type,
                targetId: target.id,
                relationLabel: Value(relationLabel),
              ),
            );
      }
    });
  }

  @override
  Future<void> addLink({
    required String campaignId,
    required String sourceType,
    required String sourceId,
    required String targetType,
    required String targetId,
  }) async {
    final existing =
        await (_db.select(_db.entityLinks)..where(
              (t) =>
                  t.sourceType.equals(sourceType) &
                  t.sourceId.equals(sourceId) &
                  t.targetType.equals(targetType) &
                  t.targetId.equals(targetId),
            ))
            .getSingleOrNull();
    if (existing != null) return;

    await _db
        .into(_db.entityLinks)
        .insert(
          db.EntityLinksCompanion.insert(
            campaignId: campaignId,
            sourceType: sourceType,
            sourceId: sourceId,
            targetType: targetType,
            targetId: targetId,
            relationLabel: const Value(_manualRelationLabel),
          ),
        );
  }

  @override
  Future<void> removeLink(String linkId) {
    return (_db.delete(
      _db.entityLinks,
    )..where((t) => t.id.equals(linkId))).go();
  }

  EntityLink _toDomain(db.EntityLink row) => EntityLink(
    id: row.id,
    campaignId: row.campaignId,
    sourceType: row.sourceType,
    sourceId: row.sourceId,
    targetType: row.targetType,
    targetId: row.targetId,
    relationLabel: row.relationLabel,
  );
}
