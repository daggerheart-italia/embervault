import 'package:drift/native.dart';
import 'package:embervault/data/db/app_database.dart' hide Environment;
import 'package:embervault/features/campaigns/data/campaign_repository_drift.dart';
import 'package:embervault/features/environments/data/environment_repository_drift.dart';
import 'package:embervault/features/environments/domain/environment.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late EnvironmentRepositoryDrift environments;
  late String campaignId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    environments = EnvironmentRepositoryDrift(db);
    final campaign = await CampaignRepositoryDrift(
      db,
    ).create(name: 'Test Campaign');
    campaignId = campaign.id;
  });

  tearDown(() => db.close());

  Environment sample({String difficulty = '11'}) => Environment(
    id: '',
    campaignId: null,
    name: 'Abandoned Grove',
    tier: 1,
    type: 'Exploration',
    description: 'A former druidic grove lying fallow.',
    impulses: 'Draw in the curious, echo the past',
    difficulty: difficulty,
    potentialAdversaries: 'Beasts (Bear, Dire Wolf, Glass Snake)',
    feats: const [],
    source: EnvironmentSource.builtin,
    isFavorite: false,
  );

  test('upsertBuiltin creates then updates without duplicating', () async {
    await environments.upsertBuiltin(sample(difficulty: '11'));
    await environments.upsertBuiltin(sample(difficulty: '13'));

    final library = await environments
        .watchLibraryForCampaign(campaignId)
        .first;
    expect(library, hasLength(1));
    expect(library.single.difficulty, '13');
  });

  test('difficulty stays free text for non-numeric SRD values', () async {
    final created = await environments.createHomebrew(
      campaignId: campaignId,
      name: 'Ambush',
    );
    await environments.update(
      created.id,
      difficulty: "Special (see 'Relative Strength')",
    );

    final updated = await environments.watchById(created.id).first;
    expect(updated!.difficulty, "Special (see 'Relative Strength')");
  });

  test(
    'watchLibraryForCampaign combines global and campaign homebrew',
    () async {
      await environments.upsertBuiltin(sample());
      await environments.createHomebrew(
        campaignId: campaignId,
        name: 'My Dungeon',
      );

      final library = await environments
          .watchLibraryForCampaign(campaignId)
          .first;
      expect(
        library.map((e) => e.name),
        containsAll(['Abandoned Grove', 'My Dungeon']),
      );
    },
  );

  test('delete removes the environment and cascades to translations', () async {
    final created = await environments.createHomebrew(
      campaignId: campaignId,
      name: 'Doomed',
      locale: 'it',
    );

    final before = await (db.select(db.environmentTranslations)
          ..where((t) => t.environmentId.equals(created.id)))
        .get();
    expect(before, hasLength(1));

    await environments.delete(created.id);

    expect(await environments.watchById(created.id).first, isNull);
    final after = await (db.select(db.environmentTranslations)
          ..where((t) => t.environmentId.equals(created.id)))
        .get();
    expect(after, isEmpty);
  });

  test(
    'multilingual: watchLibraryForCampaign and watchById resolve active locale with fallback',
    () async {
      const canonicalId = 'srd:environment:abandoned-grove';

      // 1. Insert English builtin
      await environments.upsertBuiltin(
        Environment(
          id: canonicalId,
          campaignId: null,
          name: 'Abandoned Grove',
          tier: 1,
          type: 'Exploration',
          description: 'A former druidic grove.',
          impulses: 'Draw in the curious',
          difficulty: '11',
          potentialAdversaries: 'Bears',
          feats: const [],
          source: EnvironmentSource.builtin,
          isFavorite: false,
        ),
        locale: 'en',
      );

      // 2. Insert Italian translation for the same canonical ID
      await environments.upsertBuiltin(
        Environment(
          id: canonicalId,
          campaignId: null,
          name: 'Bosco Abbandonato',
          originalName: 'Abandoned Grove',
          tier: 1,
          type: 'Esplorazione',
          description: 'Un antico bosco druidico abbandonato.',
          impulses: 'Attirare i curiosi',
          difficulty: '11',
          potentialAdversaries: 'Orsi',
          feats: const [],
          source: EnvironmentSource.builtin,
          isFavorite: false,
        ),
        locale: 'it',
      );

      // Verify in English
      final enList = await environments
          .watchLibraryForCampaign(campaignId, locale: 'en')
          .first;
      expect(enList, hasLength(1));
      expect(enList.single.id, canonicalId);
      expect(enList.single.name, 'Abandoned Grove');
      expect(enList.single.type, 'Exploration');

      // Verify in Italian
      final itList = await environments
          .watchLibraryForCampaign(campaignId, locale: 'it')
          .first;
      expect(itList, hasLength(1));
      expect(itList.single.id, canonicalId);
      expect(itList.single.name, 'Bosco Abbandonato');
      expect(itList.single.originalName, 'Abandoned Grove');
      expect(itList.single.type, 'Esplorazione');
    },
  );
}
