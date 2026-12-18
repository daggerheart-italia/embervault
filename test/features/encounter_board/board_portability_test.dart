import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:embervault/data/db/app_database.dart' as db;
import 'package:embervault/features/adversaries/data/adversary_repository_drift.dart';
import 'package:embervault/features/attachments/data/attachment_service.dart';
import 'package:embervault/features/campaigns/data/campaign_repository_drift.dart';
import 'package:embervault/features/characters/data/character_repository_drift.dart';
import 'package:embervault/features/data_portability/data/campaign_portability_service.dart';
import 'package:embervault/features/data_portability/domain/campaign_portability_exceptions.dart';
import 'package:embervault/features/encounter_board/data/encounter_board_repository_drift.dart';
import 'package:embervault/features/encounter_board/domain/encounter_board.dart';
import 'package:embervault/features/encounters/data/encounter_repository_drift.dart';
import 'package:embervault/features/encounters/domain/encounter.dart';
import 'package:embervault/features/maps/data/map_repository.dart';
import 'package:embervault/features/notes/data/note_repository_drift.dart';
import 'package:embervault/features/story_canvas/data/canvas_repository_drift.dart';
import 'package:embervault/features/world/data/world_entry_repository_drift.dart';
import 'package:embervault/features/world/domain/world_entry.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> unpack(Uint8List bytes) =>
    jsonDecode(
          utf8.decode(
            ZipDecoder().decodeBytes(bytes).findFile('data.json')!.content
                as List<int>,
          ),
        )
        as Map<String, dynamic>;
