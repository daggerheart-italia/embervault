import 'package:drift/native.dart';
import 'package:embervault/data/db/app_database.dart';
import 'package:embervault/features/campaigns/data/campaign_repository_drift.dart';
import 'package:embervault/features/characters/data/character_repository_drift.dart';
import 'package:embervault/features/characters/domain/character_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late CharacterRepositoryDrift characters;
  late String campaignId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    characters = CharacterRepositoryDrift(db);
    final campaign = await CampaignRepositoryDrift(
      db,
    ).create(name: 'Test Campaign');
    campaignId = campaign.id;
  });

  tearDown(() => db.close());

  test('create starts hp/armor at their max and stress at 0', () async {
    final character = await characters.create(
      campaignId: campaignId,
      name: 'Arannis',
      className: 'Ranger',
      level: 3,
      hpMax: 6,
      stressMax: 5,
      armorMax: 3,
      hope: 2,
    );

    expect(character.hp, 6);
    expect(character.stress, 0);
    expect(character.armor, 3);
    expect(character.hope, 2);
  });

  test('adjustStat clamps hp between 0 and hpMax', () async {
    final character = await characters.create(
      campaignId: campaignId,
      name: 'Arannis',
      hpMax: 6,
    );

    await characters.adjustStat(character.id, CharacterStat.hp, -10);
    expect((await characters.watchById(character.id).first)!.hp, 0);

    await characters.adjustStat(character.id, CharacterStat.hp, 100);
    expect((await characters.watchById(character.id).first)!.hp, 6);
  });

  test('adjustStat clamps stress between 0 and stressMax', () async {
    final character = await characters.create(
      campaignId: campaignId,
      name: 'Arannis',
      stressMax: 4,
    );

    await characters.adjustStat(character.id, CharacterStat.stress, 2);
    expect((await characters.watchById(character.id).first)!.stress, 2);

    await characters.adjustStat(character.id, CharacterStat.stress, 100);
    expect((await characters.watchById(character.id).first)!.stress, 4);
  });

  test(
    'adjustStat allows hope up to 99 with no character-defined max',
    () async {
      final character = await characters.create(
        campaignId: campaignId,
        name: 'Arannis',
      );

      await characters.adjustStat(character.id, CharacterStat.hope, 5);
      expect((await characters.watchById(character.id).first)!.hope, 5);

      await characters.adjustStat(character.id, CharacterStat.hope, 1000);
      expect((await characters.watchById(character.id).first)!.hope, 99);
    },
  );

  test('update edits the sheet without touching current stats', () async {
    final character = await characters.create(
      campaignId: campaignId,
      name: 'Arannis',
      hpMax: 6,
    );
    await characters.adjustStat(character.id, CharacterStat.hp, -2);

    await characters.update(character.id, name: 'Arannis Renewed', level: 4);

    final updated = await characters.watchById(character.id).first;
    expect(updated!.name, 'Arannis Renewed');
    expect(updated.level, 4);
    expect(
      updated.hp,
      4,
      reason: 'sheet edits must not reset the live hp value',
    );
  });

  test('delete removes the character', () async {
    final character = await characters.create(
      campaignId: campaignId,
      name: 'Doomed',
    );

    await characters.delete(character.id);

    expect(await characters.watchById(character.id).first, isNull);
  });
}
