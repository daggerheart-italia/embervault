import 'package:drift/native.dart';
import 'package:embervault/data/db/app_database.dart' hide Adversary, Environment;
import 'package:embervault/features/adversaries/data/adversary_repository_drift.dart';
import 'package:embervault/features/adversaries/domain/adversary.dart';
import 'package:embervault/features/campaigns/data/campaign_repository_drift.dart';
import 'package:embervault/features/encounters/data/encounter_repository_drift.dart';
import 'package:embervault/features/environments/data/environment_repository_drift.dart';
import 'package:embervault/features/environments/domain/environment.dart';
import 'package:embervault/features/srd_import/srd_import_service.dart';
import 'package:embervault/features/srd_reference/data/srd_reference_repository_drift.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/fake_local_settings_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late AdversaryRepositoryDrift adversaries;
  late EnvironmentRepositoryDrift environments;
  late SrdReferenceRepositoryDrift reference;
  late SrdImportService service;
  late String campaignId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    adversaries = AdversaryRepositoryDrift(db);
    environments = EnvironmentRepositoryDrift(db);
    reference = SrdReferenceRepositoryDrift(db);
    service = SrdImportService(
      database: db,
      adversaryRepository: adversaries,
      environmentRepository: environments,
      srdReferenceRepository: reference,
    );
    final campaign = await CampaignRepositoryDrift(
      db,
    ).create(name: 'Test Campaign');
    campaignId = campaign.id;
  });

  tearDown(() => db.close());

  test('imports a known adversary with parsed numeric fields', () async {
    await service.importAll();

    final library = await adversaries.watchLibraryForCampaign(campaignId).first;
    final acidBurrower = library.firstWhere((a) => a.name == 'Acid Burrower');

    expect(acidBurrower.tier, 1);
    expect(acidBurrower.difficulty, 14);
    expect(acidBurrower.hpMax, 8);
    expect(acidBurrower.thresholds, '8/15');
    expect(acidBurrower.feats, isNotEmpty);
  });

  test('assigns deterministic canonical ids to SRD adversaries', () async {
    await service.importAll();

    final library = await adversaries.watchLibraryForCampaign(campaignId).first;
    final acidBurrower = library.firstWhere((a) => a.name == 'Acid Burrower');

    expect(acidBurrower.id, 'srd:adversary:acid-burrower');
  });

  test('imports Italian adversary translations resolved by active locale',
      () async {
    await service.importAll();

    final italian =
        await adversaries.watchLibraryForCampaign(campaignId, locale: 'it').first;
    final acidBurrower = italian.firstWhere(
      (a) => a.originalName == 'Acid Burrower',
    );

    expect(acidBurrower.id, 'srd:adversary:acid-burrower');
    expect(acidBurrower.name, 'Sciogliterra');
    expect(acidBurrower.role, 'Solitario');
    expect(acidBurrower.attackName, 'Artigli');
  });

  test('imports a known environment', () async {
    await service.importAll();

    final library = await environments
        .watchLibraryForCampaign(campaignId)
        .first;
    expect(library.any((e) => e.name == 'Abandoned Grove'), isTrue);
  });

  test('assigns deterministic canonical ids to SRD environments', () async {
    await service.importAll();

    final library =
        await environments.watchLibraryForCampaign(campaignId).first;
    final grove = library.firstWhere((e) => e.name == 'Abandoned Grove');

    expect(grove.id, 'srd:environment:abandoned-grove');
  });

  test('imports Italian environment translations resolved by active locale',
      () async {
    await service.importAll();

    final italian = await environments
        .watchLibraryForCampaign(campaignId, locale: 'it')
        .first;
    final grove = italian.firstWhere(
      (e) => e.originalName == 'Abandoned Grove',
    );

    expect(grove.id, 'srd:environment:abandoned-grove');
    expect(grove.name, 'Bosco Abbandonato');
    expect(grove.type, 'Esplorazione');
  });

  test(
    'imports generic reference categories (class, weapon, domain)',
    () async {
      await service.importAll();

      final classes = await reference.watchByCategory('class', 'en').first;
      expect(classes.any((c) => c.name == 'Bard'), isTrue);

      final weapons = await reference.watchByCategory('weapon', 'en').first;
      expect(weapons.any((w) => w.name == 'Broadsword'), isTrue);

      final domains = await reference.watchByCategory('domain', 'en').first;
      expect(domains.any((d) => d.name == 'Arcana'), isTrue);
    },
  );

  test('imports the motherboard augments under their own category', () async {
    await service.importAll();

    final augments = await reference
        .watchByCategory('motherboardAugment', 'en')
        .first;
    expect(augments, isNotEmpty);
  });

  test('re-running importAll does not duplicate rows', () async {
    await service.importAll();
    final firstCount =
        (await adversaries.watchLibraryForCampaign(campaignId).first).length;

    await service.importAll();
    final secondCount =
        (await adversaries.watchLibraryForCampaign(campaignId).first).length;

    expect(secondCount, firstCount);
  });

  test('importIfNeeded only runs once per bundled data version', () async {
    final settings = FakeLocalSettingsStore(initialValues: {});

    await service.importIfNeeded(settings);
    expect(
      settings.get<int>('srd.importedVersion'),
      SrdImportService.bundledDataVersion,
    );

    final countAfterFirst =
        (await adversaries.watchLibraryForCampaign(campaignId).first).length;

    // Simulate a second launch with the version already recorded: nothing
    // new should be inserted (and in particular, no error from re-reading
    // the flag).
    await service.importIfNeeded(settings);
    final countAfterSecond =
        (await adversaries.watchLibraryForCampaign(campaignId).first).length;

    expect(countAfterSecond, countAfterFirst);
  });

  test(
    'forceReimport re-runs even when the version is already recorded',
    () async {
      final settings = FakeLocalSettingsStore(
        initialValues: {
          'srd.importedVersion': SrdImportService.bundledDataVersion,
        },
      );

      // Would be a no-op via importIfNeeded, since the version already matches.
      await service.forceReimport(settings);

      final library = await adversaries
          .watchLibraryForCampaign(campaignId)
          .first;
      expect(library.any((a) => a.name == 'Acid Burrower'), isTrue);
    },
  );

  test('forceReimport does not duplicate rows on repeated calls', () async {
    final settings = FakeLocalSettingsStore(initialValues: {});

    await service.forceReimport(settings);
    final firstCount =
        (await adversaries.watchLibraryForCampaign(campaignId).first).length;

    await service.forceReimport(settings);
    final secondCount =
        (await adversaries.watchLibraryForCampaign(campaignId).first).length;

    expect(secondCount, firstCount);
  });

  test('concurrent startup seed and manual refresh share one import', () async {
    final settings = FakeLocalSettingsStore(initialValues: {});

    // The startup seed and a manual "Refresh SRD content" tap can race; the
    // single-flight guard must run the import once, not twice concurrently.
    await Future.wait([
      service.importIfNeeded(settings),
      service.forceReimport(settings),
    ]);

    final count =
        (await adversaries.watchLibraryForCampaign(campaignId).first).length;
    expect(count, greaterThan(0));

    await service.forceReimport(settings);
    final countAfter =
        (await adversaries.watchLibraryForCampaign(campaignId).first).length;
    expect(countAfter, count);
  });

  test('findLegacyDuplicates detects v1 random-uuid builtins superseded by canonical ids',
      () async {
    await adversaries.upsertBuiltin(
      _legacyAdversary('Acid Burrower'),
      locale: 'en',
    );
    await environments.upsertBuiltin(
      _legacyEnvironment('Abandoned Grove'),
      locale: 'en',
    );
    final legacyAdversary =
        (await adversaries.watchLibraryForCampaign(campaignId, locale: 'en')
                .first)
            .single;
    final legacyEnvironment =
        (await environments.watchLibraryForCampaign(campaignId, locale: 'en')
                .first)
            .single;
    expect(legacyAdversary.id, isNot('srd:adversary:acid-burrower'));
    expect(legacyEnvironment.id, isNot('srd:environment:abandoned-grove'));

    // Before the canonical dataset is imported there is nothing to reconcile.
    expect(await service.findLegacyDuplicates(), isEmpty);

    await service.importAll();

    final duplicates = await service.findLegacyDuplicates();
    expect(duplicates, hasLength(2));

    final adversary = duplicates.firstWhere((d) => d.isAdversary);
    expect(adversary.legacyId, legacyAdversary.id);
    expect(adversary.canonicalId, 'srd:adversary:acid-burrower');
    expect(adversary.name, 'Acid Burrower');

    final environment = duplicates.firstWhere((d) => !d.isAdversary);
    expect(environment.legacyId, legacyEnvironment.id);
    expect(environment.canonicalId, 'srd:environment:abandoned-grove');
  });

  test('reconcileLegacyDuplicates migrates an encounter reference and removes the legacy row',
      () async {
    await adversaries.upsertBuiltin(
      _legacyAdversary('Acid Burrower'),
      locale: 'en',
    );
    final legacy =
        (await adversaries.watchLibraryForCampaign(campaignId, locale: 'en')
                .first)
            .single;
    await service.importAll();

    final encounters = EncounterRepositoryDrift(db);
    final encounter = await encounters.create(
      campaignId: campaignId,
      name: 'Ambush',
    );
    await encounters.addAdversary(encounter.id, legacy.id);
    final instanceId =
        (await encounters.watchAdversaries(encounter.id).first).single.id;

    final removed = await service.reconcileLegacyDuplicates();
    expect(removed, 1);

    final library =
        await adversaries.watchLibraryForCampaign(campaignId, locale: 'en').first;
    final acidRows = library.where((a) => a.name == 'Acid Burrower').toList();
    expect(acidRows, hasLength(1));
    expect(acidRows.single.id, 'srd:adversary:acid-burrower');

    // The instance survived and now points at the canonical row.
    final view = (await encounters.watchAdversaries(encounter.id).first).single;
    expect(view.id, instanceId);
    expect(view.adversaryId, 'srd:adversary:acid-burrower');

    expect(await service.findLegacyDuplicates(), isEmpty);
  });

  test('reconcileLegacyDuplicates migrates an encounter environment reference',
      () async {
    await environments.upsertBuiltin(
      _legacyEnvironment('Abandoned Grove'),
      locale: 'en',
    );
    final legacy =
        (await environments.watchLibraryForCampaign(campaignId, locale: 'en')
                .first)
            .single;
    await service.importAll();

    final encounters = EncounterRepositoryDrift(db);
    final encounter = await encounters.create(
      campaignId: campaignId,
      name: 'Ambush',
    );
    await encounters.setEnvironment(encounter.id, legacy.id);

    final removed = await service.reconcileLegacyDuplicates();
    expect(removed, 1);

    final reloaded = (await encounters.watchById(encounter.id).first)!;
    expect(reloaded.environmentId, 'srd:environment:abandoned-grove');
  });
}

Adversary _legacyAdversary(String name) => Adversary(
  id: '',
  campaignId: null,
  name: name,
  tier: 1,
  role: 'Solo',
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

Environment _legacyEnvironment(String name) => Environment(
  id: '',
  campaignId: null,
  name: name,
  tier: 1,
  type: 'Exploration',
  description: '',
  impulses: '',
  difficulty: '11',
  potentialAdversaries: '',
  feats: const [],
  source: EnvironmentSource.builtin,
  isFavorite: false,
);
