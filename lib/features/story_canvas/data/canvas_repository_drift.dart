import 'package:drift/drift.dart';

import '../../../data/db/app_database.dart' as db;
import '../domain/canvas_node.dart';
import '../domain/canvas_repository.dart';

class CanvasRepositoryDrift implements CanvasRepository {
  CanvasRepositoryDrift(this._db);

  final db.AppDatabase _db;

  @override
  Stream<List<CanvasNode>> watchAllForCampaign(String campaignId) {
    final query = _db.select(_db.canvasNodes)
      ..where((t) => t.campaignId.equals(campaignId));
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Future<CanvasNode> addEntityNode({
    required String campaignId,
    required String entityType,
    required String entityId,
    required double x,
    required double y,
  }) async {
    final existing =
        await (_db.select(_db.canvasNodes)..where(
              (t) =>
                  t.campaignId.equals(campaignId) &
                  t.entityType.equals(entityType) &
                  t.entityId.equals(entityId),
            ))
            .getSingleOrNull();
    if (existing != null) return _toDomain(existing);

    final row = await _db
        .into(_db.canvasNodes)
        .insertReturning(
          db.CanvasNodesCompanion.insert(
            campaignId: campaignId,
            entityType: Value(entityType),
            entityId: Value(entityId),
            x: Value(x),
            y: Value(y),
          ),
        );
    return _toDomain(row);
  }

  @override
  Future<CanvasNode> addStickyNode({
    required String campaignId,
    required double x,
    required double y,
  }) async {
    final row = await _db
        .into(_db.canvasNodes)
        .insertReturning(
          db.CanvasNodesCompanion.insert(
            campaignId: campaignId,
            x: Value(x),
            y: Value(y),
          ),
        );
    return _toDomain(row);
  }

  @override
  Future<void> updatePosition(String id, double x, double y) {
    return (_db.update(_db.canvasNodes)..where((t) => t.id.equals(id))).write(
      db.CanvasNodesCompanion(x: Value(x), y: Value(y)),
    );
  }

  @override
  Future<void> updateStickyText(String id, String text) {
    return (_db.update(_db.canvasNodes)..where((t) => t.id.equals(id))).write(
      db.CanvasNodesCompanion(stickyText: Value(text)),
    );
  }

  @override
  Future<void> removeNode(String id) {
    return (_db.delete(_db.canvasNodes)..where((t) => t.id.equals(id))).go();
  }

  CanvasNode _toDomain(db.CanvasNode row) => CanvasNode(
    id: row.id,
    campaignId: row.campaignId,
    entityType: row.entityType,
    entityId: row.entityId,
    stickyText: row.stickyText,
    x: row.x,
    y: row.y,
  );
}
