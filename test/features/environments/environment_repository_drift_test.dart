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

  test('delete removes the environment', () async {
    final created = await environments.createHomebrew(
      campaignId: campaignId,
      name: 'Doomed',
    );

    await environments.delete(created.id);

    expect(await environments.watchById(created.id).first, isNull);
  });
}
