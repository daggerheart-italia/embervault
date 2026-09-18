import 'package:drift/native.dart';
import 'package:embervault/data/db/app_database.dart';
import 'package:embervault/features/campaigns/data/campaign_repository_drift.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late CampaignRepositoryDrift repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = CampaignRepositoryDrift(db);
  });

  tearDown(() => db.close());

  test('create returns a campaign with a generated id', () async {
    final campaign = await repository.create(
      name: 'Frostreach',
      description: 'A cold campaign',
    );

    expect(campaign.id, isNotEmpty);
    expect(campaign.name, 'Frostreach');
    expect(campaign.description, 'A cold campaign');
  });

  test(
    'watchAllSummaries emits created campaigns with a session count of 0',
    () async {
      await repository.create(name: 'Frostreach');

      final summaries = await repository.watchAllSummaries().first;

      expect(summaries, hasLength(1));
      expect(summaries.single.campaign.name, 'Frostreach');
      expect(summaries.single.sessionCount, 0);
    },
  );

  test(
    'watchAllSummaries counts sessions belonging to each campaign',
    () async {
      final campaign = await repository.create(name: 'Frostreach');
      await db
          .into(db.sessions)
          .insert(
            SessionsCompanion.insert(
              campaignId: campaign.id,
              number: 1,
              date: DateTime(2026, 1, 1),
            ),
          );
      await db
          .into(db.sessions)
          .insert(
            SessionsCompanion.insert(
              campaignId: campaign.id,
              number: 2,
              date: DateTime(2026, 1, 8),
            ),
          );

      final summaries = await repository.watchAllSummaries().first;

      expect(summaries.single.sessionCount, 2);
    },
  );

  test('update changes name and description without touching the id', () async {
    final campaign = await repository.create(name: 'Old name');

    await repository.update(
      campaign.id,
      name: 'New name',
      description: 'New description',
    );

    final updated = await repository.watchById(campaign.id).first;
    expect(updated!.id, campaign.id);
    expect(updated.name, 'New name');
    expect(updated.description, 'New description');
  });

  test('delete removes the campaign', () async {
    final campaign = await repository.create(name: 'Doomed campaign');

    await repository.delete(campaign.id);

    final result = await repository.watchById(campaign.id).first;
    expect(result, isNull);
  });

  test('new campaigns start at 0 Fear', () async {
    final campaign = await repository.create(name: 'Frostreach');
    expect(campaign.fear, 0);
  });

  test('adjustFear adds the delta and records history', () async {
    final campaign = await repository.create(name: 'Frostreach');

    await repository.adjustFear(campaign.id, 3);
    var updated = await repository.watchById(campaign.id).first;
    expect(updated!.fear, 3);

    await repository.adjustFear(campaign.id, -1);
    updated = await repository.watchById(campaign.id).first;
    expect(updated!.fear, 2);

    final history = await db.select(db.fearHistory).get();
    expect(history.map((h) => h.delta), [3, -1]);
    expect(history.map((h) => h.newValue), [3, 2]);
  });

  test('adjustFear never goes below 0', () async {
    final campaign = await repository.create(name: 'Frostreach');

    await repository.adjustFear(campaign.id, -5);

    final updated = await repository.watchById(campaign.id).first;
    expect(updated!.fear, 0);
  });

  test('resetFear sets Fear back to 0', () async {
    final campaign = await repository.create(name: 'Frostreach');
    await repository.adjustFear(campaign.id, 7);

    await repository.resetFear(campaign.id);

    final updated = await repository.watchById(campaign.id).first;
    expect(updated!.fear, 0);
  });
}
