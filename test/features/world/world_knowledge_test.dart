import 'dart:convert';
import 'dart:typed_data';
import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:embervault/data/db/app_database.dart' as db;
import 'package:embervault/features/campaigns/data/campaign_repository_drift.dart';
import 'package:embervault/features/world/data/world_entry_repository_drift.dart';
import 'package:embervault/features/world/domain/world_entry.dart';
import 'package:embervault/features/notes/data/note_repository_drift.dart';
import 'package:embervault/features/notes/data/note_link_sync.dart';
import 'package:embervault/features/entity_links/data/entity_link_repository_drift.dart';
import 'package:embervault/features/entity_links/data/entity_lookup_repository_drift.dart';
import 'package:embervault/features/tags/data/tag_repository_drift.dart';
import 'package:embervault/features/story_canvas/data/canvas_repository_drift.dart';
import 'package:embervault/features/global_search/data/global_search_repository_drift.dart';
import 'package:embervault/features/data_portability/data/campaign_portability_service.dart';
import 'package:embervault/features/data_portability/domain/campaign_portability_exceptions.dart';

void main() {
  test(
    'typed world metadata, links, tags, graph nodes, search and export round trip',
    () async {
      final database = db.AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final campaign = await CampaignRepositoryDrift(
        database,
      ).create(name: 'Lumen');
      final notes = NoteRepositoryDrift(database);
      final note = await notes.create(
        campaignId: campaign.id,
        title: 'Arrival',
      );
      final world = WorldEntryRepositoryDrift(database);
      final npc = await world.create(
        campaignId: campaign.id,
        kind: WorldEntryKind.npc,
        name: 'Mara',
        description: 'Meet [[Arrival]].',
      );
      final place = await world.create(
        campaignId: campaign.id,
        kind: WorldEntryKind.place,
        name: 'North gate',
      );
      final properties = [
        const WorldProperty(
          id: 'allegiance',
          name: 'Allegiance',
          type: WorldPropertyType.text,
          value: 'Dawnward',
        ),
        const WorldProperty(
          id: 'age',
          name: 'Age',
          type: WorldPropertyType.number,
          value: 38,
        ),
        const WorldProperty(
          id: 'ally',
          name: 'Ally',
          type: WorldPropertyType.flag,
          value: true,
        ),
        const WorldProperty(
          id: 'festival',
          name: 'Festival',
          type: WorldPropertyType.date,
          value: '2026-12-09',
        ),
      ];
      await Future.wait([
        for (final property in properties) world.putProperty(npc.id, property),
      ]);
      expect((await world.watchById(npc.id).first)!.properties.length, 4);
      expect(
        () => world.putProperty(
          npc.id,
          const WorldProperty(
            id: 'invalid',
            name: 'Date',
            type: WorldPropertyType.date,
            value: '2026-02-31',
          ),
        ),
        throwsArgumentError,
      );
      await world.putBlock(
        npc.id,
        const WorldBlock(
          id: 'b1',
          title: 'Motives',
          content: 'Keep [[Arrival]] safe.',
        ),
      );
      await world.putBlock(
        npc.id,
        const WorldBlock(
          id: 'b2',
          title: 'Secrets',
          content: 'A secret silver key.',
        ),
      );
      await world.reorderBlocks(npc.id, ['b2', 'b1']);
      final links = EntityLinkRepositoryDrift(database);
      await links.addLink(
        campaignId: campaign.id,
        sourceType: 'npc',
        sourceId: npc.id,
        targetType: 'location',
        targetId: place.id,
      );
      final lookup = EntityLookupRepositoryDrift(database);
      await syncNoteWikilinks(
        noteRepository: notes,
        entityLinkRepository: links,
        campaignId: campaign.id,
        noteId: note.id,
        content: '[[Mara]]',
        resolveTitle: (title) => lookup.findByTitle(campaign.id, title),
      );
      expect(
        (await links.watchBacklinks('npc', npc.id).first).single.sourceId,
        note.id,
      );
      expect((await links.watchOutgoingLinks('npc', npc.id).first).length, 2);
      await TagRepositoryDrift(database).setTagsForEntity(
        campaignId: campaign.id,
        entityType: 'npc',
        entityId: npc.id,
        tagNames: ['ally'],
      );
      await CanvasRepositoryDrift(database).addEntityNode(
        campaignId: campaign.id,
        entityType: 'npc',
        entityId: npc.id,
        x: 20,
        y: 30,
      );
      final search = GlobalSearchRepositoryDrift(database);
      expect((await search.search('Dawnward')).single.id, npc.id);
      expect((await search.search('silver')).single.id, npc.id);
      expect((await lookup.lookup('location', place.id))!.name, 'North gate');
      final bytes = await CampaignPortabilityService(
        database,
      ).exportCampaign(campaign.id);
      final other = db.AppDatabase(NativeDatabase.memory());
      addTearDown(other.close);
      await CampaignPortabilityService(other).importCampaign(bytes);
      final imported = (await WorldEntryRepositoryDrift(
        other,
      ).watchById(npc.id).first)!;
      expect(
        imported.properties.map((p) => p.toJson()).toList(),
        properties.map((p) => p.toJson()).toList(),
      );
      expect(imported.blocks.map((b) => b.id), ['b2', 'b1']);
      expect(
        (await GlobalSearchRepositoryDrift(other).search('Dawnward')).single.id,
        npc.id,
      );
      expect((await other.select(other.entityTags).get()).length, 1);
      expect((await other.select(other.entityLinks).get()).length, 3);
      await world.delete(npc.id); // soft delete: out of search, data kept
      expect(await search.search('Dawnward'), isEmpty);
      await world.restore(npc.id);
      expect(await search.search('Dawnward'), isNotEmpty);
      await world.delete(npc.id);
      await world.purge(npc.id);
      expect(await links.watchBacklinks('npc', npc.id).first, isEmpty);
      expect(await database.select(database.entityTags).get(), isEmpty);
      expect(await database.select(database.canvasNodes).get(), isEmpty);
    },
  );
  test(
    'invalid imported world metadata fails before inserting the campaign',
    () async {
      final source = db.AppDatabase(NativeDatabase.memory());
      addTearDown(source.close);
      final campaign = await CampaignRepositoryDrift(
        source,
      ).create(name: 'Source');
      await WorldEntryRepositoryDrift(source).create(
        campaignId: campaign.id,
        kind: WorldEntryKind.faction,
        name: 'Guild',
      );
      final bytes = await CampaignPortabilityService(
        source,
      ).exportCampaign(campaign.id);
      final archive = ZipDecoder().decodeBytes(bytes);
      final data =
          jsonDecode(
                utf8.decode(
                  archive.findFile('data.json')!.content as List<int>,
                ),
              )
              as Map<String, dynamic>;
      (data['worldEntries'] as List).first['propertiesJson'] =
          '[{"id":"bad","name":"Bad","type":"number","value":"oops"}]';
      final contents = utf8.encode(jsonEncode(data));
      final corrupt = ZipEncoder().encode(
        Archive()..addFile(ArchiveFile('data.json', contents.length, contents)),
      );
      final target = db.AppDatabase(NativeDatabase.memory());
      addTearDown(target.close);
      await expectLater(
        CampaignPortabilityService(
          target,
        ).importCampaign(Uint8List.fromList(corrupt)),
        throwsA(isA<InvalidCampaignFileException>()),
      );
      expect(await target.select(target.campaigns).get(), isEmpty);
    },
  );
}
