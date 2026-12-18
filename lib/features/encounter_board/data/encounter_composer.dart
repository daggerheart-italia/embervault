import 'package:drift/drift.dart';

import '../../../core/constants/entity_types.dart';
import '../../../data/db/app_database.dart' as db;
import '../../encounters/data/encounter_repository_drift.dart';
import '../../story_canvas/data/canvas_repository_drift.dart';
import '../domain/battle_points.dart';
import '../domain/encounter_board.dart';
import 'encounter_board_repository_drift.dart';

enum EncounterCompositionError {
  draftMissing,
  foreignDraft,
  invalidDraft,
  emptyEncounter,
  unknownCost,
  overBudget,
  missingTemplate,
  foreignTemplate,
  archivedTemplate,
  invalidTemplate,
  staleSelection,
  missingEnvironment,
  foreignEnvironment,
  archivedEnvironment,
  consumedDraft,
}

class EncounterCompositionException implements Exception {
  EncounterCompositionException(
    this.code, {
    Iterable<String> lineIds = const [],
  }) : lineIds = List.unmodifiable(lineIds);
  final EncounterCompositionError code;
  final List<String> lineIds;

  @override
  String toString() => 'EncounterCompositionException(${code.name})';
}

class EncounterCompositionResult {
  EncounterCompositionResult({
    required this.encounterId,
    required this.boardId,
    required Iterable<String> instanceIds,
    required Iterable<String> minionGroupIds,
    required this.reused,
  }) : instanceIds = List.unmodifiable(instanceIds),
       minionGroupIds = List.unmodifiable(minionGroupIds);

  final String encounterId, boardId;
  final List<String> instanceIds, minionGroupIds;
  final bool reused;
}

/// A saved draft is a single-use creation request. Its receipt and every row
/// created below commit together; retries never regenerate damaged instances.
/// Rules are specified in docs/ENCOUNTER_BOARD_RULES.md and ADR-018.
class EncounterComposerService {
  EncounterComposerService(this._db);
  final db.AppDatabase _db;

