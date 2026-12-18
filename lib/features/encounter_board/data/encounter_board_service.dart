import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/db/app_database.dart' as db;
import '../../../data/db/database_provider.dart';
import '../../encounters/data/encounter_repository_drift.dart';
import '../../story_canvas/data/canvas_repository_drift.dart';
import '../domain/encounter_board.dart';
import 'encounter_board_repository_drift.dart';

final encounterBoardServiceProvider = Provider<EncounterBoardService>(
  (ref) => EncounterBoardService(ref.watch(appDatabaseProvider)),
);

/// Coordinates initial placement and runtime duplication in one database
/// transaction. Opening an existing board never repopulates removed cards.
class EncounterBoardService {
  EncounterBoardService(this._db);
  final db.AppDatabase _db;

  Future<CanvasBoard> open(String campaignId, String encounterId) =>
      _db.transaction(() async {
        final repository = EncounterBoardRepositoryDrift(_db);
        final existed = await repository.getById(encounterBoardId(encounterId));
        final board = await repository.ensureEncounterBoard(
          campaignId,
          encounterId,
        );
        if (existed == null) {
          await _place(board);
          final nodes = await (_db.select(
            _db.canvasNodes,
          )..where((t) => t.boardId.equals(board.id))).get();
          if (nodes.isNotEmpty) {
            final columns = nodes.length < 3 ? nodes.length : 3;
            await repository.saveViewport(
              board.id,
              BoardViewport(
                x: 60 + (columns - 1) * 200 + 180,
                y: 60 + ((nodes.length - 1) ~/ 3) * 330 + 310,
                scale: 0.75,
              ),
            );
          }
        }
        return (await repository.getById(board.id))!;
      });

  Future<void> placeUnplaced(
    String campaignId,
    String encounterId, {
    Set<String>? instanceIds,
  }) => _db.transaction(() async {
    final board = await EncounterBoardRepositoryDrift(
      _db,
    ).ensureEncounterBoard(campaignId, encounterId);
    await _place(board, only: instanceIds);
  });

  Future<Set<String>> instanceIds(String encounterId) async => {
    for (final row in await (_db.select(
      _db.encounterAdversaries,
    )..where((t) => t.encounterId.equals(encounterId))).get())
      row.id,
  };

