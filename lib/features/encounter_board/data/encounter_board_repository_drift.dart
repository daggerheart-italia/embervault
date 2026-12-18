import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../data/db/app_database.dart' as db;
import '../domain/encounter_board.dart';
import '../domain/encounter_board_repository.dart';

class EncounterBoardRepositoryDrift implements EncounterBoardRepository {
  EncounterBoardRepositoryDrift(this._db);
  final db.AppDatabase _db;

  Future<void> _campaign(String id) async {
    if (await (_db.select(
          _db.campaigns,
        )..where((t) => t.id.equals(id))).getSingleOrNull() ==
        null) {
      throw StateError('Campaign not found');
    }
  }

  @override
  Future<CanvasBoard> ensureStoryBoard(String campaignId) =>
      _db.transaction(() async {
        await _campaign(campaignId);
        final existing =
            await (_db.select(_db.canvasBoards)..where(
                  (t) =>
                      t.campaignId.equals(campaignId) & t.encounterId.isNull(),
                ))
                .getSingleOrNull();
        if (existing != null) {
          if (existing.id != storyBoardId(campaignId)) {
            throw StateError('Invalid Story Canvas identity');
          }
          return _board(existing);
        }
        final row = await _db
            .into(_db.canvasBoards)
            .insertReturning(
              db.CanvasBoardsCompanion.insert(
                id: Value(storyBoardId(campaignId)),
                campaignId: campaignId,
              ),
            );
        // Raw legacy insertions remain readable and are claimed on first use.
        await (_db.update(_db.canvasNodes)..where(
              (t) => t.campaignId.equals(campaignId) & t.boardId.isNull(),
            ))
            .write(db.CanvasNodesCompanion(boardId: Value(row.id)));
        return _board(row);
      });

  @override
  Future<CanvasBoard> ensureEncounterBoard(
    String campaignId,
    String encounterId,
  ) => _db.transaction(() async {
    final encounter = await (_db.select(
      _db.encounters,
    )..where((t) => t.id.equals(encounterId))).getSingleOrNull();
    if (encounter == null || encounter.campaignId != campaignId) {
      throw ArgumentError('Encounter does not belong to campaign');
    }
    final existing = await (_db.select(
      _db.canvasBoards,
    )..where((t) => t.encounterId.equals(encounterId))).getSingleOrNull();
    if (existing != null) {
      if (existing.campaignId != campaignId ||
          existing.id != encounterBoardId(encounterId)) {
        throw StateError('Invalid board ownership');
      }
      return _board(existing);
    }
    return _board(
      await _db
          .into(_db.canvasBoards)
          .insertReturning(
            db.CanvasBoardsCompanion.insert(
              id: Value(encounterBoardId(encounterId)),
              campaignId: campaignId,
              encounterId: Value(encounterId),
              title: Value(encounter.name),
            ),
          ),
    );
  });

  Future<db.CanvasBoardRow> _row(String id) async {
    final row = await (_db.select(
      _db.canvasBoards,
    )..where((t) => t.id.equals(id))).getSingle();
    if (row.encounterId != null) {
      final encounter = await (_db.select(
        _db.encounters,
      )..where((t) => t.id.equals(row.encounterId!))).getSingle();
      if (encounter.campaignId != row.campaignId) {
        throw StateError('Invalid board ownership');
      }
    }
    return row;
  }

  @override
  Future<CanvasBoard?> getById(String boardId) async {
    final row = await (_db.select(
      _db.canvasBoards,
    )..where((t) => t.id.equals(boardId))).getSingleOrNull();
    return row == null ? null : _board(row);
  }

  @override
  Stream<CanvasBoard?> watchById(String boardId) =>
      (_db.select(_db.canvasBoards)..where((t) => t.id.equals(boardId)))
          .watchSingleOrNull()
          .map((row) => row == null ? null : _board(row));
  @override
  Future<void> saveViewport(String boardId, BoardViewport viewport) => _update(
    boardId,
    db.CanvasBoardsCompanion(viewportJson: Value(viewport.toJson())),
  );
  @override
  Future<void> saveBudget(String boardId, Map<String, dynamic> budget) =>
      _update(
        boardId,
        db.CanvasBoardsCompanion(budgetJson: Value(encodeBoardJson(budget))),
      );
  @override
  Future<void> rename(String boardId, String title) {
    if (title.trim().length > 200) throw ArgumentError('Board title too long');
    return _update(
      boardId,
      db.CanvasBoardsCompanion(title: Value(title.trim())),
    );
  }

