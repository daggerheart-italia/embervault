import 'package:drift/native.dart';
import 'package:embervault/data/db/app_database.dart';
import 'package:embervault/features/campaigns/data/campaign_repository_drift.dart';
import 'package:embervault/features/world/data/world_entry_repository_drift.dart';
import 'package:embervault/features/world/domain/world_entry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late WorldEntryRepositoryDrift repo;
  late String campaignId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = WorldEntryRepositoryDrift(db);
    campaignId = (await CampaignRepositoryDrift(db).create(name: 'C')).id;
  });

  tearDown(() => db.close());

  test('entries are separated by kind, edited and deleted', () async {
    await repo.create(
      campaignId: campaignId,
      kind: WorldEntryKind.npc,
      name: 'Mira',
    );
    await repo.create(
      campaignId: campaignId,
      kind: WorldEntryKind.place,
      name: 'Porto',
    );

    final npcs = await repo.watch(campaignId, WorldEntryKind.npc).first;
    expect(npcs.map((e) => e.name), ['Mira']);

    await repo.update(npcs.single.id, description: 'Fabbra');
    expect(
      (await repo.watch(campaignId, WorldEntryKind.npc).first)
          .single
          .description,
      'Fabbra',
    );

    await repo.delete(npcs.single.id);
    expect(await repo.watch(campaignId, WorldEntryKind.npc).first, isEmpty);
    expect(
      await repo.watch(campaignId, WorldEntryKind.place).first,
      hasLength(1),
    );
  });
}
