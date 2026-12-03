import 'package:drift/native.dart';
import 'package:embervault/data/db/app_database.dart' hide Adversary;
import 'package:embervault/features/adversaries/data/adversary_repository_drift.dart';
import 'package:embervault/features/adversaries/domain/adversary.dart';
import 'package:embervault/features/campaigns/data/campaign_repository_drift.dart';
import 'package:embervault/features/characters/data/character_repository_drift.dart';
import 'package:embervault/features/encounters/data/encounter_repository_drift.dart';
import 'package:embervault/features/global_search/data/global_search_repository_drift.dart';
import 'package:embervault/features/global_search/domain/search_result.dart';
import 'package:embervault/features/notes/data/note_repository_drift.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late GlobalSearchRepositoryDrift search;
  late String campaignId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    search = GlobalSearchRepositoryDrift(db);
    final campaign = await CampaignRepositoryDrift(
      db,
    ).create(name: 'Frostreach');
    campaignId = campaign.id;
    await NoteRepositoryDrift(
      db,
    ).create(campaignId: campaignId, title: 'Frost-covered ruins');
    await CharacterRepositoryDrift(
      db,
    ).create(campaignId: campaignId, name: 'Frostbite', hpMax: 6);
    await EncounterRepositoryDrift(
      db,
    ).create(campaignId: campaignId, name: 'Frost ambush');
  });

  tearDown(() => db.close());

  test(
    'matches across campaigns, notes, characters and encounters, case-insensitively',
    () async {
      final results = await search.search('frost');

      expect(
        results.any(
          (r) => r.type == SearchResultType.campaign && r.title == 'Frostreach',
        ),
        isTrue,
      );
      expect(
        results.any(
          (r) =>
              r.type == SearchResultType.note &&
              r.title == 'Frost-covered ruins',
        ),
        isTrue,
      );
      expect(
        results.any(
          (r) => r.type == SearchResultType.character && r.title == 'Frostbite',
        ),
        isTrue,
      );
      expect(
        results.any(
          (r) =>
              r.type == SearchResultType.encounter && r.title == 'Frost ambush',
        ),
        isTrue,
      );
    },
  );

  test(
    'note/character/encounter results carry the owning campaign name as subtitle',
    () async {
      final results = await search.search('Frostbite');
      final character = results.single;
      expect(character.subtitle, 'Frostreach');
      expect(character.campaignId, campaignId);
    },
  );

  test('an empty query returns no results', () async {
    expect(await search.search(''), isEmpty);
    expect(await search.search('   '), isEmpty);
  });

  test('a query with no matches returns no results', () async {
    expect(await search.search('nonexistent-xyz'), isEmpty);
  });

  test('finds an adversary by its translated (Italian) name', () async {
    const id = 'srd:adversary:acid-burrower';
    final adversaries = AdversaryRepositoryDrift(db);
    await adversaries.upsertBuiltin(
      _builtinAdversary(id, 'Acid Burrower', role: 'Solo'),
      locale: 'en',
    );
    await adversaries.upsertBuiltin(
      _builtinAdversary(
        id,
        'Sciogliterra',
        role: 'Solitario',
        originalName: 'Acid Burrower',
      ),
      locale: 'it',
    );

    final results = await search.search('sciogliterra', campaignId: campaignId);

    expect(
      results.any(
        (r) =>
            r.type == SearchResultType.adversary &&
            r.title == 'Acid Burrower',
      ),
      isTrue,
    );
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
