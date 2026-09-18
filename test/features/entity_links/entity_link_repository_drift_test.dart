import 'package:drift/native.dart';
import 'package:embervault/core/constants/entity_types.dart';
import 'package:embervault/data/db/app_database.dart';
import 'package:embervault/features/campaigns/data/campaign_repository_drift.dart';
import 'package:embervault/features/entity_links/data/entity_link_repository_drift.dart';
import 'package:embervault/features/entity_links/domain/entity_link.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late EntityLinkRepositoryDrift links;
  late String campaignId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    links = EntityLinkRepositoryDrift(db);
    final campaign = await CampaignRepositoryDrift(
      db,
    ).create(name: 'Test Campaign');
    campaignId = campaign.id;
  });

  tearDown(() => db.close());

  test(
    'replaceLinksFrom creates links that show up as backlinks on the target',
    () async {
      await links.replaceLinksFrom(
        campaignId: campaignId,
        sourceType: EntityTypes.note,
        sourceId: 'note-a',
        targets: [const EntityRef(EntityTypes.note, 'note-b')],
      );

      final backlinks = await links
          .watchBacklinks(EntityTypes.note, 'note-b')
          .first;

      expect(backlinks, hasLength(1));
      expect(backlinks.single.sourceId, 'note-a');
    },
  );

  test(
    'replaceLinksFrom fully replaces the previous set of outgoing links',
    () async {
      await links.replaceLinksFrom(
        campaignId: campaignId,
        sourceType: EntityTypes.note,
        sourceId: 'note-a',
        targets: [const EntityRef(EntityTypes.note, 'note-b')],
      );

      await links.replaceLinksFrom(
        campaignId: campaignId,
        sourceType: EntityTypes.note,
        sourceId: 'note-a',
        targets: [const EntityRef(EntityTypes.note, 'note-c')],
      );

      expect(
        await links.watchBacklinks(EntityTypes.note, 'note-b').first,
        isEmpty,
      );
      expect(
        await links.watchBacklinks(EntityTypes.note, 'note-c').first,
        hasLength(1),
      );
    },
  );

  test(
    'replaceLinksFrom with an empty target list clears outgoing links',
    () async {
      await links.replaceLinksFrom(
        campaignId: campaignId,
        sourceType: EntityTypes.note,
        sourceId: 'note-a',
        targets: [const EntityRef(EntityTypes.note, 'note-b')],
      );

      await links.replaceLinksFrom(
        campaignId: campaignId,
        sourceType: EntityTypes.note,
        sourceId: 'note-a',
        targets: const [],
      );

      expect(
        await links.watchBacklinks(EntityTypes.note, 'note-b').first,
        isEmpty,
      );
    },
  );

  test(
    'watchOutgoingLinks returns links originating from the entity',
    () async {
      await links.replaceLinksFrom(
        campaignId: campaignId,
        sourceType: EntityTypes.note,
        sourceId: 'note-a',
        targets: [const EntityRef(EntityTypes.character, 'char-1')],
      );

      final outgoing = await links
          .watchOutgoingLinks(EntityTypes.note, 'note-a')
          .first;

      expect(outgoing, hasLength(1));
      expect(outgoing.single.targetType, EntityTypes.character);
      expect(outgoing.single.targetId, 'char-1');
    },
  );

  test(
    'watchAllForCampaign returns every link regardless of source/target',
    () async {
      await links.replaceLinksFrom(
        campaignId: campaignId,
        sourceType: EntityTypes.note,
        sourceId: 'note-a',
        targets: [const EntityRef(EntityTypes.note, 'note-b')],
      );
      await links.addLink(
        campaignId: campaignId,
        sourceType: EntityTypes.encounter,
        sourceId: 'enc-1',
        targetType: EntityTypes.note,
        targetId: 'note-a',
      );

      expect(await links.watchAllForCampaign(campaignId).first, hasLength(2));
    },
  );

  test('addLink is a no-op if the link already exists', () async {
    await links.addLink(
      campaignId: campaignId,
      sourceType: EntityTypes.note,
      sourceId: 'note-a',
      targetType: EntityTypes.note,
      targetId: 'note-b',
    );
    await links.addLink(
      campaignId: campaignId,
      sourceType: EntityTypes.note,
      sourceId: 'note-a',
      targetType: EntityTypes.note,
      targetId: 'note-b',
    );

    expect(await links.watchAllForCampaign(campaignId).first, hasLength(1));
  });

  test('removeLink deletes exactly that link', () async {
    await links.addLink(
      campaignId: campaignId,
      sourceType: EntityTypes.note,
      sourceId: 'note-a',
      targetType: EntityTypes.note,
      targetId: 'note-b',
    );
    final link = (await links.watchAllForCampaign(campaignId).first).single;

    await links.removeLink(link.id);

    expect(await links.watchAllForCampaign(campaignId).first, isEmpty);
  });

  test('replaceLinksFrom is scoped by relationLabel — re-syncing wikilinks '
      "doesn't wipe a manually-added link from the same source", () async {
    await links.addLink(
      campaignId: campaignId,
      sourceType: EntityTypes.note,
      sourceId: 'note-a',
      targetType: EntityTypes.character,
      targetId: 'char-1',
    );

    await links.replaceLinksFrom(
      campaignId: campaignId,
      sourceType: EntityTypes.note,
      sourceId: 'note-a',
      targets: [const EntityRef(EntityTypes.note, 'note-b')],
      relationLabel: 'wikilink',
    );

    final outgoing = await links
        .watchOutgoingLinks(EntityTypes.note, 'note-a')
        .first;
    expect(outgoing, hasLength(2));
    expect(
      outgoing.any((l) => l.targetId == 'char-1'),
      isTrue,
      reason: 'the manual link must survive a wikilink-only re-sync',
    );
    expect(outgoing.any((l) => l.targetId == 'note-b'), isTrue);
  });
}
