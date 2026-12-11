import 'dart:ui' show Offset;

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
            kind: const Value('entity'),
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
  Future<CanvasNode> addImageNode({
    required String campaignId,
    required double x,
    required double y,
  }) async => _toDomain(
    await _db
        .into(_db.canvasNodes)
        .insertReturning(
          db.CanvasNodesCompanion.insert(
            campaignId: campaignId,
            kind: const Value('image'),
            width: const Value(240),
            height: const Value(160),
            x: Value(x),
            y: Value(y),
          ),
        ),
  );

  @override
  Future<CanvasNode> addGroupNode({
    required String campaignId,
    required double x,
    required double y,
    required String title,
  }) async => _toDomain(
    await _db
        .into(_db.canvasNodes)
        .insertReturning(
          db.CanvasNodesCompanion.insert(
            campaignId: campaignId,
            kind: const Value('group'),
            title: Value(title),
            width: const Value(420),
            height: const Value(280),
            x: Value(x),
            y: Value(y),
          ),
        ),
  );

  @override
  Future<void> restore(CanvasNode n) async {
    await _db
        .into(_db.canvasNodes)
        .insertOnConflictUpdate(
          db.CanvasNodesCompanion.insert(
            id: Value(n.id),
            campaignId: n.campaignId,
            entityType: Value(n.entityType),
            entityId: Value(n.entityId),
            stickyText: Value(n.stickyText),
            kind: Value(n.kind.name),
            title: Value(n.title),
            width: Value(n.width),
            height: Value(n.height),
            x: Value(n.x),
            y: Value(n.y),
          ),
        );
  }

  @override
  Future<void> moveMany(Map<String, Offset> positions) =>
      _db.transaction(() async {
        for (final e in positions.entries) {
          await updatePosition(e.key, e.value.dx, e.value.dy);
        }
      });

  @override
  Future<void> updateSize(String id, double width, double height) {
    return (_db.update(_db.canvasNodes)..where((t) => t.id.equals(id))).write(
      db.CanvasNodesCompanion(width: Value(width), height: Value(height)),
    );
  }

  @override
  Future<void> updateTitle(String id, String title) {
    return (_db.update(_db.canvasNodes)..where((t) => t.id.equals(id))).write(
      db.CanvasNodesCompanion(title: Value(title)),
    );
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
    kind: CanvasNodeKind.values.byName(row.kind),
    title: row.title,
    width: row.width,
    height: row.height,
  );
}