  Future<void> duplicateAndPlace(
    String campaignId,
    String encounterId,
    String instanceId,
  ) => _db.transaction(() async {
    await EncounterBoardRepositoryDrift(
      _db,
    ).ensureEncounterBoard(campaignId, encounterId);
    final source = await (_db.select(
      _db.encounterAdversaries,
    )..where((t) => t.id.equals(instanceId))).getSingle();
    if (source.encounterId != encounterId) {
      throw ArgumentError('Foreign encounter instance');
    }
    final before = await instanceIds(encounterId);
    await EncounterRepositoryDrift(_db).duplicateAdversary(instanceId);
    final added = (await instanceIds(encounterId)).difference(before);
    final member = await (_db.select(
      _db.encounterMinionMembers,
    )..where((t) => t.instanceId.equals(instanceId))).getSingleOrNull();
    if (member != null) {
      final group = await (_db.select(
        _db.encounterMinionGroups,
      )..where((t) => t.id.equals(member.groupId))).getSingle();
      final members =
          await (_db.select(_db.encounterMinionMembers)
                ..where((t) => t.groupId.equals(group.id))
                ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
              .get();
      await EncounterBoardRepositoryDrift(_db).saveMinionGroup(
        id: group.id,
        encounterId: encounterId,
        title: group.title,
        instanceIds: [...members.map((m) => m.instanceId), ...added],
      );
    }
    await placeUnplaced(campaignId, encounterId, instanceIds: added);
  });

  Future<String?> instanceDestination(
    String campaignId,
    String instanceId,
  ) async {
    final rows = await _db
        .customSelect(
          '''SELECT e.id FROM encounter_adversaries a
      JOIN encounters e ON e.id=a.encounter_id WHERE a.id=? AND e.campaign_id=?''',
          variables: [
            Variable.withString(instanceId),
            Variable.withString(campaignId),
          ],
        )
        .get();
    if (rows.isEmpty) return null;
    final member = await (_db.select(
      _db.encounterMinionMembers,
    )..where((t) => t.instanceId.equals(instanceId))).getSingleOrNull();
    final id = rows.single.read<String>('id');
    final grouped =
        member != null &&
        await (_db.select(_db.canvasNodes)..where(
                  (t) =>
                      t.boardId.equals(encounterBoardId(id)) &
                      t.entityType.equals(minionGroupEntityType) &
                      t.entityId.equals(member.groupId),
                ))
                .getSingleOrNull() !=
            null;
    return '/campaigns/$campaignId/encounters/$id/board?focusId=${Uri.encodeQueryComponent(grouped ? member.groupId : instanceId)}';
  }

  Future<String?> groupDestination(String campaignId, String groupId) async {
    final rows = await _db
        .customSelect(
          '''SELECT e.id FROM encounter_minion_groups g
      JOIN encounters e ON e.id=g.encounter_id WHERE g.id=? AND e.campaign_id=?''',
          variables: [
            Variable.withString(groupId),
            Variable.withString(campaignId),
          ],
        )
        .get();
    if (rows.isEmpty) return null;
    return '/campaigns/$campaignId/encounters/${rows.single.read<String>('id')}/board?focusId=${Uri.encodeQueryComponent(groupId)}';
  }

  Future<void> _place(CanvasBoard board, {Set<String>? only}) async {
    final encounterId = board.encounterId!;
    final encounter = await (_db.select(
      _db.encounters,
    )..where((t) => t.id.equals(encounterId))).getSingle();
    final nodes = await (_db.select(
      _db.canvasNodes,
    )..where((t) => t.boardId.equals(board.id))).get();
    final instances =
        await (_db.select(_db.encounterAdversaries)
              ..where((t) => t.encounterId.equals(encounterId))
              ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
            .get();
    final groups = await (_db.select(
      _db.encounterMinionGroups,
    )..where((t) => t.encounterId.equals(encounterId))).get();
    final groupIds = groups.map((group) => group.id).toSet();
    final memberships = groupIds.isEmpty
        ? <db.EncounterMinionMemberRow>[]
        : await (_db.select(
            _db.encounterMinionMembers,
          )..where((t) => t.groupId.isIn(groupIds))).get();
    final placed = {
      for (final node in nodes)
        if (node.entityType == 'encounterAdversary') node.entityId,
    };
    for (final member in memberships) {
      if (nodes.any(
        (node) =>
            node.entityType == minionGroupEntityType &&
            node.entityId == member.groupId,
      )) {
        placed.add(member.instanceId);
      }
    }
    var index = nodes.length;
    final canvas = CanvasRepositoryDrift(_db);
    Future<void> put(String type, String id) async {
      final node = await canvas.addEntityNode(
        campaignId: board.campaignId,
        boardId: board.id,
        entityType: type,
        entityId: id,
        x: 60 + (index % 3) * 400,
        y: 60 + (index ~/ 3) * 660,
      );
      await canvas.updateSize(node.id, 360, 620);
      index++;
    }

    for (final group in groups) {
      final members = memberships
          .where((member) => member.groupId == group.id)
          .map((member) => member.instanceId)
          .toSet();
      if (members.isEmpty ||
          members.any(placed.contains) ||
          (only != null && !members.every(only.contains))) {
        continue;
      }
      await put(minionGroupEntityType, group.id);
      placed.addAll(members);
    }
    for (final instance in instances) {
      if (!placed.contains(instance.id) &&
          (only == null || only.contains(instance.id))) {
        await put('encounterAdversary', instance.id);
        placed.add(instance.id);
      }
    }
    if (only == null &&
        encounter.environmentId != null &&
        !nodes.any(
          (node) =>
              node.entityType == 'environment' &&
              node.entityId == encounter.environmentId,
        )) {
      await put('environment', encounter.environmentId!);
    }
  }
}
