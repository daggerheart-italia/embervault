import 'package:drift/native.dart';
import 'package:embervault/core/constants/entity_types.dart';
import 'package:embervault/data/db/app_database.dart';
import 'package:embervault/features/campaigns/data/campaign_repository_drift.dart';
import 'package:embervault/features/tags/data/tag_repository_drift.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late TagRepositoryDrift tags;
  late String campaignId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    tags = TagRepositoryDrift(db);
    final campaign = await CampaignRepositoryDrift(
      db,
    ).create(name: 'Test Campaign');
    campaignId = campaign.id;
  });

  tearDown(() => db.close());

  test('setTagsForEntity creates new campaign tags on first use', () async {
    await tags.setTagsForEntity(
      campaignId: campaignId,
      entityType: EntityTypes.note,
      entityId: 'note-a',
      tagNames: ['npc', 'quest-hook'],
    );

    final entityTags = await tags
        .watchTagsForEntity(EntityTypes.note, 'note-a')
        .first;
    expect(entityTags.map((t) => t.name), containsAll(['npc', 'quest-hook']));

    final campaignTags = await tags.watchAllForCampaign(campaignId).first;
    expect(campaignTags.map((t) => t.name), containsAll(['npc', 'quest-hook']));
  });

  test(
    'setTagsForEntity reuses an existing campaign tag instead of duplicating it',
    () async {
      await tags.setTagsForEntity(
        campaignId: campaignId,
        entityType: EntityTypes.note,
        entityId: 'note-a',
        tagNames: ['npc'],
      );
      await tags.setTagsForEntity(
        campaignId: campaignId,
        entityType: EntityTypes.note,
        entityId: 'note-b',
        tagNames: ['npc'],
      );

      final campaignTags = await tags.watchAllForCampaign(campaignId).first;
      expect(campaignTags.where((t) => t.name == 'npc'), hasLength(1));
    },
  );

  test('setTagsForEntity replaces the full tag set for that entity', () async {
    await tags.setTagsForEntity(
      campaignId: campaignId,
      entityType: EntityTypes.note,
      entityId: 'note-a',
      tagNames: ['npc', 'quest-hook'],
    );

    await tags.setTagsForEntity(
      campaignId: campaignId,
      entityType: EntityTypes.note,
      entityId: 'note-a',
      tagNames: ['npc'],
    );

    final entityTags = await tags
        .watchTagsForEntity(EntityTypes.note, 'note-a')
        .first;
    expect(entityTags.map((t) => t.name), ['npc']);
  });
}
