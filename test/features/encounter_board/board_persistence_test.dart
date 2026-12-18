import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:embervault/data/db/app_database.dart' as db;
import 'package:embervault/features/adversaries/data/adversary_repository_drift.dart';
import 'package:embervault/features/adversaries/domain/adversary_in_use_exception.dart';
import 'package:embervault/features/campaigns/data/campaign_repository_drift.dart';
import 'package:embervault/features/encounter_board/data/encounter_board_repository_drift.dart';
import 'package:embervault/features/encounter_board/domain/encounter_board.dart';
import 'package:embervault/features/encounters/data/encounter_repository_drift.dart';
import 'package:embervault/features/encounters/domain/encounter.dart';
import 'package:embervault/features/story_canvas/data/canvas_repository_drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

void main() {
  late db.AppDatabase database;
  late EncounterBoardRepositoryDrift boards;
  late CanvasRepositoryDrift canvas;
  late EncounterRepositoryDrift encounters;
  late AdversaryRepositoryDrift adversaries;
  late String campaignId,
      otherCampaign,
      firstEncounter,
      secondEncounter,
      templateId;
  setUp(() async {
    database = db.AppDatabase(NativeDatabase.memory());
    boards = EncounterBoardRepositoryDrift(database);
    canvas = CanvasRepositoryDrift(database);
    encounters = EncounterRepositoryDrift(database);
    adversaries = AdversaryRepositoryDrift(database);
    campaignId = (await CampaignRepositoryDrift(
      database,
    ).create(name: 'Board campaign')).id;
    otherCampaign = (await CampaignRepositoryDrift(
      database,
    ).create(name: 'Other')).id;
    firstEncounter = (await encounters.create(
      campaignId: campaignId,
      name: 'Bridge',
    )).id;
    secondEncounter = (await encounters.create(
      campaignId: campaignId,
      name: 'Tower',
    )).id;
    templateId = (await adversaries.createHomebrew(
      campaignId: campaignId,
      name: 'Guard',
      hpMax: 6,
      stressMax: 3,
    )).id;
    await encounters.addAdversary(firstEncounter, templateId);
    await encounters.addAdversary(secondEncounter, templateId);
  });
  tearDown(() => database.close());

  test(
    'default canvas, encounter boards and live-instance identities stay isolated',
    () async {
      final first = await boards.ensureEncounterBoard(
        campaignId,
        firstEncounter,
      );
      final second = await boards.ensureEncounterBoard(
        campaignId,
        secondEncounter,
      );
      expect(
        (await boards.ensureEncounterBoard(campaignId, firstEncounter)).id,
        first.id,
      );
      await canvas.addStickyNode(campaignId: campaignId, x: -40, y: 20);
      final a =
          (await encounters.watchAdversaries(firstEncounter).first).single;
      final b =
          (await encounters.watchAdversaries(secondEncounter).first).single;
      final n = await canvas.addEntityNode(
        campaignId: campaignId,
        boardId: first.id,
        entityType: 'encounterAdversary',
        entityId: a.id,
        x: 1,
        y: 2,
      );
      final again = await canvas.addEntityNode(
        campaignId: campaignId,
        boardId: first.id,
        entityType: 'encounterAdversary',
        entityId: a.id,
        x: 900,
        y: 900,
      );
      expect(again.id, n.id);
      await canvas.addEntityNode(
        campaignId: campaignId,
        boardId: second.id,
        entityType: 'encounterAdversary',
        entityId: b.id,
        x: 3,
        y: 4,
      );
      expect(await canvas.watchAllForCampaign(campaignId).first, hasLength(1));
      expect(await canvas.watchForBoard(first.id).first, hasLength(1));
      expect(await canvas.watchForBoard(second.id).first, hasLength(1));
      await expectLater(
        canvas.addEntityNode(
          campaignId: campaignId,
          boardId: first.id,
          entityType: 'encounterAdversary',
          entityId: b.id,
          x: 0,
          y: 0,
        ),
        throwsArgumentError,
      );
      await expectLater(
        canvas.addStickyNode(
          campaignId: otherCampaign,
          boardId: first.id,
          x: 0,
          y: 0,
        ),
        throwsArgumentError,
      );
      await expectLater(
        boards.ensureEncounterBoard(otherCampaign, firstEncounter),
        throwsArgumentError,
      );
      await encounters.adjustStat(a.id, EncounterAdversaryStat.hp, -2);
      expect(
        (await encounters.watchAdversaries(firstEncounter).first)
            .single
            .currentHp,
        4,
      );
      expect(
        (await encounters.watchAdversaries(secondEncounter).first)
            .single
            .currentHp,
        6,
      );
    },
  );

  test(
    'layout flags survive undo and a replacement placement makes undo a no-op',
    () async {
      final board = await boards.ensureEncounterBoard(
        campaignId,
        firstEncounter,
      );
      final instance =
          (await encounters.watchAdversaries(firstEncounter).first).single;
      final node = await canvas.addEntityNode(
        campaignId: campaignId,
        boardId: board.id,
        entityType: 'encounterAdversary',
        entityId: instance.id,
        x: 0,
        y: 0,
      );
      await canvas.updatePresentation(node.id, locked: true, collapsed: true);
      final saved = (await canvas.watchForBoard(board.id).first).single;
      await expectLater(
        canvas.updatePosition(node.id, 100, 100),
        throwsStateError,
      );
      await canvas.removeNode(node.id);
      await canvas.restore(saved);
      expect(
        (await canvas.watchForBoard(board.id).first).single.locked,
        isTrue,
      );
      expect(
        (await canvas.watchForBoard(board.id).first).single.collapsed,
        isTrue,
      );
      await canvas.removeNode(node.id);
      final replacement = await canvas.addEntityNode(
        campaignId: campaignId,
        boardId: board.id,
        entityType: 'encounterAdversary',
        entityId: instance.id,
        x: 50,
        y: 60,
      );
      await canvas.restore(saved);
      expect(
        (await canvas.watchForBoard(board.id).first).single.id,
        replacement.id,
      );
      expect((await canvas.watchForBoard(board.id).first).single.x, 50);
    },
  );

  test(
    'invalid geometry and cross-board movement fail before writing any node',
    () async {
      final board = await boards.ensureEncounterBoard(
        campaignId,
        firstEncounter,
      );
      final a = await canvas.addStickyNode(campaignId: campaignId, x: 1, y: 2);
      final b = await canvas.addStickyNode(
        campaignId: campaignId,
        boardId: board.id,
        x: 3,
        y: 4,
      );
      await expectLater(
        canvas.moveMany({
          a.id: const Offset(10, 10),
          b.id: const Offset(20, 20),
        }),
        throwsArgumentError,
      );
      expect((await canvas.watchAllForCampaign(campaignId).first).single.x, 1);
      await expectLater(
        canvas.updatePosition(a.id, double.infinity, 0),
        throwsArgumentError,
      );
      await expectLater(canvas.updateSize(a.id, -1, 0), throwsArgumentError);
      await expectLater(
        canvas.updateSize(a.id, 20, double.nan),
        throwsArgumentError,
      );
      expect(await canvas.watchAllForCampaign(campaignId).first, hasLength(1));
    },
  );

  test(
    'viewport recovery and bounded draft objects preserve idempotency receipts',
    () async {
      final board = await boards.ensureEncounterBoard(
        campaignId,
        firstEncounter,
      );
      await boards.saveViewport(
        board.id,
        const BoardViewport(x: -100, y: 250, scale: 0.5),
      );
      expect((await boards.getById(board.id))!.viewport.x, -100);
      await (database.update(
        database.canvasBoards,
      )..where((t) => t.id.equals(board.id))).write(
        const db.CanvasBoardsCompanion(viewportJson: Value('{broken')),
      );
      expect((await boards.getById(board.id))!.viewport.scale, 1);
      expect(
        () => boards.saveViewport(
          board.id,
          const BoardViewport(x: double.infinity),
        ),
        throwsArgumentError,
      );
      expect(() => encodeBoardJson({'bad': double.nan}), throwsA(anything));
      expect(
        () => encodeBoardJson({'large': 'x' * boardJsonLimitBytes}),
        throwsArgumentError,
      );
      final draft = await boards.saveDraft(
        campaignId: campaignId,
        payload: {'version': 1, 'pcCount': 4},
      );
      final foreign = (await encounters.create(
        campaignId: otherCampaign,
        name: 'Foreign',
      )).id;
      await expectLater(
        boards.markDraftCommitted(draft.id, foreign),
        throwsArgumentError,
      );
      await boards.markDraftCommitted(draft.id, firstEncounter);
      await boards.markDraftCommitted(draft.id, firstEncounter);
      expect(await boards.watchDrafts(campaignId).first, isEmpty);
      await encounters.delete(firstEncounter);
      final consumed = (await boards.getDraft(draft.id))!;
      expect(consumed.isCommitted, isTrue);
      expect(consumed.committedEncounterId, isNull);
      await boards.removeDraft(draft.id);
      expect(await boards.getDraft(draft.id), isNotNull);
      await expectLater(
        boards.saveDraft(id: draft.id, campaignId: campaignId, payload: {}),
        throwsStateError,
      );
    },
  );

  test(
    'minion membership validates encounter ownership and keeps independent state',
    () async {
      await encounters.duplicateAdversary(
        (await encounters.watchAdversaries(firstEncounter).first).single.id,
      );
      final instances = await encounters.watchAdversaries(firstEncounter).first;
      final foreign =
          (await encounters.watchAdversaries(secondEncounter).first).single;
      await expectLater(
        boards.saveMinionGroup(
          encounterId: firstEncounter,
          title: 'Bad',
          instanceIds: [instances.first.id, foreign.id],
        ),
        throwsArgumentError,
      );
      final group = await boards.saveMinionGroup(
        encounterId: firstEncounter,
        title: 'Guards',
        instanceIds: instances.map((e) => e.id).toList(),
      );
      await expectLater(
        boards.saveMinionGroup(
          encounterId: firstEncounter,
          title: 'Duplicate',
          instanceIds: [instances.first.id],
        ),
        throwsArgumentError,
      );
      await encounters.adjustStat(
        instances.first.id,
        EncounterAdversaryStat.stress,
        1,
      );
      expect(
        (await encounters.watchAdversaries(firstEncounter).first)
            .last
            .currentStress,
        0,
      );
      expect(
        (await boards.watchMinionGroups(firstEncounter).first)
            .single
            .instanceIds,
        group.instanceIds,
      );
      await boards.removeMinionGroup(group.id);
      expect(
        await encounters.watchAdversaries(firstEncounter).first,
        hasLength(2),
      );
    },
  );

  test(
    'referenced template deletion is blocked without touching encounter state',
    () async {
      final instance =
          (await encounters.watchAdversaries(firstEncounter).first).single;
      await encounters.adjustStat(instance.id, EncounterAdversaryStat.hp, -3);
      await expectLater(
        adversaries.delete(templateId),
        throwsA(isA<AdversaryInUseException>()),
      );
      expect(
        (await encounters.watchAdversaries(firstEncounter).first)
            .single
            .currentHp,
        3,
      );
      expect(await adversaries.watchById(templateId).first, isNotNull);
    },
  );

  test(
    'disk reopen retains board viewport, layout, draft and minion membership',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'embervault-board-reopen-',
      );
      final file = File('${directory.path}/board.sqlite');
      final disk = db.AppDatabase(NativeDatabase(file));
      final campaign = await CampaignRepositoryDrift(
        disk,
      ).create(name: 'Reopen');
      final encounter = await EncounterRepositoryDrift(
        disk,
      ).create(campaignId: campaign.id, name: 'Night');
      final repo = EncounterBoardRepositoryDrift(disk);
      final board = await repo.ensureEncounterBoard(campaign.id, encounter.id);
      await repo.saveViewport(
        board.id,
        const BoardViewport(x: -20, y: 30, scale: 2),
      );
      final node = await CanvasRepositoryDrift(disk).addStickyNode(
        campaignId: campaign.id,
        boardId: board.id,
        x: -10,
        y: 40,
      );
      await CanvasRepositoryDrift(
        disk,
      ).updatePresentation(node.id, collapsed: true);
      final draft = await repo.saveDraft(
        campaignId: campaign.id,
        payload: {'pcCount': 6},
      );
      final diskEncounters = EncounterRepositoryDrift(disk);
      final template = await AdversaryRepositoryDrift(disk).createHomebrew(
        campaignId: campaign.id,
        name: 'Persistent minion',
        role: 'Minion',
        hpMax: 1,
      );
      await diskEncounters.addAdversary(encounter.id, template.id);
      await diskEncounters.addAdversary(encounter.id, template.id);
      final memberIds =
          (await diskEncounters.watchAdversaries(encounter.id).first)
              .map((member) => member.id)
              .toList();
      final minions = await repo.saveMinionGroup(
        encounterId: encounter.id,
        title: 'Saved members',
        instanceIds: memberIds,
      );
      await disk.close();
      final reopened = db.AppDatabase(NativeDatabase(file));
      try {
        expect(
          (await EncounterBoardRepositoryDrift(
            reopened,
          ).getById(board.id))!.viewport.scale,
          2,
        );
        expect(
          (await CanvasRepositoryDrift(
            reopened,
          ).watchForBoard(board.id).first).single.collapsed,
          isTrue,
        );
        expect(
          (await EncounterBoardRepositoryDrift(
            reopened,
          ).getDraft(draft.id))!.payload['pcCount'],
          6,
        );
        final restoredGroup = (await EncounterBoardRepositoryDrift(
          reopened,
        ).watchMinionGroups(encounter.id).first).single;
        expect(restoredGroup.id, minions.id);
        expect(restoredGroup.instanceIds, memberIds);
      } finally {
        await reopened.close();
        await directory.delete(recursive: true);
      }
    },
  );

  test(
    'v14 upgrade preserves duplicate old placements, attachments and combat state',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'embervault-board-v14-',
      );
      final file = File('${directory.path}/legacy.sqlite');
      final raw = sqlite.sqlite3.open(file.path);
      final snapshot =
          jsonDecode(
                File('drift_schemas/drift_schema_v14.json').readAsStringSync(),
              )
              as Map;
      for (final entity in snapshot['fixed_sql'] as List) {
        for (final statement in entity['sql'] as List) {
          if (statement['dialect'] == 'sqlite') {
            raw.execute(statement['sql'] as String);
          }
        }
      }
      raw.execute(
        "INSERT INTO campaigns(id,name,created_at,updated_at) VALUES('legacy','Old campaign',1,2)",
      );
      raw.execute(
        "INSERT INTO notes(id,campaign_id,title,content_markdown,created_at,updated_at) VALUES('note','legacy','Existing','Text',1,2)",
      );
      raw.execute(
        "INSERT INTO canvas_nodes(id,campaign_id,entity_type,entity_id,kind,x,y) VALUES('node1','legacy','note','note','entity',-10,20),('node2','legacy','note','note','entity',30,40)",
      );
      raw.execute(
        "INSERT INTO attachments(id,campaign_id,owner_type,owner_id,role,extension,byte_size,created_at) VALUES('image','legacy','canvasNode','node1','image','png',10,1)",
      );
      raw.execute('PRAGMA user_version=14');
      raw.close();
      final migrated = db.AppDatabase(NativeDatabase(file));
      try {
        final nodes = await migrated.select(migrated.canvasNodes).get();
        expect(nodes.map((n) => n.id).toSet(), {'node1', 'node2'});
        expect(nodes.every((n) => n.boardId == storyBoardId('legacy')), isTrue);
        expect(nodes.first.x, -10);
        expect(
          (await migrated.select(migrated.attachments).get()).single.ownerId,
          'node1',
        );
        expect(
          (await migrated.select(migrated.canvasBoards).get())
              .single
              .campaignId,
          'legacy',
        );
      } finally {
        await migrated.close();
        await directory.delete(recursive: true);
      }
    },
  );
}
