import 'package:drift/native.dart';
import 'package:embervault/data/db/app_database.dart';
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
}
