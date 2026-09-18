import 'package:drift/native.dart';
import 'package:embervault/data/db/app_database.dart';
import 'package:embervault/features/campaigns/data/campaign_repository_drift.dart';
import 'package:embervault/features/countdowns/data/countdown_repository_drift.dart';
import 'package:embervault/features/countdowns/domain/countdown.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late CountdownRepositoryDrift countdowns;
  late String campaignId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    countdowns = CountdownRepositoryDrift(db);
    final campaign = await CampaignRepositoryDrift(
      db,
    ).create(name: 'Test Campaign');
    campaignId = campaign.id;
  });

  tearDown(() => db.close());

  test('create starts at 0 and is not completed', () async {
    final countdown = await countdowns.create(
      campaignId: campaignId,
      name: 'The bridge collapses',
      type: CountdownType.segmented,
      maxValue: 6,
    );

    expect(countdown.currentValue, 0);
    expect(countdown.maxValue, 6);
    expect(countdown.isCompleted, isFalse);
  });

  test('adjust clamps between 0 and maxValue', () async {
    final countdown = await countdowns.create(
      campaignId: campaignId,
      name: 'The bridge collapses',
      type: CountdownType.numeric,
      maxValue: 4,
    );

    await countdowns.adjust(countdown.id, 100);
    expect(
      (await countdowns.watchAllForCampaign(campaignId).first)
          .single
          .currentValue,
      4,
    );

    await countdowns.adjust(countdown.id, -100);
    expect(
      (await countdowns.watchAllForCampaign(campaignId).first)
          .single
          .currentValue,
      0,
    );
  });

  test('reset clears both current value and completed flag', () async {
    final countdown = await countdowns.create(
      campaignId: campaignId,
      name: 'The bridge collapses',
      type: CountdownType.numeric,
      maxValue: 4,
    );
    await countdowns.adjust(countdown.id, 4);
    await countdowns.setCompleted(countdown.id, true);

    await countdowns.reset(countdown.id);

    final result =
        (await countdowns.watchAllForCampaign(campaignId).first).single;
    expect(result.currentValue, 0);
    expect(result.isCompleted, isFalse);
  });

  test('watchAllForCampaign orders pinned countdowns first', () async {
    await countdowns.create(
      campaignId: campaignId,
      name: 'Unpinned',
      type: CountdownType.numeric,
      maxValue: 4,
    );
    final pinned = await countdowns.create(
      campaignId: campaignId,
      name: 'Pinned',
      type: CountdownType.numeric,
      maxValue: 4,
    );
    await countdowns.setPinned(pinned.id, true);

    final all = await countdowns.watchAllForCampaign(campaignId).first;
    expect(all.first.name, 'Pinned');
  });

  test('delete removes the countdown', () async {
    final countdown = await countdowns.create(
      campaignId: campaignId,
      name: 'Doomed',
      type: CountdownType.numeric,
      maxValue: 4,
    );

    await countdowns.delete(countdown.id);

    expect(await countdowns.watchAllForCampaign(campaignId).first, isEmpty);
  });
}
