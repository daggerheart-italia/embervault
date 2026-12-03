import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:embervault/data/db/app_database.dart' hide Encounter, Adversary;
import 'package:embervault/features/adversaries/data/adversary_repository_drift.dart';
import 'package:embervault/features/adversaries/domain/adversary.dart';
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
    expect(
      clone.displayName,
      'Raider',
      reason: 'the clone keeps the template name (no frozen customName)',
    );
    expect(clone.copyIndex, 2, reason: 'second copy, 1-based in sort order');
    expect(clone.copyCount, 2);
    expect(
      clone.currentHp,
      6,
      reason: 'the clone starts fresh, not copying the damaged HP',
    );
  });

  test(
    'a duplicated builtin keeps switching language with the active locale',
    () async {
      // A builtin SRD adversary with an English parent row and an Italian
      // translation: both the original and its clone must follow the locale.
      const flickerfly = Adversary(
        id: 'srd:adversary:adult-flickerfly',
        campaignId: null,
        name: 'Adult Flickerfly',
        tier: 1,
        role: 'Skulk',
        description: '',
        motivesAndTactics: '',
        difficulty: 10,
        thresholds: '',
        hpMax: 5,
        stressMax: 3,
        attackModifier: '',
        attackName: '',
        attackRange: '',
        damage: '',
        experience: '',
        feats: [],
        source: AdversarySource.builtin,
        isFavorite: false,
      );
      await adversaries.upsertBuiltin(flickerfly, locale: 'en');
      await adversaries.upsertBuiltin(
        const Adversary(
          id: 'srd:adversary:adult-flickerfly',
          campaignId: null,
          name: 'Fiammalucciola Adulta',
          tier: 1,
          role: 'Skulk',
          description: '',
          motivesAndTactics: '',
          difficulty: 10,
          thresholds: '',
          hpMax: 5,
          stressMax: 3,
          attackModifier: '',
          attackName: '',
          attackRange: '',
          damage: '',
          experience: '',
          feats: [],
          source: AdversarySource.builtin,
          isFavorite: false,
        ),
        locale: 'it',
      );

      final encounter = await encounters.create(
        campaignId: campaignId,
        name: 'Ambush',
      );
      await encounters.addAdversary(encounter.id, flickerfly.id);
      final original =
          (await encounters.watchAdversaries(encounter.id, locale: 'it').first)
              .single;
      expect(original.displayName, 'Fiammalucciola Adulta');
      expect(original.copyCount, 1);

      await encounters.duplicateAdversary(original.id);

      // Both copies resolve to the Italian name while the app is in Italian.
      final italian = await encounters
          .watchAdversaries(encounter.id, locale: 'it')
          .first;
      expect(italian, hasLength(2));
      expect(
        italian.every((a) => a.displayName == 'Fiammalucciola Adulta'),
        isTrue,
      );
      expect(italian.map((a) => a.copyIndex).toSet(), {1, 2});
      expect(italian.every((a) => a.copyCount == 2), isTrue);

      // Switching to English flips both to the parent English name — the clone
      // is not frozen to the language active at duplication time.
      final english = await encounters
          .watchAdversaries(encounter.id, locale: 'en')
          .first;
      expect(english.every((a) => a.displayName == 'Adult Flickerfly'), isTrue);
    },
  );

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

  test('watchAdversaries resolves the active locale with fallback', () async {
    const canonicalId = 'srd:adversary:acid-burrower';

    await adversaries.upsertBuiltin(
      _builtinAdversary(canonicalId, 'Acid Burrower', role: 'Solo'),
      locale: 'en',
    );
    await adversaries.upsertBuiltin(
      _builtinAdversary(
        canonicalId,
        'Sciogliterra',
        role: 'Solitario',
        originalName: 'Acid Burrower',
      ),
      locale: 'it',
    );

    final encounter = await encounters.create(
      campaignId: campaignId,
      name: 'Ambush',
    );
    await encounters.addAdversary(encounter.id, canonicalId);

    final english = await encounters
        .watchAdversaries(encounter.id, locale: 'en')
        .first;
    expect(english.single.displayName, 'Acid Burrower');
    expect(english.single.role, 'Solo');

    final italian = await encounters
        .watchAdversaries(encounter.id, locale: 'it')
        .first;
    expect(italian.single.displayName, 'Sciogliterra');
    expect(italian.single.role, 'Solitario');

    // A custom name still wins over the translated template name.
    final instanceId = english.single.id;
    await _setCustomName(db, instanceId, 'Capobranco');
    final renamed = await encounters
        .watchAdversaries(encounter.id, locale: 'it')
        .first;
    expect(renamed.single.displayName, 'Capobranco');
  });
}

Adversary _builtinAdversary(
  String id,
  String name, {
  String role = 'Solo',
  String originalName = '',
}) => Adversary(
  id: id,
  campaignId: null,
  name: name,
  originalName: originalName,
  tier: 1,
  role: role,
  description: '',
  motivesAndTactics: '',
  difficulty: 14,
  thresholds: '8/15',
  hpMax: 8,
  stressMax: 3,
  attackModifier: '+3',
  attackName: 'Claws',
  attackRange: 'Very Close',
  damage: '1d12+2 phy',
  experience: '',
  feats: const [],
  source: AdversarySource.builtin,
  isFavorite: false,
);

Future<void> _setCustomName(AppDatabase db, String instanceId, String name) {
  return (db.update(db.encounterAdversaries)
        ..where((t) => t.id.equals(instanceId)))
      .write(EncounterAdversariesCompanion(customName: Value(name)));
}