  Future<void> _update(String id, db.CanvasBoardsCompanion value) =>
      _db.transaction(() async {
        await _row(id);
        await (_db.update(_db.canvasBoards)..where((t) => t.id.equals(id)))
            .write(value.copyWith(updatedAt: Value(DateTime.now())));
      });
  @override
  Future<void> remove(String boardId) => _db.transaction(() async {
    await _row(boardId);
    await (_db.delete(
      _db.canvasBoards,
    )..where((t) => t.id.equals(boardId))).go();
  });

  @override
  Stream<List<EncounterMinionGroup>> watchMinionGroups(String encounterId) {
    final query =
        _db.select(_db.encounterMinionGroups).join([
            leftOuterJoin(
              _db.encounterMinionMembers,
              _db.encounterMinionMembers.groupId.equalsExp(
                _db.encounterMinionGroups.id,
              ),
            ),
          ])
          ..where(_db.encounterMinionGroups.encounterId.equals(encounterId))
          ..orderBy([
            OrderingTerm.asc(_db.encounterMinionGroups.id),
            OrderingTerm.asc(_db.encounterMinionMembers.sortOrder),
          ]);
    return query.watch().map((rows) {
      final groups = <String, db.EncounterMinionGroupRow>{};
      final members = <String, List<String>>{};
      for (final row in rows) {
        final group = row.readTable(_db.encounterMinionGroups);
        groups[group.id] = group;
        final member = row.readTableOrNull(_db.encounterMinionMembers);
        if (member != null) (members[group.id] ??= []).add(member.instanceId);
      }
      return [
        for (final group in groups.values)
          EncounterMinionGroup(
            id: group.id,
            encounterId: group.encounterId,
            title: group.title,
            instanceIds: List.unmodifiable(
              members[group.id] ?? const <String>[],
            ),
          ),
      ];
    });
  }

  @override
  Future<EncounterMinionGroup> saveMinionGroup({
    String? id,
    required String encounterId,
    required String title,
    required List<String> instanceIds,
  }) => _db.transaction(() async {
    if (title.trim().length > 200 ||
        instanceIds.isEmpty ||
        instanceIds.length > 1000 ||
        instanceIds.toSet().length != instanceIds.length) {
      throw ArgumentError('Invalid minion group');
    }
    await (_db.select(
      _db.encounters,
    )..where((t) => t.id.equals(encounterId))).getSingle();
    final groupId = id ?? const Uuid().v4();
    final old = await (_db.select(
      _db.encounterMinionGroups,
    )..where((t) => t.id.equals(groupId))).getSingleOrNull();
    if (old != null && old.encounterId != encounterId) {
      throw ArgumentError('Group belongs to another encounter');
    }
    final instances = await (_db.select(
      _db.encounterAdversaries,
    )..where((t) => t.id.isIn(instanceIds))).get();
    if (instances.length != instanceIds.length ||
        instances.any((row) => row.encounterId != encounterId)) {
      throw ArgumentError('Foreign or missing minion instance');
    }
    final existing = await (_db.select(
      _db.encounterMinionMembers,
    )..where((t) => t.instanceId.isIn(instanceIds))).get();
    if (existing.any((row) => row.groupId != groupId)) {
      throw ArgumentError('Instance already belongs to a minion group');
    }
    await _db
        .into(_db.encounterMinionGroups)
        .insertOnConflictUpdate(
          db.EncounterMinionGroupsCompanion.insert(
            id: Value(groupId),
            encounterId: encounterId,
            title: Value(title.trim()),
          ),
        );
    await (_db.delete(
      _db.encounterMinionMembers,
    )..where((t) => t.groupId.equals(groupId))).go();
    await _db.batch(
      (batch) => batch.insertAll(_db.encounterMinionMembers, [
        for (var index = 0; index < instanceIds.length; index++)
          db.EncounterMinionMembersCompanion.insert(
            groupId: groupId,
            instanceId: instanceIds[index],
            sortOrder: Value(index),
          ),
      ]),
    );
    return EncounterMinionGroup(
      id: groupId,
      encounterId: encounterId,
      title: title.trim(),
      instanceIds: List.unmodifiable(instanceIds),
    );
  });
  @override
  Future<void> removeMinionGroup(String id) => _db.transaction(() async {
    await (_db.delete(_db.canvasNodes)..where(
          (t) =>
              t.entityType.equals(minionGroupEntityType) &
              t.entityId.equals(id),
        ))
        .go();
    await (_db.delete(
      _db.encounterMinionGroups,
    )..where((t) => t.id.equals(id))).go();
  });

