import 'dart:ui' show Offset;

import 'package:drift/drift.dart';

import '../../../data/db/app_database.dart' as db;
import '../../encounter_board/data/encounter_board_repository_drift.dart';
import '../../encounter_board/domain/encounter_board.dart';
import '../domain/canvas_node.dart';
import '../domain/canvas_repository.dart';

class CanvasRepositoryDrift implements CanvasRepository {
  CanvasRepositoryDrift(this._db);
  final db.AppDatabase _db;

  @override
  Stream<List<CanvasNode>> watchAllForCampaign(String campaignId) {
    final query = _db.select(_db.canvasNodes)
      ..where(
        (t) =>
            t.campaignId.equals(campaignId) &
            (t.boardId.equals(storyBoardId(campaignId)) | t.boardId.isNull()),
      );
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Stream<List<CanvasNode>> watchForBoard(String boardId) =>
      (_db.select(_db.canvasNodes)..where((t) => t.boardId.equals(boardId)))
          .watch()
          .map((rows) => rows.map(_toDomain).toList());

  Future<db.CanvasBoardRow> _scope(String campaignId, String? boardId) async {
    final resolved =
        boardId ??
        (await EncounterBoardRepositoryDrift(
          _db,
        ).ensureStoryBoard(campaignId)).id;
    final board = await (_db.select(
      _db.canvasBoards,
    )..where((t) => t.id.equals(resolved))).getSingleOrNull();
    if (board == null || board.campaignId != campaignId) {
      throw ArgumentError('Board does not belong to campaign');
    }
    if (board.encounterId != null) {
      final encounter = await (_db.select(
        _db.encounters,
      )..where((t) => t.id.equals(board.encounterId!))).getSingleOrNull();
      if (encounter == null || encounter.campaignId != campaignId) {
        throw ArgumentError('Invalid board encounter');
      }
    }
    return board;
  }

  Future<db.CanvasNode> _node(String id) async {
    final node = await (_db.select(
      _db.canvasNodes,
    )..where((t) => t.id.equals(id))).getSingle();
    await _scope(node.campaignId, node.boardId);
    return node;
  }

  /// Trust boundary used by campaign imports before preserving exact node IDs.
  Future<void> validateNode(CanvasNode node) async {
    validateBoardPoint(node.x, node.y);
    validateBoardSize(node.width, node.height);
    final board = await _scope(node.campaignId, node.boardId);
    await _target(board, node.entityType, node.entityId);
  }

  /// Missing targets intentionally survive as placeholders, but existing targets
  /// may never be borrowed from another campaign or encounter.
  Future<void> _target(
    db.CanvasBoardRow board,
    String? type,
    String? id,
  ) async {
    if (type == null || id == null) return;
    if (type == 'encounterAdversary') {
      final rows = await _db
          .customSelect(
            'SELECT e.campaign_id, e.id AS encounter_id FROM encounter_adversaries a JOIN encounters e ON e.id=a.encounter_id WHERE a.id=?',
            variables: [Variable.withString(id)],
          )
          .get();
      if (rows.isNotEmpty &&
          (rows.single.read<String>('campaign_id') != board.campaignId ||
              (board.encounterId != null &&
                  rows.single.read<String>('encounter_id') !=
                      board.encounterId))) {
        throw ArgumentError('Foreign encounter instance');
      }
      return;
    }
    if (type == minionGroupEntityType) {
      final rows = await _db
          .customSelect(
            'SELECT e.campaign_id,e.id AS encounter_id FROM encounter_minion_groups g JOIN encounters e ON e.id=g.encounter_id WHERE g.id=?',
            variables: [Variable.withString(id)],
          )
          .get();
      if (rows.isNotEmpty &&
          (rows.single.read<String>('campaign_id') != board.campaignId ||
              (board.encounterId != null &&
                  rows.single.read<String>('encounter_id') !=
                      board.encounterId))) {
        throw ArgumentError('Foreign minion group');
      }
      return;
    }
    final table = switch (type) {
      'note' => 'notes',
      'character' => 'characters',
      'encounter' => 'encounters',
      'npc' || 'location' || 'faction' => 'world_entries',
      'adversary' => 'adversaries',
      'environment' => 'environments',
      'map' => 'campaign_maps',
      'countdown' => 'countdowns',
      _ => null,
    };
    if (table == null) return;
    final rows = await _db
        .customSelect(
          'SELECT campaign_id FROM $table WHERE id=?',
          variables: [Variable.withString(id)],
        )
        .get();
    final owner = rows.isEmpty
        ? null
        : rows.single.readNullable<String>('campaign_id');
    if (owner != null && owner != board.campaignId) {
      throw ArgumentError('Foreign entity target');
    }
  }

  @override
  Future<CanvasNode> addEntityNode({
    required String campaignId,
    String? boardId,
    required String entityType,
    required String entityId,
    required double x,
    required double y,
  }) => _db.transaction(() async {
    validateBoardPoint(x, y);
    final board = await _scope(campaignId, boardId);
    await _target(board, entityType, entityId);
    final existing =
        await (_db.select(_db.canvasNodes)..where(
              (t) =>
                  t.campaignId.equals(campaignId) &
                  (t.boardId.equals(board.id) |
                      (board.encounterId == null
                          ? t.boardId.isNull()
                          : const Constant(false))) &
                  t.entityType.equals(entityType) &
                  t.entityId.equals(entityId),
            ))
            .get();
    if (existing.isNotEmpty) return _toDomain(existing.first);
    return _toDomain(
      await _db
          .into(_db.canvasNodes)
          .insertReturning(
            db.CanvasNodesCompanion.insert(
              campaignId: campaignId,
              boardId: Value(board.id),
              entityType: Value(entityType),
              entityId: Value(entityId),
              kind: const Value('entity'),
              x: Value(x),
              y: Value(y),
            ),
          ),
    );
  });

  Future<CanvasNode> _add({
    required String campaignId,
    required String? boardId,
    required double x,
    required double y,
    required String kind,
    String title = '',
    double width = 160,
    double height = 0,
  }) => _db.transaction(() async {
    validateBoardPoint(x, y);
    validateBoardSize(width, height);
    final board = await _scope(campaignId, boardId);
    return _toDomain(
      await _db
          .into(_db.canvasNodes)
          .insertReturning(
            db.CanvasNodesCompanion.insert(
              campaignId: campaignId,
              boardId: Value(board.id),
              kind: Value(kind),
              title: Value(title),
              width: Value(width),
              height: Value(height),
              x: Value(x),
              y: Value(y),
            ),
          ),
    );
  });

  @override
  Future<CanvasNode> addStickyNode({
    required String campaignId,
    String? boardId,
    required double x,
    required double y,
  }) => _add(
    campaignId: campaignId,
    boardId: boardId,
    x: x,
    y: y,
    kind: 'sticky',
  );
  @override
  Future<CanvasNode> addImageNode({
    required String campaignId,
    String? boardId,
    required double x,
    required double y,
  }) => _add(
    campaignId: campaignId,
    boardId: boardId,
    x: x,
    y: y,
    kind: 'image',
    width: 240,
    height: 160,
  );
  @override
  Future<CanvasNode> addGroupNode({
    required String campaignId,
    String? boardId,
    required double x,
    required double y,
    required String title,
  }) => _add(
    campaignId: campaignId,
    boardId: boardId,
    x: x,
    y: y,
    kind: 'group',
    title: title,
    width: 420,
    height: 280,
  );

  @override
  Future<void> restore(CanvasNode n) => _db.transaction(() async {
    validateBoardPoint(n.x, n.y);
    validateBoardSize(n.width, n.height);
    final board = await _scope(n.campaignId, n.boardId);
    await _target(board, n.entityType, n.entityId);
    final existing = await (_db.select(
      _db.canvasNodes,
    )..where((t) => t.id.equals(n.id))).getSingleOrNull();
    if (existing != null &&
        (existing.campaignId != n.campaignId ||
            (existing.boardId ?? storyBoardId(existing.campaignId)) !=
                board.id)) {
      throw ArgumentError('Cannot move a restored node between boards');
    }
    if (n.entityType != null && n.entityId != null) {
      final replacement =
          await (_db.select(_db.canvasNodes)
                ..where(
                  (t) =>
                      t.boardId.equals(board.id) &
                      t.entityType.equals(n.entityType!) &
                      t.entityId.equals(n.entityId!) &
                      t.id.equals(n.id).not(),
                )
                ..limit(1))
              .get();
      if (replacement.isNotEmpty) return; // Another pane already placed it.
    }
    await _db
        .into(_db.canvasNodes)
        .insertOnConflictUpdate(
          db.CanvasNodesCompanion.insert(
            id: Value(n.id),
            campaignId: n.campaignId,
            boardId: Value(board.id),
            locked: Value(n.locked),
            collapsed: Value(n.collapsed),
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
  });

  @override
  Future<void> moveMany(Map<String, Offset> positions) =>
      _db.transaction(() async {
        String? scope;
        for (final entry in positions.entries) {
          validateBoardPoint(entry.value.dx, entry.value.dy);
          final node = await _node(entry.key);
          if (node.locked) throw StateError('Node is locked');
          final current = node.boardId ?? storyBoardId(node.campaignId);
          if (scope != null && scope != current) {
            throw ArgumentError('Cannot move nodes across boards');
          }
          scope = current;
        }
        for (final entry in positions.entries) {
          await (_db.update(
            _db.canvasNodes,
          )..where((t) => t.id.equals(entry.key))).write(
            db.CanvasNodesCompanion(
              x: Value(entry.value.dx),
              y: Value(entry.value.dy),
            ),
          );
        }
      });
  @override
  Future<void> updateSize(String id, double width, double height) =>
      _db.transaction(() async {
        validateBoardSize(width, height);
        if ((await _node(id)).locked) throw StateError('Node is locked');
        await (_db.update(
          _db.canvasNodes,
        )..where((t) => t.id.equals(id))).write(
          db.CanvasNodesCompanion(width: Value(width), height: Value(height)),
        );
      });
  @override
  Future<void> updatePosition(String id, double x, double y) =>
      moveMany({id: Offset(x, y)});
  @override
  Future<void> updateTitle(String id, String title) =>
      _update(id, db.CanvasNodesCompanion(title: Value(title)));
  @override
  Future<void> updateStickyText(String id, String text) =>
      _update(id, db.CanvasNodesCompanion(stickyText: Value(text)));
  @override
  Future<void> updatePresentation(String id, {bool? locked, bool? collapsed}) =>
      _update(
        id,
        db.CanvasNodesCompanion(
          locked: locked == null ? const Value.absent() : Value(locked),
          collapsed: collapsed == null
              ? const Value.absent()
              : Value(collapsed),
        ),
      );
  Future<void> _update(String id, db.CanvasNodesCompanion value) =>
      _db.transaction(() async {
        await _node(id);
        await (_db.update(
          _db.canvasNodes,
        )..where((t) => t.id.equals(id))).write(value);
      });
  @override
  Future<void> removeNode(String id) => _db.transaction(() async {
    final existing = await (_db.select(
      _db.canvasNodes,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (existing == null) return;
    await _scope(existing.campaignId, existing.boardId);
    await (_db.delete(_db.canvasNodes)..where((t) => t.id.equals(id))).go();
  });

  CanvasNode _toDomain(db.CanvasNode row) => CanvasNode(
    id: row.id,
    campaignId: row.campaignId,
    boardId: row.boardId,
    locked: row.locked,
    collapsed: row.collapsed,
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
