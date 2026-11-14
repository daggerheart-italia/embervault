import 'package:drift/native.dart';
import 'package:embervault/data/db/app_database.dart';
import 'package:embervault/features/adversaries/data/adversary_repository_drift.dart';
import 'package:embervault/features/campaigns/data/campaign_repository_drift.dart';
import 'package:embervault/features/environments/data/environment_repository_drift.dart';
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
}