  @override
  Future<EncounterBudgetDraft?> getDraft(String id) async {
    final row = await (_db.select(
      _db.encounterBudgetDrafts,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _draft(row);
  }

  @override
  Stream<EncounterBudgetDraft?> watchDraft(String id) =>
      (_db.select(_db.encounterBudgetDrafts)..where((t) => t.id.equals(id)))
          .watchSingleOrNull()
          .map((row) => row == null ? null : _draft(row));
  @override
  Stream<List<EncounterBudgetDraft>> watchDrafts(String campaignId) =>
      (_db.select(_db.encounterBudgetDrafts)
            ..where(
              (t) => t.campaignId.equals(campaignId) & t.committedAt.isNull(),
            )
            ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
          .watch()
          .map((rows) => rows.map(_draft).toList());
  @override
  Future<EncounterBudgetDraft> saveDraft({
    String? id,
    required String campaignId,
    required Map<String, dynamic> payload,
  }) => _db.transaction(() async {
    final json = encodeBoardJson(payload);
    await _campaign(campaignId);
    final draftId = id ?? const Uuid().v4();
    final old = await (_db.select(
      _db.encounterBudgetDrafts,
    )..where((t) => t.id.equals(draftId))).getSingleOrNull();
    if (old != null &&
        (old.campaignId != campaignId || old.committedAt != null)) {
      throw StateError('Draft is foreign or already committed');
    }
    if (old == null) {
      await _db
          .into(_db.encounterBudgetDrafts)
          .insert(
            db.EncounterBudgetDraftsCompanion.insert(
              id: Value(draftId),
              campaignId: campaignId,
              payloadJson: Value(json),
            ),
          );
    } else {
      await (_db.update(
        _db.encounterBudgetDrafts,
      )..where((t) => t.id.equals(draftId))).write(
        db.EncounterBudgetDraftsCompanion(
          payloadJson: Value(json),
          updatedAt: Value(DateTime.now()),
        ),
      );
    }
    return (await getDraft(draftId))!;
  });
  @override
  Future<void> markDraftCommitted(String id, String encounterId) =>
      _db.transaction(() async {
        final draft = await (_db.select(
          _db.encounterBudgetDrafts,
        )..where((t) => t.id.equals(id))).getSingle();
        final encounter = await (_db.select(
          _db.encounters,
        )..where((t) => t.id.equals(encounterId))).getSingle();
        if (encounter.campaignId != draft.campaignId) {
          throw ArgumentError('Foreign encounter');
        }
        if (draft.committedAt != null) {
          if (draft.committedEncounterId != encounterId) {
            throw StateError('Draft has already been consumed');
          }
          return;
        }
        await (_db.update(
          _db.encounterBudgetDrafts,
        )..where((t) => t.id.equals(id))).write(
          db.EncounterBudgetDraftsCompanion(
            committedEncounterId: Value(encounterId),
            committedAt: Value(DateTime.now()),
            updatedAt: Value(DateTime.now()),
          ),
        );
      });
  @override
  Future<void> removeDraft(String id) async {
    // Consumed drafts are idempotency receipts, not editable disposable drafts.
    await (_db.delete(
      _db.encounterBudgetDrafts,
    )..where((t) => t.id.equals(id) & t.committedAt.isNull())).go();
  }

  CanvasBoard _board(db.CanvasBoardRow row) {
    Map<String, dynamic> budget;
    try {
      budget = decodeBoardJson(row.budgetJson);
    } catch (_) {
      budget = {};
    }
    return CanvasBoard(
      id: row.id,
      campaignId: row.campaignId,
      encounterId: row.encounterId,
      title: row.title,
      viewport: BoardViewport.fromJson(row.viewportJson),
      budget: Map.unmodifiable(budget),
    );
  }

  EncounterBudgetDraft _draft(db.EncounterBudgetDraftRow row) =>
      EncounterBudgetDraft(
        id: row.id,
        campaignId: row.campaignId,
        payload: Map.unmodifiable(decodeBoardJson(row.payloadJson)),
        committedEncounterId: row.committedEncounterId,
        committedAt: row.committedAt,
      );
}
