import 'package:drift/native.dart';
import 'package:embervault/core/constants/entity_types.dart';
import 'package:embervault/data/db/app_database.dart';
import 'package:embervault/features/campaigns/data/campaign_repository_drift.dart';
import 'package:embervault/features/story_canvas/data/canvas_repository_drift.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late CanvasRepositoryDrift canvas;
  late String campaignId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    canvas = CanvasRepositoryDrift(db);
    final campaign = await CampaignRepositoryDrift(
      db,
    ).create(name: 'Test Campaign');
    campaignId = campaign.id;
  });

  tearDown(() => db.close());

  test('addStickyNode creates a node with no entity attached', () async {
    final node = await canvas.addStickyNode(
      campaignId: campaignId,
      x: 10,
      y: 20,
    );

    expect(node.isSticky, isTrue);
    expect(node.x, 10);
    expect(node.y, 20);
  });

  test(
    'addEntityNode is a no-op if that entity is already on the canvas',
    () async {
      await canvas.addEntityNode(
        campaignId: campaignId,
        entityType: EntityTypes.note,
        entityId: 'note-a',
        x: 0,
        y: 0,
      );
      await canvas.addEntityNode(
        campaignId: campaignId,
        entityType: EntityTypes.note,
        entityId: 'note-a',
        x: 999,
        y: 999,
      );

      final nodes = await canvas.watchAllForCampaign(campaignId).first;
      expect(nodes, hasLength(1));
      expect(
        nodes.single.x,
        0,
        reason: 'the second call must not move the existing node',
      );
    },
  );

  test('updatePosition persists new coordinates', () async {
    final node = await canvas.addStickyNode(campaignId: campaignId, x: 0, y: 0);

    await canvas.updatePosition(node.id, 50, 75);

    final updated = (await canvas.watchAllForCampaign(campaignId).first).single;
    expect(updated.x, 50);
    expect(updated.y, 75);
  });

  test('updateStickyText persists the new text', () async {
    final node = await canvas.addStickyNode(campaignId: campaignId, x: 0, y: 0);

    await canvas.updateStickyText(node.id, 'Remember the ambush');

    final updated = (await canvas.watchAllForCampaign(campaignId).first).single;
    expect(updated.stickyText, 'Remember the ambush');
  });

  test('removeNode deletes it', () async {
    final node = await canvas.addStickyNode(campaignId: campaignId, x: 0, y: 0);

    await canvas.removeNode(node.id);

    expect(await canvas.watchAllForCampaign(campaignId).first, isEmpty);
  });
}
