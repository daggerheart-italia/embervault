import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:embervault/data/db/app_database.dart'
    as app
    hide Adversary, Environment;
import 'package:embervault/data/db/app_database.dart'
    hide Adversary, Environment, SrdReferenceEntry;
import 'package:embervault/data/db/tables/adversaries_table.dart' as tbl;
import 'package:embervault/features/adversaries/data/adversary_repository_drift.dart';
import 'package:embervault/features/adversaries/domain/adversary.dart';
import 'package:embervault/features/campaigns/data/campaign_repository_drift.dart';
import 'package:embervault/features/encounters/data/encounter_repository_drift.dart';
import 'package:embervault/features/environments/data/environment_repository_drift.dart';
import 'package:embervault/features/environments/domain/environment.dart';
import 'package:embervault/features/srd_import/srd_import_service.dart';
import 'package:embervault/features/srd_reference/data/srd_reference_repository_drift.dart';
import 'package:embervault/features/srd_reference/domain/srd_reference_entry.dart';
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

  test(
    'imports Italian adversary translations resolved by active locale',
    () async {
      await service.importAll();

      final italian = await adversaries
          .watchLibraryForCampaign(campaignId, locale: 'it')
          .first;
      final acidBurrower = italian.firstWhere(
        (a) => a.originalName == 'Acid Burrower',
      );

      expect(acidBurrower.id, 'srd:adversary:acid-burrower');
      expect(acidBurrower.name, 'Sciogliterra');
      expect(acidBurrower.role, 'Solitario');
      expect(acidBurrower.attackName, 'Artigli');
    },
  );

  test('imports a known environment', () async {
    await service.importAll();

    final library = await environments
        .watchLibraryForCampaign(campaignId)
        .first;
    expect(library.any((e) => e.name == 'Abandoned Grove'), isTrue);
  });

  test('assigns deterministic canonical ids to SRD environments', () async {
    await service.importAll();

    final library = await environments
        .watchLibraryForCampaign(campaignId)
        .first;
    final grove = library.firstWhere((e) => e.name == 'Abandoned Grove');

    expect(grove.id, 'srd:environment:abandoned-grove');
  });

  test(
    'imports Italian environment translations resolved by active locale',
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
    },
  );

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

  test(
    're-import removes reference rows renamed or removed from the dataset',
    () async {
      await service.importAll();

      // Simulate the stale Italian rows left behind before translations were
      // renamed (e.g. Assassin -> Assassino).
      await reference.upsert(
        const SrdReferenceEntry(
          id: '',
          category: 'class',
          locale: 'it',
          name: 'Assassin',
          tier: null,
          data: <String, dynamic>{},
        ),
      );

      await service.importAll();

      final classes = await reference.watchByCategory('class', 'it').first;
      expect(classes.any((c) => c.name == 'Assassin'), isFalse);
      expect(classes.any((c) => c.name == 'Assassino'), isTrue);
    },
  );

  test('imports the motherboard augments under their own category', () async {
    await service.importAll();

    final augments = await reference
        .watchByCategory('motherboardAugment', 'en')
        .first;
    expect(augments, isNotEmpty);
  });

  test('imports the remaining Italian reference translations', () async {
    await service.importAll();

    final subclasses = await reference.watchByCategory('subclass', 'it').first;
    final beastbound = subclasses.firstWhere((c) => c.name == 'Ferale');
    expect(beastbound.data['original'], 'Beastbound');

    final items = await reference.watchByCategory('item', 'it').first;
    expect(items.any((i) => i.name == 'Sacco a pelo di qualità'), isTrue);

    final consumables = await reference
        .watchByCategory('consumable', 'it')
        .first;
    expect(consumables.any((c) => c.name == 'Pozione del Viaggiatore'), isTrue);

    final transformations = await reference
        .watchByCategory('transformation', 'it')
        .first;
    expect(transformations.any((t) => t.name == 'Semidio'), isTrue);

    final augments = await reference
        .watchByCategory('motherboardAugment', 'it')
        .first;
    final force = augments.firstWhere((a) => a.name == 'Forza');
    expect(force.data['original'], 'Force');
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

  test(
    'findLegacyDuplicates detects v1 random-uuid builtins superseded by canonical ids',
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
          (await adversaries
                  .watchLibraryForCampaign(campaignId, locale: 'en')
                  .first)
              .single;
      final legacyEnvironment =
          (await environments
                  .watchLibraryForCampaign(campaignId, locale: 'en')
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
    },
  );

  test(
    'reconcileLegacyDuplicates migrates an encounter reference and removes the legacy row',
    () async {
      await adversaries.upsertBuiltin(
        _legacyAdversary('Acid Burrower'),
        locale: 'en',
      );
      final legacy =
          (await adversaries
                  .watchLibraryForCampaign(campaignId, locale: 'en')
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

      final library = await adversaries
          .watchLibraryForCampaign(campaignId, locale: 'en')
          .first;
      final acidRows = library.where((a) => a.name == 'Acid Burrower').toList();
      expect(acidRows, hasLength(1));
      expect(acidRows.single.id, 'srd:adversary:acid-burrower');

      // The instance survived and now points at the canonical row.
      final view =
          (await encounters.watchAdversaries(encounter.id).first).single;
      expect(view.id, instanceId);
      expect(view.adversaryId, 'srd:adversary:acid-burrower');

      expect(await service.findLegacyDuplicates(), isEmpty);
    },
  );

  test(
    'reconcileLegacyDuplicates migrates an encounter environment reference',
    () async {
      await environments.upsertBuiltin(
        _legacyEnvironment('Abandoned Grove'),
        locale: 'en',
      );
      final legacy =
          (await environments
                  .watchLibraryForCampaign(campaignId, locale: 'en')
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
    },
  );

  test(
    'import hard-deletes an unreferenced builtin no longer in the dataset',
    () async {
      // A retired canonical adversary, referenced by nothing.
      await db
          .into(db.adversaries)
          .insert(
            app.AdversariesCompanion.insert(
              id: const Value('srd:adversary:removed-bugbear'),
              campaignId: const Value(null),
              name: 'Removed Bugbear',
              source: const Value(tbl.AdversarySource.builtin),
            ),
          );

      await service.importAll();

      final library = await adversaries
          .watchLibraryForCampaign(campaignId, locale: 'en')
          .first;
      expect(
        library.any((a) => a.id == 'srd:adversary:removed-bugbear'),
        isFalse,
        reason: 'unreferenced retired builtin should be hard-deleted',
      );
      // And it must actually be gone from the table, not merely hidden.
      final row =
          await (db.select(db.adversaries)
                ..where((t) => t.id.equals('srd:adversary:removed-bugbear')))
              .getSingleOrNull();
      expect(row, isNull);
    },
  );

  test(
    'import soft-retires a referenced builtin no longer in the dataset',
    () async {
      await db
          .into(db.adversaries)
          .insert(
            app.AdversariesCompanion.insert(
              id: const Value('srd:adversary:removed-hexer'),
              campaignId: const Value(null),
              name: 'Removed Hexer',
              source: const Value(tbl.AdversarySource.builtin),
            ),
          );
      final encounters = EncounterRepositoryDrift(db);
      final encounter = await encounters.create(
        campaignId: campaignId,
        name: 'Old fight',
      );
      await encounters.addAdversary(
        encounter.id,
        'srd:adversary:removed-hexer',
      );

      await service.importAll();

      // Still present (not deleted), but archived.
      final row = await (db.select(
        db.adversaries,
      )..where((t) => t.id.equals('srd:adversary:removed-hexer'))).getSingle();
      expect(row.isArchived, isTrue);

      // Hidden from the library ...
      final library = await adversaries
          .watchLibraryForCampaign(campaignId, locale: 'en')
          .first;
      expect(
        library.any((a) => a.id == 'srd:adversary:removed-hexer'),
        isFalse,
      );

      // ... but still resolvable by id, so the saved encounter keeps working.
      final resolved = await adversaries
          .watchById('srd:adversary:removed-hexer')
          .first;
      expect(resolved, isNotNull);
    },
  );

  test('import un-retires a builtin that returns to the dataset', () async {
    // A canonical adversary flagged archived, whose name is back in the SRD.
    await db
        .into(db.adversaries)
        .insert(
          app.AdversariesCompanion.insert(
            id: const Value('srd:adversary:acid-burrower'),
            campaignId: const Value(null),
            name: 'Acid Burrower',
            source: const Value(tbl.AdversarySource.builtin),
            isArchived: const Value(true),
          ),
        );

    await service.importAll();

    final row = await (db.select(
      db.adversaries,
    )..where((t) => t.id.equals('srd:adversary:acid-burrower'))).getSingle();
    expect(row.isArchived, isFalse, reason: 'back in dataset => un-retired');

    final library = await adversaries
        .watchLibraryForCampaign(campaignId, locale: 'en')
        .first;
    expect(library.any((a) => a.id == 'srd:adversary:acid-burrower'), isTrue);
  });

  test(
    'import migrates an aliased slug reference to the new canonical id',
    () async {
      final aliased = SrdImportService(
        database: db,
        adversaryRepository: adversaries,
        environmentRepository: environments,
        srdReferenceRepository: reference,
        slugAliases: const {
          'srd:adversary:acid-burrower-errata': 'srd:adversary:acid-burrower',
        },
      );

      // An old-slug adversary referenced by a saved encounter.
      await db
          .into(db.adversaries)
          .insert(
            app.AdversariesCompanion.insert(
              id: const Value('srd:adversary:acid-burrower-errata'),
              campaignId: const Value(null),
              name: 'Acid Burrower',
              source: const Value(tbl.AdversarySource.builtin),
            ),
          );
      final encounters = EncounterRepositoryDrift(db);
      final encounter = await encounters.create(
        campaignId: campaignId,
        name: 'Ambush',
      );
      await encounters.addAdversary(
        encounter.id,
        'srd:adversary:acid-burrower-errata',
      );

      await aliased.importAll();

      // Old slug row gone.
      final oldRow =
          await (db.select(db.adversaries)..where(
                (t) => t.id.equals('srd:adversary:acid-burrower-errata'),
              ))
              .getSingleOrNull();
      expect(oldRow, isNull);

      // Encounter now points at the new canonical slug.
      final view =
          (await encounters.watchAdversaries(encounter.id).first).single;
      expect(view.adversaryId, 'srd:adversary:acid-burrower');
    },
  );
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
