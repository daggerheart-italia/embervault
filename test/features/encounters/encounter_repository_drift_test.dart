import 'package:drift/native.dart';
import 'package:embervault/data/db/app_database.dart' hide Encounter;
import 'package:embervault/features/adversaries/data/adversary_repository_drift.dart';
import 'package:embervault/features/campaigns/data/campaign_repository_drift.dart';
import 'package:embervault/features/encounters/data/encounter_repository_drift.dart';
import 'package:embervault/features/encounters/domain/encounter.dart';
import 'package:embervault/features/environments/data/environment_repository_drift.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late EncounterRepositoryDrift encounters;
  late AdversaryRepositoryDrift adversaries;
  late String campaignId;
  late String raiderId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    encounters = EncounterRepositoryDrift(db);
    adversaries = AdversaryRepositoryDrift(db);
    final campaign = await CampaignRepositoryDrift(
      db,
    ).create(name: 'Test Campaign');
    campaignId = campaign.id;
    final raider = await adversaries.createHomebrew(
      campaignId: campaignId,
      name: 'Raider',
      role: 'Standard',
      hpMax: 6,
      stressMax: 3,
    );
    raiderId = raider.id;
  });

  tearDown(() => db.close());

  test('create starts in prepared status', () async {
    final encounter = await encounters.create(
      campaignId: campaignId,
      name: 'Ambush',
    );
    expect(encounter.status, EncounterStatus.prepared);
  });

  test(
    'addAdversary starts the instance at the template max HP and 0 stress',
    () async {
      final encounter = await encounters.create(
        campaignId: campaignId,
        name: 'Ambush',
      );

      await encounters.addAdversary(encounter.id, raiderId);

      final list = await encounters.watchAdversaries(encounter.id).first;
      expect(list.single.displayName, 'Raider');
      expect(list.single.currentHp, 6);
      expect(list.single.currentStress, 0);
      expect(list.single.isDefeated, isFalse);
    },
  );

  test('adjustStat clamps hp between 0 and the template max', () async {
    final encounter = await encounters.create(
      campaignId: campaignId,
      name: 'Ambush',
    );
    await encounters.addAdversary(encounter.id, raiderId);
    final instanceId =
        (await encounters.watchAdversaries(encounter.id).first).single.id;

    await encounters.adjustStat(instanceId, EncounterAdversaryStat.hp, -100);
    expect(
      (await encounters.watchAdversaries(encounter.id).first).single.currentHp,
      0,
    );

    await encounters.adjustStat(instanceId, EncounterAdversaryStat.hp, 100);
    expect(
      (await encounters.watchAdversaries(encounter.id).first).single.currentHp,
      6,
    );
  });

  test('duplicateAdversary numbers the clone and resets its stats', () async {
    final encounter = await encounters.create(
      campaignId: campaignId,
      name: 'Ambush',
    );
    await encounters.addAdversary(encounter.id, raiderId);
    final original =
        (await encounters.watchAdversaries(encounter.id).first).single;
    await encounters.adjustStat(original.id, EncounterAdversaryStat.hp, -3);

    await encounters.duplicateAdversary(original.id);

    final list = await encounters.watchAdversaries(encounter.id).first;
    expect(list, hasLength(2));
    final clone = list.firstWhere((a) => a.id != original.id);
    expect(clone.displayName, 'Raider #2');
    expect(
      clone.currentHp,
      6,
      reason: 'the clone starts fresh, not copying the damaged HP',
    );
  });

  test('setDefeated marks the instance without removing it', () async {
    final encounter = await encounters.create(
      campaignId: campaignId,
      name: 'Ambush',
    );
    await encounters.addAdversary(encounter.id, raiderId);
    final instanceId =
        (await encounters.watchAdversaries(encounter.id).first).single.id;

    await encounters.setDefeated(instanceId, true);

    final list = await encounters.watchAdversaries(encounter.id).first;
    expect(list.single.isDefeated, isTrue);
  });

  test('removeAdversary deletes the instance', () async {
    final encounter = await encounters.create(
      campaignId: campaignId,
      name: 'Ambush',
    );
    await encounters.addAdversary(encounter.id, raiderId);
    final instanceId =
        (await encounters.watchAdversaries(encounter.id).first).single.id;

    await encounters.removeAdversary(instanceId);

    expect(await encounters.watchAdversaries(encounter.id).first, isEmpty);
  });

  test('setEnvironment can both set and clear', () async {
    final encounter = await encounters.create(
      campaignId: campaignId,
      name: 'Ambush',
    );
    final environment = await EnvironmentRepositoryDrift(
      db,
    ).createHomebrew(campaignId: campaignId, name: 'Ruined Bridge');

    await encounters.setEnvironment(encounter.id, environment.id);
    expect(
      (await encounters.watchById(encounter.id).first)!.environmentId,
      environment.id,
    );

    await encounters.setEnvironment(encounter.id, null);
    expect(
      (await encounters.watchById(encounter.id).first)!.environmentId,
      isNull,
    );
  });

  test('setStatus transitions prepared -> active -> completed', () async {
    final encounter = await encounters.create(
      campaignId: campaignId,
      name: 'Ambush',
    );

    await encounters.setStatus(encounter.id, EncounterStatus.active);
    expect(
      (await encounters.watchById(encounter.id).first)!.status,
      EncounterStatus.active,
    );

    await encounters.setStatus(encounter.id, EncounterStatus.completed);
    expect(
      (await encounters.watchById(encounter.id).first)!.status,
      EncounterStatus.completed,
    );
  });

  test(
    'reorderAdversaries rewrites sortOrder to match the given order',
    () async {
      final encounter = await encounters.create(
        campaignId: campaignId,
        name: 'Ambush',
      );
      await encounters.addAdversary(encounter.id, raiderId);
      await encounters.addAdversary(encounter.id, raiderId);
      final list = await encounters.watchAdversaries(encounter.id).first;
      final first = list[0];
      final second = list[1];

      await encounters.reorderAdversaries(encounter.id, [second.id, first.id]);

      final reordered = await encounters.watchAdversaries(encounter.id).first;
      expect(reordered.map((a) => a.id).toList(), [second.id, first.id]);
    },
  );

  test('delete removes the encounter', () async {
    final encounter = await encounters.create(
      campaignId: campaignId,
      name: 'Doomed',
    );

    await encounters.delete(encounter.id);

    expect(await encounters.watchById(encounter.id).first, isNull);
  });
}