Uint8List repack(
  Map<String, dynamic> data, {
  Map<String, List<int>> files = const {},
}) {
  final bytes = utf8.encode(jsonEncode(data));
  final archive = Archive()
    ..addFile(ArchiveFile('data.json', bytes.length, bytes));
  for (final entry in files.entries) {
    archive.addFile(ArchiveFile(entry.key, entry.value.length, entry.value));
  }
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

Future<Map<String, String>> createImageOwners(
  db.AppDatabase database,
  String campaignId,
) async {
  final character = await CharacterRepositoryDrift(
    database,
  ).create(campaignId: campaignId, name: 'Portrait owner');
  final note = await NoteRepositoryDrift(
    database,
  ).create(campaignId: campaignId, title: 'Illustrated note');
  final world = WorldEntryRepositoryDrift(database);
  final npc = await world.create(
    campaignId: campaignId,
    kind: WorldEntryKind.npc,
    name: 'Gallery NPC',
  );
  final location = await world.create(
    campaignId: campaignId,
    kind: WorldEntryKind.place,
    name: 'Gallery location',
  );
  final faction = await world.create(
    campaignId: campaignId,
    kind: WorldEntryKind.faction,
    name: 'Gallery faction',
  );
  final map = await MapRepository(database).createMap(campaignId, 'Image map');
  final node = await CanvasRepositoryDrift(
    database,
  ).addImageNode(campaignId: campaignId, x: 10, y: 10);
  return {
    'campaign': campaignId,
    'character': character.id,
    'note': note.id,
    'npc': npc.id,
    'location': location.id,
    'faction': faction.id,
    'map': map.id,
    'canvasNode': node.id,
  };
}

void main() {
  late db.AppDatabase source, target;
  late Directory folder;
  late String campaignId,
      encounterId,
      boardId,
      instanceId,
      groupId,
      nodeId,
      draftId;
  late CampaignPortabilityService exporter, importer;
  setUp(() async {
    source = db.AppDatabase(NativeDatabase.memory());
    target = db.AppDatabase(NativeDatabase.memory());
    folder = await Directory.systemTemp.createTemp('embervault-board-export-');
    final attachments = AttachmentService(
      source,
      Directory('${folder.path}/source'),
    );
    exporter = CampaignPortabilityService(source, () async => attachments);
    importer = CampaignPortabilityService(
      target,
      () async => AttachmentService(target, Directory('${folder.path}/target')),
    );
    campaignId = (await CampaignRepositoryDrift(
      source,
    ).create(name: 'Board backup')).id;
    final encounters = EncounterRepositoryDrift(source);
    encounterId = (await encounters.create(
      campaignId: campaignId,
      name: 'Ruins',
    )).id;
    final template = await AdversaryRepositoryDrift(source).createHomebrew(
      campaignId: campaignId,
      name: 'Minion',
      role: 'Minion',
      hpMax: 3,
      stressMax: 2,
    );
    await encounters.addAdversary(encounterId, template.id);
    instanceId =
        (await encounters.watchAdversaries(encounterId).first).single.id;
    await encounters.duplicateAdversary(instanceId);
    await encounters.adjustStat(instanceId, EncounterAdversaryStat.hp, -1);
    await encounters.adjustStat(instanceId, EncounterAdversaryStat.stress, 1);
    final boards = EncounterBoardRepositoryDrift(source);
    boardId = (await boards.ensureEncounterBoard(campaignId, encounterId)).id;
    await boards.saveViewport(
      boardId,
      const BoardViewport(x: -200, y: 80, scale: 0.75),
    );
    await boards.saveBudget(boardId, {'rulesVersion': 'srd-2.0', 'pcCount': 4});
    groupId = (await boards.saveMinionGroup(
      encounterId: encounterId,
      title: 'Minions',
      instanceIds: (await encounters.watchAdversaries(encounterId).first)
          .map((i) => i.id)
          .toList(),
    )).id;
    final canvas = CanvasRepositoryDrift(source);
    nodeId = (await canvas.addEntityNode(
      campaignId: campaignId,
      boardId: boardId,
      entityType: minionGroupEntityType,
      entityId: groupId,
      x: -40,
      y: 50,
    )).id;
    await canvas.updatePresentation(nodeId, locked: true, collapsed: true);
    final image = await canvas.addImageNode(
      campaignId: campaignId,
      boardId: boardId,
      x: 100,
      y: 0,
    );
    await attachments.put(
      campaignId: campaignId,
      ownerType: 'canvasNode',
      ownerId: image.id,
      role: 'image',
      extension: 'png',
      bytes: Uint8List.fromList([1, 2, 3]),
    );
    await canvas.addStickyNode(campaignId: campaignId, x: 2, y: 3);
    draftId = (await boards.saveDraft(
      campaignId: campaignId,
      payload: {'rulesVersion': 'srd-2.0', 'pcCount': 4},
    )).id;
    await boards.markDraftCommitted(draftId, encounterId);
  });
  tearDown(() async {
    await source.close();
    await target.close();
    await folder.delete(recursive: true);
  });

  test(
    'format 9 preserves boards, groups, combat, drafts and image ownership',
    () async {
      final bytes = await exporter.exportCampaign(campaignId);
      expect((unpack(bytes)['manifest'] as Map)['formatVersion'], 9);
      await importer.importCampaign(bytes);
      final boards = EncounterBoardRepositoryDrift(target);
      final board = (await boards.getById(boardId))!;
      expect(board.viewport.x, -200);
      expect(board.budget['pcCount'], 4);
      expect(
        (await boards.watchMinionGroups(encounterId).first).single.id,
        groupId,
      );
      expect(
        (await boards.watchMinionGroups(encounterId).first).single.instanceIds,
        (await EncounterBoardRepositoryDrift(
          source,
        ).watchMinionGroups(encounterId).first).single.instanceIds,
      );
      final node = (await CanvasRepositoryDrift(
        target,
      ).watchForBoard(boardId).first).firstWhere((n) => n.id == nodeId);
      expect((node.locked, node.collapsed), (true, true));
      final instance =
          (await EncounterRepositoryDrift(
            target,
          ).watchAdversaries(encounterId).first).firstWhere(
            (i) => i.id == instanceId,
          );
      expect((instance.currentHp, instance.currentStress), (2, 1));
      expect((await boards.getDraft(draftId))!.isCommitted, isTrue);
      final image = (await target.select(target.attachments).get()).single;
      expect(
        await File('${folder.path}/target/${image.id}.png').readAsBytes(),
        [1, 2, 3],
      );
      expect(
        (await target.select(target.canvasNodes).get()).any(
          (n) => n.id == image.ownerId,
        ),
        isTrue,
      );
    },
  );

  test(
    'legacy v8 canvas imports into its default board without resetting HP',
    () async {
      final data = unpack(await exporter.exportCampaign(campaignId));
      (data['manifest'] as Map)['formatVersion'] = 8;
      for (final field in [
        'canvasBoards',
        'minionGroups',
        'minionMembers',
        'budgetDrafts',
        'attachments',
      ]) {
        data.remove(field);
      }
      data['canvasNodes'] = (data['canvasNodes'] as List)
          .where((row) => row['boardId'] == storyBoardId(campaignId))
          .map((raw) {
            final row = Map<String, dynamic>.from(raw as Map);
            row.remove('boardId');
            row.remove('locked');
            row.remove('collapsed');
            return row;
          })
          .toList();
      await importer.importCampaign(repack(data));
      final nodes = await CanvasRepositoryDrift(
        target,
      ).watchAllForCampaign(campaignId).first;
      expect(nodes, hasLength(1));
      expect(nodes.single.boardId, storyBoardId(campaignId));
      expect(
        (await EncounterRepositoryDrift(
              target,
            ).watchAdversaries(encounterId).first)
            .firstWhere((i) => i.id == instanceId)
            .currentHp,
        2,
      );
    },
  );

  test(
    'foreign boards, invalid JSON and noncanonical Story Canvas IDs roll back',
    () async {
      final original = unpack(await exporter.exportCampaign(campaignId));
      final mutations = <void Function(Map<String, dynamic>)>[
        (data) =>
            (data['canvasBoards'] as List).first['campaignId'] = 'foreign',
        (data) => (data['canvasBoards'] as List).first['budgetJson'] = '[]',
        (data) => (data['minionMembers'] as List).first['instanceId'] =
            'foreign-instance',
        (data) => (data['canvasNodes'] as List).first['x'] = 1e100,
        (data) => (data['canvasBoards'] as List).firstWhere(
          (row) => row['encounterId'] == null,
        )['id'] = 'custom-story-id',
        (data) => (data['canvasBoards'] as List).firstWhere(
          (row) => row['encounterId'] != null,
        )['id'] = storyBoardId(campaignId),
        (data) => (data['canvasBoards'] as List).firstWhere(
          (row) => row['encounterId'] != null,
        )['id'] = 'story:another-campaign',
      ];
      for (final mutate in mutations) {
        final data = jsonDecode(jsonEncode(original)) as Map<String, dynamic>;
        mutate(data);
        await expectLater(
          importer.importCampaign(repack(data)),
          throwsA(isA<InvalidCampaignFileException>()),
        );
        expect(await target.select(target.campaigns).get(), isEmpty);
      }
      expect(await Directory('${folder.path}/target').exists(), isFalse);
    },
  );

  test(
    'an imported attachment cannot overwrite another campaign image',
    () async {
      final oldCampaign = await CampaignRepositoryDrift(
        target,
      ).create(name: 'Keep me');
      final oldNode = await CanvasRepositoryDrift(
        target,
      ).addImageNode(campaignId: oldCampaign.id, x: 0, y: 0);
      final storage = AttachmentService(
        target,
        Directory('${folder.path}/target'),
      );
      final oldImage = await storage.put(
        campaignId: oldCampaign.id,
        ownerType: 'canvasNode',
        ownerId: oldNode.id,
        role: 'image',
        extension: 'png',
        bytes: Uint8List.fromList([8, 9]),
      );
      final data = unpack(await exporter.exportCampaign(campaignId));
      (data['attachments'] as List).single['id'] = oldImage.id;
      await expectLater(
        importer.importCampaign(
          repack(
            data,
            files: {
              'attachments/${oldImage.id}.png': [1, 2, 3],
            },
          ),
        ),
        throwsA(isA<InvalidCampaignFileException>()),
      );
      expect(await storage.fileOf(oldImage).readAsBytes(), [8, 9]);
      expect(
        (await target.select(target.attachments).get()).single.campaignId,
        oldCampaign.id,
      );
      expect(
        (await target.select(target.campaigns).get()).single.id,
        oldCampaign.id,
      );
    },
  );

  test(
    'supported campaign-owned images preserve their associations on import',
    () async {
      final owners = await createImageOwners(source, campaignId);
      final storage = AttachmentService(
        source,
        Directory('${folder.path}/source'),
      );
      final images = <db.AttachmentRow>[];
      for (final entry in owners.entries) {
        images.add(
          await storage.put(
            campaignId: campaignId,
            ownerType: entry.key,
            ownerId: entry.value,
            role: entry.key == 'campaign'
                ? 'banner'
                : entry.key == 'character'
                ? 'portrait'
                : entry.key == 'map'
                ? 'base'
                : 'image',
            extension: 'png',
            bytes: Uint8List.fromList([images.length + 10]),
          ),
        );
      }
      await NoteRepositoryDrift(source).delete(owners['note']!);
      await WorldEntryRepositoryDrift(source).delete(owners['npc']!);
      await importer.importCampaign(await exporter.exportCampaign(campaignId));
      final imported = await target.select(target.attachments).get();
      final targetStorage = AttachmentService(
        target,
        Directory('${folder.path}/target'),
      );
      for (final image in images) {
        final restored = imported.singleWhere((row) => row.id == image.id);
        expect(
          (
            restored.campaignId,
            restored.ownerType,
            restored.ownerId,
            restored.role,
          ),
          (campaignId, image.ownerType, image.ownerId, image.role),
        );
        expect(
          await targetStorage.readBytes(restored),
          await storage.readBytes(image),
        );
      }
      expect(
        (await (target.select(
              target.notes,
            )..where((row) => row.id.equals(owners['note']!))).getSingle())
            .deletedAt,
        isNotNull,
      );
      expect(
        (await (target.select(
              target.worldEntries,
            )..where((row) => row.id.equals(owners['npc']!))).getSingle())
            .deletedAt,
        isNotNull,
      );
    },
  );

  test(
    'foreign same-type image owners are rejected before writes or association changes',
    () async {
      final other = await CampaignRepositoryDrift(
        target,
      ).create(name: 'Existing campaign');
      final owners = await createImageOwners(target, other.id);
      final storage = AttachmentService(
        target,
        Directory('${folder.path}/target'),
      );
      final existing = <db.AttachmentRow>[];
      for (final entry in owners.entries) {
        existing.add(
          await storage.put(
            campaignId: other.id,
            ownerType: entry.key,
            ownerId: entry.value,
            role: 'image',
            extension: 'png',
            bytes: Uint8List.fromList([44, 55]),
          ),
        );
      }
      final original = unpack(await exporter.exportCampaign(campaignId));
      final incomingId =
          (original['attachments'] as List).single['id'] as String;
      for (final formatVersion in [8, 9]) {
        for (final entry in owners.entries) {
          final data = jsonDecode(jsonEncode(original)) as Map<String, dynamic>;
          (data['manifest'] as Map)['formatVersion'] = formatVersion;
          final image =
              (data['attachments'] as List).single as Map<String, dynamic>;
          image['ownerType'] = entry.key;
          image['ownerId'] = entry.value;
          await expectLater(
            importer.importCampaign(
              repack(
                data,
                files: {
                  'attachments/$incomingId.png': [1, 2, 3],
                },
              ),
            ),
            throwsA(isA<InvalidCampaignFileException>()),
          );
          expect(
            (await target.select(target.campaigns).get()).single.id,
            other.id,
          );
          expect(
            await target.select(target.attachments).get(),
            hasLength(existing.length),
          );
          expect(
            await File('${folder.path}/target/$incomingId.png').exists(),
            isFalse,
          );
          for (final old in existing) {
            final row = await (target.select(
              target.attachments,
            )..where((row) => row.id.equals(old.id))).getSingle();
            expect(
              (row.campaignId, row.ownerType, row.ownerId),
              (old.campaignId, old.ownerType, old.ownerId),
            );
            expect(await storage.readBytes(row), [44, 55]);
          }
        }
      }
    },
  );

  test(
    'missing owners and mismatched world kinds are rejected before image IO',
    () async {
      final faction = await WorldEntryRepositoryDrift(source).create(
        campaignId: campaignId,
        kind: WorldEntryKind.faction,
        name: 'A faction',
      );
      final original = unpack(await exporter.exportCampaign(campaignId));
      final imageId = (original['attachments'] as List).single['id'] as String;
      for (final formatVersion in [8, 9]) {
        for (final owner in [
          if (formatVersion == 9) ('canvasNode', 'missing-node'),
          ('npc', faction.id),
          ('location', faction.id),
        ]) {
          final data = jsonDecode(jsonEncode(original)) as Map<String, dynamic>;
          (data['manifest'] as Map)['formatVersion'] = formatVersion;
          final image =
              (data['attachments'] as List).single as Map<String, dynamic>;
          image['ownerType'] = owner.$1;
          image['ownerId'] = owner.$2;
          await expectLater(
            importer.importCampaign(
              repack(
                data,
                files: {
                  'attachments/$imageId.png': [1, 2, 3],
                },
              ),
            ),
            throwsA(isA<InvalidCampaignFileException>()),
          );
          expect(await target.select(target.campaigns).get(), isEmpty);
          expect(await Directory('${folder.path}/target').exists(), isFalse);
        }
      }
    },
  );

  test(
    'removed image export excludes the undo orphan and imports normally',
    () async {
      final image = (await source.select(source.attachments).get()).single;
      final storage = AttachmentService(
        source,
        Directory('${folder.path}/source'),
      );
      await CanvasRepositoryDrift(source).removeNode(image.ownerId);
      expect(await storage.fileOf(image).exists(), isTrue);
      expect(await source.select(source.attachments).get(), hasLength(1));
      final bytes = await exporter.exportCampaign(campaignId);
      final data = unpack(bytes);
      expect(data['attachments'], isEmpty);
      expect(
        ZipDecoder()
            .decodeBytes(bytes)
            .findFile('attachments/${image.id}.${image.extension}'),
        isNull,
      );
      // Export leaves the source file available for the existing layout undo.
      expect(await storage.fileOf(image).exists(), isTrue);
      await importer.importCampaign(bytes);
      expect(
        (await target.select(target.campaigns).get()).single.id,
        campaignId,
      );
      expect(await target.select(target.attachments).get(), isEmpty);
      expect(
        (await target.select(target.canvasNodes).get()).any(
          (node) => node.id == image.ownerId,
        ),
        isFalse,
      );
    },
  );

  test(
    'legacy v8 skips an orphan image absent from archive and receiving database',
    () async {
      final data = unpack(await exporter.exportCampaign(campaignId));
      final image =
          (data['attachments'] as List).single as Map<String, dynamic>;
      (data['manifest'] as Map)['formatVersion'] = 8;
      for (final field in [
        'canvasBoards',
        'minionGroups',
        'minionMembers',
        'budgetDrafts',
      ]) {
        data.remove(field);
      }
      data['canvasNodes'] = (data['canvasNodes'] as List)
          .where((node) => node['boardId'] == storyBoardId(campaignId))
          .map((raw) {
            final node = Map<String, dynamic>.from(raw as Map);
            node.remove('boardId');
            node.remove('locked');
            node.remove('collapsed');
            return node;
          })
          .toList();
      await importer.importCampaign(
        repack(
          data,
          files: {
            'attachments/${image['id']}.${image['extension']}': [1, 2, 3],
          },
        ),
      );
      expect(
        (await target.select(target.campaigns).get()).single.id,
        campaignId,
      );
      expect(await target.select(target.attachments).get(), isEmpty);
      expect(await Directory('${folder.path}/target').exists(), isFalse);
      expect(
        await CanvasRepositoryDrift(
          target,
        ).watchAllForCampaign(campaignId).first,
        hasLength(1),
      );
    },
  );

  test(
    'an image of a skipped legacy encounter instance is dropped with its owner',
    () async {
      final data = unpack(await exporter.exportCampaign(campaignId));
      final image =
          (data['attachments'] as List).single as Map<String, dynamic>;
      final imageId = image['id'] as String;
      image['ownerType'] = 'encounterAdversary';
      image['ownerId'] = instanceId;
      // The existing importer skips encounter instances whose template cannot
      // be resolved on this installation, retaining recoverable board targets.
      data['adversaries'] = <Object>[];
      for (final instance in data['encounterAdversaries'] as List) {
        instance['builtinAdversaryName'] = 'Unavailable retired adversary';
      }
      await importer.importCampaign(
        repack(
          data,
          files: {
            'attachments/$imageId.png': [1, 2, 3],
          },
        ),
      );
      expect(await target.select(target.encounterAdversaries).get(), isEmpty);
      expect(await target.select(target.attachments).get(), isEmpty);
      expect(
        await File('${folder.path}/target/$imageId.png').exists(),
        isFalse,
      );
      expect(
        (await target.select(target.campaigns).get()).single.id,
        campaignId,
      );
    },
  );

  test(
    'an unregistered existing image is not overwritten or cleaned up',
    () async {
      final data = unpack(await exporter.exportCampaign(campaignId));
      final id = (data['attachments'] as List).single['id'] as String;
      final existing = File('${folder.path}/target/$id.png');
      await existing.parent.create(recursive: true);
      await existing.writeAsBytes([6, 7]);
      await expectLater(
        importer.importCampaign(
          repack(
            data,
            files: {
              'attachments/$id.png': [1, 2, 3],
            },
          ),
        ),
        throwsA(isA<InvalidCampaignFileException>()),
      );
      expect(await existing.readAsBytes(), [6, 7]);
      expect(await target.select(target.campaigns).get(), isEmpty);
    },
  );

  test(
    'rollback removes only images newly created by the failed import',
    () async {
      final oldCampaign = await CampaignRepositoryDrift(
        target,
      ).create(name: 'Keep me');
      await target
          .into(target.canvasNodes)
          .insert(
            db.CanvasNodesCompanion.insert(
              id: Value(nodeId),
              campaignId: oldCampaign.id,
            ),
          );
      final data = unpack(await exporter.exportCampaign(campaignId));
      final id = (data['attachments'] as List).single['id'] as String;
      await expectLater(
        importer.importCampaign(
          repack(
            data,
            files: {
              'attachments/$id.png': [1, 2, 3],
            },
          ),
        ),
        throwsA(anything),
      );
      expect(await File('${folder.path}/target/$id.png').exists(), isFalse);
      expect(
        (await target.select(target.campaigns).get()).single.id,
        oldCampaign.id,
      );
      expect((await target.select(target.canvasNodes).get()).single.id, nodeId);
    },
  );

  test(
    'unsafe attachment names are rejected at import and storage boundaries',
    () async {
      final original = unpack(await exporter.exportCampaign(campaignId));
      final sentinel = File('${folder.path}/outside.png');
      await sentinel.writeAsBytes([77, 88]);
      final storage = AttachmentService(
        target,
        Directory('${folder.path}/target'),
      );
      for (final unsafe in [
        '../outside',
        r'..\outside',
        '/outside',
        r'C:\outside',
        'C:outside',
        r'folder\outside',
        'CON',
      ]) {
        final data = jsonDecode(jsonEncode(original)) as Map<String, dynamic>;
        final image =
            (data['attachments'] as List).single as Map<String, dynamic>;
        image['id'] = unsafe;
        final row = db.AttachmentRow.fromJson(image);
        expect(
          () => storage.fileOf(row),
          throwsA(isA<InvalidAttachmentException>()),
        );
        await expectLater(
          importer.importCampaign(
            repack(
              data,
              files: {
                'attachments/$unsafe.png': [1, 2, 3],
              },
            ),
          ),
          throwsA(isA<InvalidCampaignFileException>()),
        );
        expect(await sentinel.readAsBytes(), [77, 88]);
        expect(await Directory('${folder.path}/target').exists(), isFalse);
        expect(await target.select(target.campaigns).get(), isEmpty);
      }
    },
  );
}
