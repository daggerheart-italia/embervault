import 'package:drift/native.dart';
import 'package:embervault/data/db/app_database.dart' hide Adversary;
import 'package:embervault/features/adversaries/data/adversary_repository_drift.dart';
import 'package:embervault/features/adversaries/domain/adversary.dart';
import 'package:embervault/features/campaigns/data/campaign_repository_drift.dart';
import 'package:embervault/shared/models/feat.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late AdversaryRepositoryDrift adversaries;
  late String campaignId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    adversaries = AdversaryRepositoryDrift(db);
    final campaign = await CampaignRepositoryDrift(
      db,
    ).create(name: 'Test Campaign');
    campaignId = campaign.id;
  });

  tearDown(() => db.close());

  test('upsertBuiltin creates a new builtin entry', () async {
    await adversaries.upsertBuiltin(_sampleAdversary('Acid Burrower'));

    final library = await adversaries.watchLibraryForCampaign(campaignId).first;
    expect(library, hasLength(1));
    expect(library.single.name, 'Acid Burrower');
    expect(library.single.source, AdversarySource.builtin);
    expect(library.single.feats.single.name, 'Relentless (3) - Passive');
  });

  test(
    'upsertBuiltin updates the existing row instead of duplicating it',
    () async {
      await adversaries.upsertBuiltin(
        _sampleAdversary('Acid Burrower', hpMax: 8),
      );
      await adversaries.upsertBuiltin(
        _sampleAdversary('Acid Burrower', hpMax: 10),
      );

      final library = await adversaries
          .watchLibraryForCampaign(campaignId)
          .first;
      expect(library, hasLength(1));
      expect(library.single.hpMax, 10);
    },
  );

  test(
    'watchLibraryForCampaign combines global builtin and campaign homebrew',
    () async {
      await adversaries.upsertBuiltin(_sampleAdversary('Acid Burrower'));
      await adversaries.createHomebrew(
        campaignId: campaignId,
        name: 'Custom Boss',
      );

      final library = await adversaries
          .watchLibraryForCampaign(campaignId)
          .first;
      expect(
        library.map((a) => a.name),
        containsAll(['Acid Burrower', 'Custom Boss']),
      );
    },
  );

  test(
    'homebrew created for one campaign is not visible from another',
    () async {
      final otherCampaign = await CampaignRepositoryDrift(
        db,
      ).create(name: 'Other Campaign');
      await adversaries.createHomebrew(
        campaignId: campaignId,
        name: 'Only Mine',
      );

      final otherLibrary = await adversaries
          .watchLibraryForCampaign(otherCampaign.id)
          .first;
      expect(otherLibrary, isEmpty);
    },
  );

  test('update edits fields on a homebrew adversary', () async {
    final created = await adversaries.createHomebrew(
      campaignId: campaignId,
      name: 'Draft',
    );

    await adversaries.update(created.id, name: 'Finished', hpMax: 12);

    final updated = await adversaries.watchById(created.id).first;
    expect(updated!.name, 'Finished');
    expect(updated.hpMax, 12);
  });

  test('setFavorite toggles the flag', () async {
    final created = await adversaries.createHomebrew(
      campaignId: campaignId,
      name: 'Draft',
    );

    await adversaries.setFavorite(created.id, true);

    expect((await adversaries.watchById(created.id).first)!.isFavorite, isTrue);
  });

  test('delete removes the adversary', () async {
    final created = await adversaries.createHomebrew(
      campaignId: campaignId,
      name: 'Doomed',
    );

    await adversaries.delete(created.id);

    expect(await adversaries.watchById(created.id).first, isNull);
  });
}

Adversary _sampleAdversary(String name, {int hpMax = 8}) => Adversary(
  id: '',
  campaignId: null,
  name: name,
  tier: 1,
  role: 'Solo',
  description: 'A horse-sized insect with digging claws and acidic blood.',
  motivesAndTactics: 'Burrow, drag away, feed, reposition',
  difficulty: 14,
  thresholds: '8/15',
  hpMax: hpMax,
  stressMax: 3,
  attackModifier: '+3',
  attackName: 'Claws',
  attackRange: 'Very Close',
  damage: '1d12+2 phy',
  experience: 'Tremor Sense +2',
  feats: const [
    Feat(
      name: 'Relentless (3) - Passive',
      text: 'Spend Fear as usual to spotlight them.',
    ),
  ],
  source: AdversarySource.builtin,
  isFavorite: false,
);
