import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:embervault/data/db/app_database.dart' as db;
import 'package:embervault/features/campaigns/data/campaign_repository_drift.dart';
import 'package:embervault/features/encounter_board/data/encounter_board_repository_drift.dart';
import 'package:embervault/features/encounter_board/data/encounter_composer.dart';
import 'package:embervault/features/encounter_board/domain/battle_points.dart';
import 'package:embervault/features/encounter_board/domain/encounter_board.dart';
import 'package:embervault/features/encounters/data/encounter_repository_drift.dart';
import 'package:embervault/features/encounters/domain/encounter.dart';
import 'package:flutter_test/flutter_test.dart';

Matcher compositionError(EncounterCompositionError code) =>
    isA<EncounterCompositionException>().having(
      (error) => error.code,
      'code',
      code,
    );

void main() {
  late db.AppDatabase database;
  late EncounterBoardRepositoryDrift boards;
  late EncounterRepositoryDrift encounters;
  late EncounterComposerService composer;
  late String campaignId, otherCampaignId;
  late Map<BattleRole, db.Adversary> templates;

  Future<db.Adversary> template({
    String role = 'Standard',
    String? owner,
    int tier = 1,
    int hp = 8,
    int stress = 3,
    bool archived = false,
  }) => database
      .into(database.adversaries)
      .insertReturning(
        db.AdversariesCompanion.insert(
          name: '$role adversary',
          campaignId: Value(owner),
          role: Value(role),
          tier: Value(tier),
          hpMax: Value(hp),
          stressMax: Value(stress),
          damage: const Value('1d8+3 phy'),
          isArchived: Value(archived),
        ),
      );

  BattleLine selection(
    BattleRole role, {
    String? id,
    int quantity = 1,
    db.Adversary? from,
    String? customName,
    int? manualCost,
    String reason = '',
  }) {
    final chosen = from ?? templates[role]!;
    return BattleLine(
      id: id ?? role.name,
      adversaryId: chosen.id,
      role: role,
      sourceRole: chosen.role,
      tier: chosen.tier,
      quantity: quantity,
      displayName: chosen.name,
      customName: customName,
      manualUnitCost: manualCost,
      manualCostReason: reason,
    );
  }

  Future<String> save(BattlePlan plan, {String? campaign}) async =>
      (await boards.saveDraft(
        campaignId: campaign ?? campaignId,
        payload: plan.toJson(),
      )).id;

  Future<List<int>> counts() async => [
    (await database.select(database.encounters).get()).length,
    (await database.select(database.encounterAdversaries).get()).length,
    (await database.select(database.encounterMinionGroups).get()).length,
    (await database.select(database.encounterMinionMembers).get()).length,
    (await database.select(database.canvasBoards).get()).length,
    (await database.select(database.canvasNodes).get()).length,
  ];

  Future<void> rejects(
    String draftId,
    EncounterCompositionError code, {
    String? campaign,
    bool confirm = false,
  }) async {
    final before = await counts();
    await expectLater(
      composer.compose(
        campaignId: campaign ?? campaignId,
        draftId: draftId,
        allowOverBudget: confirm,
      ),
      throwsA(compositionError(code)),
    );
    expect(await counts(), before);
  }

  setUp(() async {
    database = db.AppDatabase(NativeDatabase.memory());
    boards = EncounterBoardRepositoryDrift(database);
    encounters = EncounterRepositoryDrift(database);
    composer = EncounterComposerService(database);
    campaignId = (await CampaignRepositoryDrift(
      database,
    ).create(name: 'Board campaign')).id;
    otherCampaignId = (await CampaignRepositoryDrift(
      database,
    ).create(name: 'Other campaign')).id;
    templates = {};
    for (final role in BattleRole.values.where(
      (role) => role != BattleRole.unknown,
    )) {
      templates[role] = await template(
        role: role.name,
        hp: role == BattleRole.minion ? 1 : 8,
      );
    }
  });
  tearDown(() => database.close());

  test(
    'composition creates independent runtime IDs, custom names and a recoverable board without changing old state',
    () async {
      final old = await encounters.create(
        campaignId: campaignId,
        name: 'Already active',
      );
      await encounters.addAdversary(old.id, templates[BattleRole.standard]!.id);
      await encounters.setStatus(old.id, EncounterStatus.active);
      final oldId = (await encounters.watchAdversaries(old.id).first).single.id;
      await encounters.adjustStat(oldId, EncounterAdversaryStat.hp, -3);
      await encounters.adjustStat(oldId, EncounterAdversaryStat.stress, 2);
      final oldState = (await encounters.watchAdversaries(old.id).first).single;
      final beforeTemplates =
          (await database.select(database.adversaries).get())
              .map((row) => row.toJson())
              .toList();
      final plan = BattlePlan(
        name: '  Bridge ambush  ',
        tier: 2,
        lines: [
          selection(
            BattleRole.standard,
            quantity: 2,
            customName: 'Bridge sentry',
          ),
          selection(BattleRole.minion, quantity: 5, customName: 'Lookouts'),
        ],
        damageBoost: BattleDamageBoost.static2,
      );
      final draftId = await save(plan);
      final result = await composer.compose(
        campaignId: campaignId,
        draftId: draftId,
      );
      expect(result.reused, isFalse);
      expect(result.instanceIds, hasLength(7));
      expect(result.instanceIds.toSet(), hasLength(7));
      expect(result.minionGroupIds, hasLength(1));
      final created = (await encounters.watchById(result.encounterId).first)!;
      expect(created.name, 'Bridge ambush');
      expect(created.tier, 2);
      expect(created.status, EncounterStatus.prepared);
      final roster = await encounters
          .watchAdversaries(result.encounterId)
          .first;
      expect(
        roster.take(2).map((instance) => instance.displayName),
        everyElement('Bridge sentry'),
      );
      expect(
        roster.skip(2).map((instance) => instance.displayName),
        everyElement('Lookouts'),
      );
      expect(roster.map((instance) => instance.currentStress), everyElement(0));
      expect(
        roster.every((instance) => instance.currentHp == instance.hpMax),
        isTrue,
      );
      final group =
          (await boards.watchMinionGroups(result.encounterId).first).single;
      expect(group.instanceIds, result.instanceIds.skip(2).toList());
      final nodes = await (database.select(
        database.canvasNodes,
      )..where((t) => t.boardId.equals(result.boardId))).get();
      expect(nodes, hasLength(3));
      expect(
        nodes.every((node) => node.width >= 300 && node.height >= 400),
        isTrue,
      );
      expect(nodes.map((node) => (node.x, node.y)).toSet(), hasLength(3));
      expect(
        nodes
            .where((node) => node.entityType == minionGroupEntityType)
            .single
            .entityId,
        group.id,
      );
      final board = (await boards.getById(result.boardId))!;
      expect(BattlePlan.fromJson(board.budget).encode(), plan.encode());
      expect((board.budget['composition'] as Map)['draftId'], draftId);
      expect((await boards.getDraft(draftId))!.isCommitted, isTrue);
      expect(
        (await encounters.watchAdversaries(old.id).first).single,
        oldState,
      );
      expect(
        (await encounters.watchById(old.id).first)!.status,
        EncounterStatus.active,
      );
      expect(
        (await database.select(database.adversaries).get())
            .map((row) => row.toJson())
            .toList(),
        beforeTemplates,
      );

      // Runtime membership never merges the minions' independent counters.
      await encounters.adjustStat(
        group.instanceIds.first,
        EncounterAdversaryStat.stress,
        1,
      );
      final after = await encounters.watchAdversaries(result.encounterId).first;
      expect(
        after
            .firstWhere((instance) => instance.id == group.instanceIds.first)
            .currentStress,
        1,
      );
      expect(
        after
            .firstWhere((instance) => instance.id == group.instanceIds.last)
            .currentStress,
        0,
      );
    },
  );

  test(
    'concurrent retries consume a draft once and preserve damage on later retries',
    () async {
      final draftId = await save(
        BattlePlan(
          name: 'Minions',
          lines: [
            selection(BattleRole.minion, id: 'group-a', quantity: 2),
            selection(BattleRole.minion, id: 'group-b', quantity: 2),
          ],
        ),
      );
      final results = await Future.wait([
        composer.compose(campaignId: campaignId, draftId: draftId),
        composer.compose(campaignId: campaignId, draftId: draftId),
      ]);
      expect(results.map((result) => result.reused).toSet(), {false, true});
      expect(results[0].encounterId, results[1].encounterId);
      expect(results[0].boardId, results[1].boardId);
      expect(results[0].instanceIds, results[1].instanceIds);
      expect(results[0].minionGroupIds, results[1].minionGroupIds);
      expect(await counts(), [1, 4, 2, 4, 1, 2]);
      final id = results.first.instanceIds.first;
      await encounters.adjustStat(id, EncounterAdversaryStat.hp, -1);
      await encounters.setDefeated(id, true);
      final repeated = await composer.compose(
        campaignId: campaignId,
        draftId: draftId,
      );
      expect(repeated.reused, isTrue);
      final damaged =
          (await encounters.watchAdversaries(repeated.encounterId).first)
              .firstWhere((instance) => instance.id == id);
      expect(damaged.currentHp, 0);
      expect(damaged.isDefeated, isTrue);
      expect(await counts(), [1, 4, 2, 4, 1, 2]);
    },
  );

  test(
    'consumed receipt whose encounter was deleted cannot recreate it',
    () async {
      final draftId = await save(
        BattlePlan(name: 'One guard', lines: [selection(BattleRole.standard)]),
      );
      final result = await composer.compose(
        campaignId: campaignId,
        draftId: draftId,
      );
      await encounters.delete(result.encounterId);
      final receipt = (await boards.getDraft(draftId))!;
      expect(receipt.isCommitted, isTrue);
      expect(receipt.committedEncounterId, isNull);
      await rejects(draftId, EncounterCompositionError.consumedDraft);
      expect(await counts(), [0, 0, 0, 0, 0, 0]);
    },
  );

  test(
    'node-insert failure rolls back encounter, instances, groups, board and draft receipt',
    () async {
      final draftId = await save(
        BattlePlan(
          name: 'Atomic',
          lines: [selection(BattleRole.minion, quantity: 5)],
        ),
      );
      await database.customStatement(
        "CREATE TRIGGER composer_failure BEFORE INSERT ON canvas_nodes BEGIN SELECT RAISE(FAIL, 'injected composer failure'); END",
      );
      await expectLater(
        composer.compose(campaignId: campaignId, draftId: draftId),
        throwsA(
          predicate(
            (error) => error.toString().contains('injected composer failure'),
          ),
        ),
      );
      expect(await counts(), [0, 0, 0, 0, 0, 0]);
      expect((await boards.getDraft(draftId))!.isCommitted, isFalse);
      expect(
        (await database
                .customSelect(
                  "SELECT count(*) AS n FROM search_documents WHERE entity_type='encounter'",
                )
                .getSingle())
            .read<int>('n'),
        0,
      );
      await database.customStatement('DROP TRIGGER composer_failure');
      expect(
        (await composer.compose(
          campaignId: campaignId,
          draftId: draftId,
        )).reused,
        isFalse,
      );
    },
  );

  test(
    'confirmed over-budget creation records the decision; unconfirmed creates nothing',
    () async {
      final draftId = await save(
        BattlePlan(
          name: 'Three Solos',
          lines: [selection(BattleRole.solo, quantity: 3)],
        ),
      );
      await rejects(draftId, EncounterCompositionError.overBudget);
      expect((await boards.getDraft(draftId))!.isCommitted, isFalse);
      final result = await composer.compose(
        campaignId: campaignId,
        draftId: draftId,
        allowOverBudget: true,
      );
      final snapshot =
          (await boards.getById(result.boardId))!.budget['composition'] as Map;
      expect(snapshot['overBudgetConfirmed'], isTrue);
      expect(snapshot['adjustedBudget'], 12);
      expect(snapshot['spent'], 15);
      expect(snapshot['remaining'], -3);
    },
  );

  test(
    'empty, unnamed, unknown-cost and malformed drafts do not create rows',
    () async {
      await rejects(
        await save(BattlePlan(name: 'Empty')),
        EncounterCompositionError.emptyEncounter,
      );
      await rejects(
        await save(BattlePlan(lines: [selection(BattleRole.standard)])),
        EncounterCompositionError.invalidDraft,
      );
      final unknown = await template(role: 'Warden');
      await rejects(
        await save(
          BattlePlan(
            name: 'Unknown',
            lines: [selection(BattleRole.unknown, from: unknown)],
          ),
        ),
        EncounterCompositionError.unknownCost,
      );
      final malformed = await boards.saveDraft(
        campaignId: campaignId,
        payload: {'schemaVersion': 999},
      );
      await rejects(malformed.id, EncounterCompositionError.invalidDraft);
      expect(await counts(), [0, 0, 0, 0, 0, 0]);
    },
  );

  test(
    'manual unknown costs/mappings are explicit and unknown source changes invalidate them',
    () async {
      final unknown = await template(role: 'Warden');
      final manual = BattlePlan(
        name: 'Manual role',
        lines: [
          selection(
            BattleRole.unknown,
            from: unknown,
            manualCost: 2,
            reason: 'Custom support threat',
          ),
        ],
      );
      final result = await composer.compose(
        campaignId: campaignId,
        draftId: await save(manual),
      );
      final snapshot =
          (await boards.getById(result.boardId))!.budget['composition'] as Map;
      expect(snapshot['adjustedBudget'], 14);
      expect(snapshot['spent'], 2);
      final mapped = BattlePlan(
        name: 'Mapped role',
        lines: [selection(BattleRole.support, from: unknown)],
      );
      final mappedResult = await composer.compose(
        campaignId: campaignId,
        draftId: await save(mapped),
      );
      expect(
        (await boards.getById(mappedResult.boardId))!.budget['composition'],
        containsPair('adjustedBudget', 15),
      );
      final staleId = await save(manual);
      await (database.update(
        database.adversaries,
      )..where((t) => t.id.equals(unknown.id))).write(
        const db.AdversariesCompanion(role: Value('A different role')),
      );
      await rejects(staleId, EncounterCompositionError.staleSelection);
    },
  );

  test(
    'draft ownership and missing/cancelled drafts are checked before creation',
    () async {
      final foreignDraft = await save(
        BattlePlan(name: 'Other', lines: [selection(BattleRole.standard)]),
        campaign: otherCampaignId,
      );
      await rejects(foreignDraft, EncounterCompositionError.foreignDraft);
      await rejects('not-a-draft', EncounterCompositionError.draftMissing);
      final cancelled = await save(
        BattlePlan(name: 'Cancelled', lines: [selection(BattleRole.standard)]),
      );
      await boards.removeDraft(cancelled);
      await rejects(cancelled, EncounterCompositionError.draftMissing);
      expect(await counts(), [0, 0, 0, 0, 0, 0]);
    },
  );

  test(
    'foreign/missing/archived/stale selected templates are rejected atomically',
    () async {
      final foreign = await template(owner: otherCampaignId);
      await rejects(
        await save(
          BattlePlan(
            name: 'Foreign',
            lines: [selection(BattleRole.standard, from: foreign)],
          ),
        ),
        EncounterCompositionError.foreignTemplate,
      );
      final missing = selection(
        BattleRole.standard,
      ).copyWith(adversaryId: 'not-present');
      await rejects(
        await save(BattlePlan(name: 'Missing', lines: [missing])),
        EncounterCompositionError.missingTemplate,
      );
      final retired = await template(archived: true);
      await rejects(
        await save(
          BattlePlan(
            name: 'Retired',
            lines: [selection(BattleRole.standard, from: retired)],
          ),
        ),
        EncounterCompositionError.archivedTemplate,
      );
      final tierDraft = await save(
        BattlePlan(
          name: 'Changed tier',
          lines: [selection(BattleRole.standard)],
        ),
      );
      await (database.update(database.adversaries)
            ..where((t) => t.id.equals(templates[BattleRole.standard]!.id)))
          .write(const db.AdversariesCompanion(tier: Value(2)));
      await rejects(tierDraft, EncounterCompositionError.staleSelection);
      final roleDraft = await save(
        BattlePlan(
          name: 'Changed role',
          lines: [selection(BattleRole.bruiser)],
        ),
      );
      await (database.update(database.adversaries)
            ..where((t) => t.id.equals(templates[BattleRole.bruiser]!.id)))
          .write(const db.AdversariesCompanion(role: Value('Solo')));
      await rejects(roleDraft, EncounterCompositionError.staleSelection);
      final invalid = await template(hp: -1);
      await rejects(
        await save(
          BattlePlan(
            name: 'Invalid stats',
            lines: [selection(BattleRole.standard, from: invalid)],
          ),
        ),
        EncounterCompositionError.invalidTemplate,
      );
      expect(await counts(), [0, 0, 0, 0, 0, 0]);
    },
  );

  test(
    'canonical validation reads English source role independently of fallback display text',
    () async {
      final localized = await template(role: 'Testo ruolo personalizzato');
      await database
          .into(database.adversaryTranslations)
          .insert(
            db.AdversaryTranslationsCompanion.insert(
              adversaryId: localized.id,
              locale: 'en',
              name: 'Leader',
              role: const Value('Leader'),
            ),
          );
      await database
          .into(database.adversaryTranslations)
          .insert(
            db.AdversaryTranslationsCompanion.insert(
              adversaryId: localized.id,
              locale: 'it',
              name: 'Capitano',
              role: const Value('Tiratore'),
            ),
          );
      final selected = selection(
        BattleRole.leader,
        from: localized,
      ).copyWith(sourceRole: 'Leader');
      final result = await composer.compose(
        campaignId: campaignId,
        draftId: await save(BattlePlan(name: 'Localized', lines: [selected])),
      );
      expect(
        (await boards.getById(result.boardId))!.budget['composition'],
        containsPair('spent', 3),
      );
      final wrong = selected.copyWith(role: BattleRole.ranged);
      await rejects(
        await save(BattlePlan(name: 'Wrong display role', lines: [wrong])),
        EncounterCompositionError.staleSelection,
      );
    },
  );

  test(
    'zero-quantity selections are not materialized or required to resolve',
    () async {
      final draftId = await save(
        BattlePlan(
          name: 'One real guard',
          lines: [
            selection(BattleRole.standard),
            BattleLine(
              id: 'omitted',
              adversaryId: 'missing',
              role: BattleRole.unknown,
              quantity: 0,
            ),
          ],
        ),
      );
      final result = await composer.compose(
        campaignId: campaignId,
        draftId: draftId,
      );
      expect(result.instanceIds, hasLength(1));
      expect(result.minionGroupIds, isEmpty);
    },
  );

  test(
    'environment is set atomically only from available global or campaign content',
    () async {
      Future<db.Environment> environment({
        String? owner,
        bool archived = false,
      }) => database
          .into(database.environments)
          .insertReturning(
            db.EnvironmentsCompanion.insert(
              name: 'Forest',
              campaignId: Value(owner),
              isArchived: Value(archived),
            ),
          );
      final global = await environment();
      final owned = await environment(owner: campaignId);
      for (final env in [global, owned]) {
        final draftId = await save(
          BattlePlan(
            name: 'With environment',
            environmentId: env.id,
            lines: [selection(BattleRole.standard)],
          ),
        );
        final result = await composer.compose(
          campaignId: campaignId,
          draftId: draftId,
        );
        expect(
          (await encounters.watchById(result.encounterId).first)!.environmentId,
          env.id,
        );
        expect(
          BattlePlan.fromJson(
            (await boards.getById(result.boardId))!.budget,
          ).environmentId,
          env.id,
        );
      }
      final foreign = await environment(owner: otherCampaignId);
      final archived = await environment(archived: true);
      for (final sample in [
        (foreign.id, EncounterCompositionError.foreignEnvironment),
        (archived.id, EncounterCompositionError.archivedEnvironment),
        ('missing', EncounterCompositionError.missingEnvironment),
      ]) {
        await rejects(
          await save(
            BattlePlan(
              name: 'Invalid environment',
              environmentId: sample.$1,
              lines: [selection(BattleRole.standard)],
            ),
          ),
          sample.$2,
        );
      }
    },
  );

  test(
    'integrated source vectors persist their real budget breakdown',
    () async {
      final cases = <({BattlePlan plan, int budget, int spent})>[
        (
          plan: BattlePlan(
            name: 'One PC',
            pcCount: 1,
            lines: [selection(BattleRole.bruiser)],
          ),
          budget: 5,
          spent: 4,
        ),
        (
          plan: BattlePlan(
            name: 'Four PCs',
            lines: [selection(BattleRole.bruiser)],
          ),
          budget: 14,
          spent: 4,
        ),
        (
          plan: BattlePlan(
            name: 'Six PCs',
            pcCount: 6,
            lines: [selection(BattleRole.bruiser)],
          ),
          budget: 20,
          spent: 4,
        ),
        (
          plan: BattlePlan(
            name: 'Two Solos',
            lines: [selection(BattleRole.solo, quantity: 2)],
          ),
          budget: 12,
          spent: 10,
        ),
        (
          plan: BattlePlan(
            name: 'Three Solos',
            lines: [selection(BattleRole.solo, quantity: 3)],
          ),
          budget: 12,
          spent: 15,
        ),
        (
          plan: BattlePlan(
            name: 'Lower tier',
            tier: 2,
            lines: [selection(BattleRole.bruiser)],
          ),
          budget: 15,
          spent: 4,
        ),
        (
          plan: BattlePlan(
            name: 'Two lower tier',
            tier: 2,
            lines: [selection(BattleRole.bruiser, quantity: 2)],
          ),
          budget: 15,
          spent: 8,
        ),
        (
          plan: BattlePlan(
            name: 'Mixed',
            lines: [
              selection(BattleRole.standard),
              selection(BattleRole.support),
              selection(BattleRole.minion, quantity: 4),
            ],
          ),
          budget: 15,
          spent: 4,
        ),
        for (final quantity in [1, 4, 5, 8, 9])
          (
            plan: BattlePlan(
              name: 'Minions $quantity',
              lines: [selection(BattleRole.minion, quantity: quantity)],
            ),
            budget: 15,
            spent: (quantity + 3) ~/ 4,
          ),
        (
          plan: BattlePlan(
            name: 'Six PCs minions',
            pcCount: 6,
            lines: [
              selection(BattleRole.bruiser),
              selection(BattleRole.minion, quantity: 6),
            ],
          ),
          budget: 20,
          spent: 5,
        ),
        (
          plan: BattlePlan(
            name: 'Harder with damage',
            lines: [selection(BattleRole.bruiser)],
            difficulty: BattleDifficulty.harder,
            damageBoost: BattleDamageBoost.d4,
          ),
          budget: 14,
          spent: 4,
        ),
      ];
      for (final sample in cases) {
        final result = await composer.compose(
          campaignId: campaignId,
          draftId: await save(sample.plan),
          allowOverBudget: true,
        );
        final snapshot = (await boards.getById(result.boardId))!.budget;
        final breakdown = snapshot['composition'] as Map;
        expect(
          breakdown['adjustedBudget'],
          sample.budget,
          reason: sample.plan.name,
        );
        expect(breakdown['spent'], sample.spent, reason: sample.plan.name);
        expect(
          breakdown['remaining'],
          sample.budget - sample.spent,
          reason: sample.plan.name,
        );
        expect(BattlePlan.fromJson(snapshot).encode(), sample.plan.encode());
        expect(
          result.instanceIds,
          hasLength(sample.plan.calculate().selectedQuantity),
        );
      }
    },
  );
}
