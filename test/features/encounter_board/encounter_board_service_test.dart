import 'dart:async';
import 'package:drift/native.dart';
import 'package:embervault/data/db/app_database.dart' as db;
import 'package:embervault/features/adversaries/data/adversary_repository_drift.dart';
import 'package:embervault/features/campaigns/data/campaign_repository_drift.dart';
import 'package:embervault/features/encounter_board/data/encounter_board_repository_drift.dart';
import 'package:embervault/features/encounter_board/data/encounter_board_service.dart';
import 'package:embervault/features/encounter_board/domain/encounter_board.dart';
import 'package:embervault/features/encounters/data/encounter_repository_drift.dart';
import 'package:embervault/features/encounters/domain/encounter.dart';
import 'package:embervault/features/entity_links/data/entity_lookup_repository_drift.dart';
import 'package:embervault/features/entity_links/presentation/entity_type_display.dart';
import 'package:embervault/features/story_canvas/data/canvas_repository_drift.dart';
import 'package:embervault/features/story_canvas/domain/canvas_history.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late db.AppDatabase database;
  late EncounterBoardService service;
  late EncounterBoardRepositoryDrift boards;
  late EncounterRepositoryDrift encounters;
  late CanvasRepositoryDrift canvas;
  late String campaign, otherCampaign, encounter, template, instance;
  setUp(() async {
    database = db.AppDatabase(NativeDatabase.memory());
    service = EncounterBoardService(database);
    boards = EncounterBoardRepositoryDrift(database);
    encounters = EncounterRepositoryDrift(database);
    canvas = CanvasRepositoryDrift(database);
    campaign = (await CampaignRepositoryDrift(
      database,
    ).create(name: 'Campaign')).id;
    otherCampaign = (await CampaignRepositoryDrift(
      database,
    ).create(name: 'Other')).id;
    encounter = (await encounters.create(
      campaignId: campaign,
      name: 'Bridge',
    )).id;
    template = (await AdversaryRepositoryDrift(database).createHomebrew(
      campaignId: campaign,
      name: 'Guard',
      hpMax: 6,
      stressMax: 3,
    )).id;
    await encounters.addAdversary(encounter, template);
    instance = (await encounters.watchAdversaries(encounter).first).single.id;
  });
  tearDown(() => database.close());

  test(
    'opening places once; removing a placement and reopening preserves damage and viewport',
    () async {
      final board = await service.open(campaign, encounter);
      final node = (await canvas.watchForBoard(board.id).first).single;
      await encounters.adjustStat(instance, EncounterAdversaryStat.hp, -2);
      await boards.saveViewport(
        board.id,
        const BoardViewport(x: -900000, y: 120, scale: 0.4),
      );
      await canvas.removeNode(node.id);
      final reopened = await service.open(campaign, encounter);
      expect(await canvas.watchForBoard(board.id).first, isEmpty);
      expect(reopened.viewport.x, -900000);
      expect(
        (await encounters.watchAdversaries(encounter).first).single.currentHp,
        4,
      );
      await service.placeUnplaced(campaign, encounter);
      expect(await canvas.watchForBoard(board.id).first, hasLength(1));
    },
  );

  test(
    'duplicates start fresh and layout undo preserves current combat state',
    () async {
      final board = await service.open(campaign, encounter);
      final node = (await canvas.watchForBoard(board.id).first).single;
      await encounters.adjustStat(instance, EncounterAdversaryStat.hp, -2);
      await encounters.adjustStat(instance, EncounterAdversaryStat.stress, 1);
      await service.duplicateAndPlace(campaign, encounter, instance);
      final rows = await encounters.watchAdversaries(encounter).first;
      expect(rows.singleWhere((a) => a.id != instance).currentHp, 6);
      expect(rows.singleWhere((a) => a.id != instance).currentStress, 0);
      final history = CanvasHistory();
      await canvas.moveMany({node.id: const Offset(-300, -200)});
      history.push(
        CanvasCommand(
          undo: () => canvas.moveMany({node.id: Offset(node.x, node.y)}),
          redo: () => canvas.moveMany({node.id: const Offset(-300, -200)}),
        ),
      );
      await encounters.adjustStat(instance, EncounterAdversaryStat.hp, -1);
      await history.undo();
      expect(
        (await encounters.watchAdversaries(encounter).first)
            .singleWhere((a) => a.id == instance)
            .currentHp,
        3,
      );
      expect(
        (await canvas.watchForBoard(board.id).first)
            .singleWhere((n) => n.id == node.id)
            .x,
        node.x,
      );
      history.dispose();
    },
  );

  for (final placed in [true, false]) {
    test(
      'group duplicate has independent counters and is represented when group placed=$placed',
      () async {
        final group = await boards.saveMinionGroup(
          encounterId: encounter,
          title: 'Minions',
          instanceIds: [instance],
        );
        final board = await service.open(campaign, encounter);
        if (!placed) {
          final node = (await canvas.watchForBoard(board.id).first).single;
          await canvas.removeNode(node.id);
        }
        await service.duplicateAndPlace(campaign, encounter, instance);
        final rows = await encounters.watchAdversaries(encounter).first;
        final clone = rows.singleWhere((a) => a.id != instance);
        await encounters.adjustStat(instance, EncounterAdversaryStat.hp, -1);
        expect(
          (await encounters.watchAdversaries(encounter).first)
              .singleWhere((a) => a.id == clone.id)
              .currentHp,
          6,
        );
        final nodes = await canvas.watchForBoard(board.id).first;
        expect(nodes, hasLength(1));
        expect(nodes.single.entityId, placed ? group.id : clone.id);
        final target = Uri.parse(
          (await service.instanceDestination(campaign, clone.id))!,
        ).queryParameters['focusId'];
        expect(target, placed ? group.id : clone.id);
        expect(
          (await boards.watchMinionGroups(encounter).first).single.instanceIds,
          containsAll([instance, clone.id]),
        );
      },
    );
  }

  test(
    'runtime lookup resolves owning campaign, minion focus, and missing targets safely',
    () async {
      final lookup = EntityLookupRepositoryDrift(database);
      expect(
        (await lookup.lookup('encounterAdversary', instance))!.name,
        'Guard',
      );
      expect(
        entityTypeRoute('encounterAdversary', instance, campaign),
        '/campaigns/$campaign/instances/$instance',
      );
      expect(
        await service.instanceDestination(otherCampaign, instance),
        isNull,
      );
      final group = await boards.saveMinionGroup(
        encounterId: encounter,
        title: 'Minions',
        instanceIds: [instance],
      );
      expect(
        (await lookup.lookup(minionGroupEntityType, group.id))!.name,
        'Minions',
      );
      await service.open(campaign, encounter);
      final destination = await service.instanceDestination(campaign, instance);
      expect(Uri.parse(destination!).queryParameters['focusId'], group.id);
      expect(await service.groupDestination(otherCampaign, group.id), isNull);
      await encounters.removeAdversary(instance);
      expect(await service.instanceDestination(campaign, instance), isNull);
      expect(await lookup.lookup('encounterAdversary', instance), isNull);
      expect(await service.groupDestination(campaign, 'missing'), isNull);
    },
  );

  test(
    'disposing history while undo is pending never notifies a disposed notifier',
    () async {
      final completion = Completer<void>();
      final history = CanvasHistory();
      history.push(
        CanvasCommand(undo: () => completion.future, redo: () async {}),
      );
      final pending = history.undo();
      history.dispose();
      completion.complete();
      await pending;
    },
  );
}