  Future<EncounterCompositionResult> compose({
    required String campaignId,
    required String draftId,
    bool allowOverBudget = false,
  }) => _db.transaction(() async {
    final draft = await (_db.select(
      _db.encounterBudgetDrafts,
    )..where((t) => t.id.equals(draftId))).getSingleOrNull();
    if (draft == null) {
      throw EncounterCompositionException(
        EncounterCompositionError.draftMissing,
      );
    }
    if (draft.campaignId != campaignId) {
      throw EncounterCompositionException(
        EncounterCompositionError.foreignDraft,
      );
    }
    if (draft.committedAt != null) {
      return _reusedResult(campaignId, draft.committedEncounterId);
    }
    if (draft.committedEncounterId != null) {
      throw EncounterCompositionException(
        EncounterCompositionError.invalidDraft,
      );
    }

    final BattlePlan plan;
    try {
      plan = BattlePlan.fromJson(decodeBoardJson(draft.payloadJson));
    } on FormatException {
      throw EncounterCompositionException(
        EncounterCompositionError.invalidDraft,
      );
    } on ArgumentError {
      throw EncounterCompositionException(
        EncounterCompositionError.invalidDraft,
      );
    }
    final budget = plan.calculate();
    if (budget.selectedQuantity == 0) {
      throw EncounterCompositionException(
        EncounterCompositionError.emptyEncounter,
      );
    }
    if (!budget.isComplete) {
      throw EncounterCompositionException(
        EncounterCompositionError.unknownCost,
        lineIds: budget.unknownCostLineIds,
      );
    }
    if (!budget.canCompose) {
      throw EncounterCompositionException(
        EncounterCompositionError.invalidDraft,
      );
    }
    if (budget.overBudget && !allowOverBudget) {
      throw EncounterCompositionException(EncounterCompositionError.overBudget);
    }

    final selected = plan.lines.where((line) => line.quantity > 0).toList();
    final templates = await _validateSelections(campaignId, selected);
    await _validateEnvironment(campaignId, plan.environmentId);

    final encounters = EncounterRepositoryDrift(_db);
    final boards = EncounterBoardRepositoryDrift(_db);
    final canvas = CanvasRepositoryDrift(_db);
    final encounter = await encounters.create(
      campaignId: campaignId,
      name: plan.name.trim(),
    );
    await encounters.update(encounter.id, tier: plan.tier);
    if (plan.environmentId != null) {
      await encounters.setEnvironment(encounter.id, plan.environmentId);
    }

    // The existing write path initializes maximum remaining HP, zero marked
    // Stress and contiguous sort order. Read the actual rows once afterwards.
    for (final line in selected) {
      for (var index = 0; index < line.quantity; index++) {
        await encounters.addAdversary(encounter.id, line.adversaryId);
      }
    }
    final instances =
        await (_db.select(_db.encounterAdversaries)
              ..where((t) => t.encounterId.equals(encounter.id))
              ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
            .get();
    if (instances.length != budget.selectedQuantity) {
      throw StateError('Incomplete encounter composition');
    }

    final board = await boards.ensureEncounterBoard(campaignId, encounter.id);
    final groupIds = <String>[];
    final placementTargets = <({String type, String id})>[];
    final compositionLines = <Map<String, dynamic>>[];
    var offset = 0;
    for (final line in selected) {
      final ids = instances
          .sublist(offset, offset + line.quantity)
          .map((instance) => instance.id)
          .toList();
      offset += line.quantity;
      if (line.customName != null) {
        await (_db.update(
          _db.encounterAdversaries,
        )..where((t) => t.id.isIn(ids))).write(
          db.EncounterAdversariesCompanion(customName: Value(line.customName)),
        );
      }
      String? groupId;
      if (line.role == BattleRole.minion) {
        final title =
            line.customName ??
            (line.displayName.trim().isNotEmpty
                ? line.displayName.trim()
                : templates[line.adversaryId]!.name);
        final group = await boards.saveMinionGroup(
          encounterId: encounter.id,
          title: title,
          instanceIds: ids,
        );
        groupId = group.id;
        groupIds.add(group.id);
        placementTargets.add((type: minionGroupEntityType, id: group.id));
      } else {
        placementTargets.addAll(
          ids.map((id) => (type: EntityTypes.encounterAdversary, id: id)),
        );
      }
      compositionLines.add({
        'lineId': line.id,
        'instanceIds': ids,
        'groupId': ?groupId,
      });
    }

    for (var index = 0; index < placementTargets.length; index++) {
      final target = placementTargets[index];
      final node = await canvas.addEntityNode(
        campaignId: campaignId,
        boardId: board.id,
        entityType: target.type,
        entityId: target.id,
        x: 40 + (index % 3) * 420.0,
        y: 40 + (index ~/ 3) * 580.0,
      );
      await canvas.updateSize(node.id, 380, 540);
    }

    await boards.saveBudget(board.id, {
      ...plan.toJson(),
      'composition': {
        'draftId': draft.id,
        'createdAt': DateTime.now().toUtc().toIso8601String(),
        'base': budget.base,
        'adjustedBudget': budget.adjustedBudget,
        'spent': budget.spent,
        'remaining': budget.remaining,
        'overBudgetConfirmed': budget.overBudget && allowOverBudget,
        'lines': compositionLines,
      },
    });
    await boards.markDraftCommitted(draft.id, encounter.id);
    return EncounterCompositionResult(
      encounterId: encounter.id,
      boardId: board.id,
      instanceIds: instances.map((instance) => instance.id),
      minionGroupIds: groupIds..sort(),
      reused: false,
    );
  });

  Future<Map<String, db.Adversary>> _validateSelections(
    String campaignId,
    List<BattleLine> lines,
  ) async {
    final english = _db.alias(_db.adversaryTranslations, 'composer_english');
    final query =
        _db.select(_db.adversaries).join([
          leftOuterJoin(
            english,
            english.adversaryId.equalsExp(_db.adversaries.id) &
                english.locale.equals('en'),
          ),
        ])..where(
          _db.adversaries.id.isIn(
            lines.map((line) => line.adversaryId).toSet(),
          ),
        );
    final rows = await query.get();
    final templates = <String, db.Adversary>{};
    final roles = <String, String>{};
    for (final row in rows) {
      final template = row.readTable(_db.adversaries);
      final source = row.readTableOrNull(english)?.role;
      templates[template.id] = template;
      roles[template.id] = source != null && source.trim().isNotEmpty
          ? source
          : template.role;
    }
    for (final line in lines) {
      final template = templates[line.adversaryId];
      void reject(EncounterCompositionError error) =>
          throw EncounterCompositionException(error, lineIds: [line.id]);
      if (template == null) reject(EncounterCompositionError.missingTemplate);
      final actual = template!;
      if (actual.campaignId != null && actual.campaignId != campaignId) {
        reject(EncounterCompositionError.foreignTemplate);
      }
      if (actual.isArchived) reject(EncounterCompositionError.archivedTemplate);
      if (actual.hpMax < 0 || actual.stressMax < 0) {
        reject(EncounterCompositionError.invalidTemplate);
      }
      final sourceRole = roles[actual.id]!;
      final role = BattleRole.fromSource(sourceRole);
      if (actual.tier != line.tier ||
          (role != BattleRole.unknown && role != line.role) ||
          (role == BattleRole.unknown &&
              _normalize(sourceRole) != _normalize(line.sourceRole))) {
        reject(EncounterCompositionError.staleSelection);
      }
    }
    return templates;
  }

  Future<void> _validateEnvironment(String campaignId, String? id) async {
    if (id == null) return;
    final environment = await (_db.select(
      _db.environments,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (environment == null) {
      throw EncounterCompositionException(
        EncounterCompositionError.missingEnvironment,
      );
    }
    if (environment.campaignId != null &&
        environment.campaignId != campaignId) {
      throw EncounterCompositionException(
        EncounterCompositionError.foreignEnvironment,
      );
    }
    if (environment.isArchived) {
      throw EncounterCompositionException(
        EncounterCompositionError.archivedEnvironment,
      );
    }
  }

  Future<EncounterCompositionResult> _reusedResult(
    String campaignId,
    String? encounterId,
  ) async {
    if (encounterId == null) {
      throw EncounterCompositionException(
        EncounterCompositionError.consumedDraft,
      );
    }
    final encounter = await (_db.select(
      _db.encounters,
    )..where((t) => t.id.equals(encounterId))).getSingleOrNull();
    if (encounter == null || encounter.campaignId != campaignId) {
      throw EncounterCompositionException(
        EncounterCompositionError.consumedDraft,
      );
    }
    final instances =
        await (_db.select(_db.encounterAdversaries)
              ..where((t) => t.encounterId.equals(encounterId))
              ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
            .get();
    final groups =
        await (_db.select(_db.encounterMinionGroups)
              ..where((t) => t.encounterId.equals(encounterId))
              ..orderBy([(t) => OrderingTerm.asc(t.id)]))
            .get();
    return EncounterCompositionResult(
      encounterId: encounterId,
      boardId: encounterBoardId(encounterId),
      instanceIds: instances.map((instance) => instance.id),
      minionGroupIds: groups.map((group) => group.id),
      reused: true,
    );
  }

  String _normalize(String role) =>
      role.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
}
