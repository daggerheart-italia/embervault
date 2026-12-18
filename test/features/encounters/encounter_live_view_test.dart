import 'dart:async';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:embervault/data/db/app_database.dart' as db;
import 'package:embervault/data/db/tables/adversaries_table.dart'
    show AdversarySource;
import 'package:embervault/features/adversaries/data/adversary_repository_drift.dart';
import 'package:embervault/features/campaigns/data/campaign_repository_drift.dart';
import 'package:embervault/features/encounters/data/encounter_providers.dart';
import 'package:embervault/features/encounters/data/encounter_repository_drift.dart';
import 'package:embervault/features/encounters/domain/encounter.dart';
import 'package:embervault/shared/models/feat.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'live encounter reads full localized mechanics without resetting instance state',
    () async {
      final database = db.AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final campaign = await CampaignRepositoryDrift(
        database,
      ).create(name: 'Ember archive');
      final templates = AdversaryRepositoryDrift(database);
      final template = await templates.createHomebrew(
        campaignId: campaign.id,
        name: 'Bear',
        role: 'Bruiser',
        hpMax: 7,
        stressMax: 2,
        tier: 2,
        sourceBook: 'campaign-homebrew',
      );
      await templates.update(
        template.id,
        description: 'A powerful bear.',
        motivesAndTactics: 'Protect the den.',
        difficulty: 14,
        thresholds: '9/17',
        attackModifier: '+1',
        attackName: 'Claws',
        attackRange: 'Melee',
        damage: '1d8+3 phy',
        experience: 'Keen Senses +2',
        feats: [const Feat(name: 'Momentum', text: 'Gain a Fear.')],
      );
      await templates.update(
        template.id,
        locale: 'it',
        name: 'Orso',
        role: 'Bruto',
        description: 'Un orso possente.',
        motivesAndTactics: 'Proteggere la tana.',
        attackName: 'Artigli',
        attackRange: 'Mischia',
        experience: 'Sensi acuti +2',
        feats: [const Feat(name: 'Slancio', text: 'Ottieni una Paura.')],
      );
      final encounters = EncounterRepositoryDrift(database);
      final encounter = await encounters.create(
        campaignId: campaign.id,
        name: 'Bear encounter',
      );
      await encounters.addAdversary(encounter.id, template.id);
      final initial =
          (await encounters.watchAdversaries(encounter.id).first).single;
      await encounters.adjustStat(initial.id, EncounterAdversaryStat.hp, -3);
      await encounters.adjustStat(initial.id, EncounterAdversaryStat.stress, 1);
      final italian =
          (await encounters.watchAdversaries(encounter.id, locale: 'it').first)
              .single;
      expect(italian.displayName, 'Orso');
      expect(italian.role, 'Bruto');
      expect(italian.sourceRole, 'Bruiser');
      expect(italian.sourceBook, 'campaign-homebrew');
      expect(italian.tier, 2);
      expect(italian.difficulty, 14);
      expect(italian.thresholds, '9/17');
      expect(italian.attackModifier, '+1');
      expect(italian.attackName, 'Artigli');
      expect(italian.attackRange, 'Mischia');
      expect(italian.damage, '1d8+3 phy');
      expect(italian.description, 'Un orso possente.');
      expect(italian.motivesAndTactics, 'Proteggere la tana.');
      expect(italian.experience, 'Sensi acuti +2');
      expect(italian.feats.single.name, 'Slancio');
      expect(italian.feats.single.text, 'Ottieni una Paura.');
      expect((italian.currentHp, italian.currentStress), (4, 1));
      expect((italian.hpMax, italian.stressMax), (7, 2));
      final fallback =
          (await encounters.watchAdversaries(encounter.id, locale: 'fr').first)
              .single;
      expect(fallback.displayName, 'Bear');
      expect(fallback.attackName, 'Claws');
      expect(fallback.feats.single.name, 'Momentum');
      expect((fallback.currentHp, fallback.currentStress), (4, 1));
    },
  );

  test(
    'rapid concurrent damage and stress changes preserve every applied action',
    () async {
      final database = db.AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final campaign = await CampaignRepositoryDrift(
        database,
      ).create(name: 'Concurrent actions');
      final template = await AdversaryRepositoryDrift(database).createHomebrew(
        campaignId: campaign.id,
        name: 'Guardian',
        hpMax: 30,
        stressMax: 20,
      );
      final encounters = EncounterRepositoryDrift(database);
      final encounter = await encounters.create(
        campaignId: campaign.id,
        name: 'Guardian encounter',
      );
      await encounters.addAdversary(encounter.id, template.id);
      final instance =
          (await encounters.watchAdversaries(encounter.id).first).single;
      await Future.wait([
        for (var index = 0; index < 10; index++)
          encounters.adjustStat(instance.id, EncounterAdversaryStat.hp, -1),
        for (var index = 0; index < 8; index++)
          encounters.adjustStat(instance.id, EncounterAdversaryStat.stress, 1),
      ]);
      final changed =
          (await encounters.watchAdversaries(encounter.id).first).single;
      expect(changed.currentHp, 20);
      expect(changed.currentStress, 8);
      await Future.wait([
        for (var index = 0; index < 4; index++)
          encounters.duplicateAdversary(instance.id),
      ]);
      final copies = await encounters.watchAdversaries(encounter.id).first;
      expect(copies.map((copy) => copy.sortOrder).toSet().length, 5);
      expect(copies.first.currentHp, 20);
      expect(
        copies
            .skip(1)
            .every((copy) => copy.currentHp == 30 && copy.currentStress == 0),
        isTrue,
      );
    },
  );

  test(
    'instance creation and reordering enforce encounter ownership atomically',
    () async {
      final database = db.AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final campaigns = CampaignRepositoryDrift(database);
      final a = await campaigns.create(name: 'A');
      final b = await campaigns.create(name: 'B');
      final templates = AdversaryRepositoryDrift(database);
      final templateA = await templates.createHomebrew(
        campaignId: a.id,
        name: 'A guard',
        hpMax: 4,
        stressMax: 2,
      );
      final templateB = await templates.createHomebrew(
        campaignId: b.id,
        name: 'B guard',
        hpMax: 4,
      );
      final encounters = EncounterRepositoryDrift(database);
      final encounterA = await encounters.create(
        campaignId: a.id,
        name: 'A fight',
      );
      final encounterB = await encounters.create(
        campaignId: b.id,
        name: 'B fight',
      );
      await encounters.addAdversary(encounterA.id, templateA.id);
      await encounters.addAdversary(encounterB.id, templateB.id);
      final instanceA =
          (await encounters.watchAdversaries(encounterA.id).first).single;
      final instanceB =
          (await encounters.watchAdversaries(encounterB.id).first).single;
      await expectLater(
        encounters.addAdversary(encounterA.id, templateB.id),
        throwsArgumentError,
      );
      await expectLater(
        encounters.reorderAdversaries(encounterA.id, [
          instanceA.id,
          instanceB.id,
        ]),
        throwsArgumentError,
      );
      await expectLater(
        encounters.reorderAdversaries(encounterA.id, [
          instanceA.id,
          instanceA.id,
        ]),
        throwsArgumentError,
      );
      await expectLater(
        encounters.reorderAdversaries(encounterA.id, ['missing-instance']),
        throwsArgumentError,
      );
      expect(
        (await encounters.watchAdversaries(encounterA.id).first).single,
        instanceA,
      );
      expect(
        (await encounters.watchAdversaries(encounterB.id).first).single,
        instanceB,
      );

      // Global library entries are allowed in either campaign; retirement must
      // not prevent duplication of a still-referenced instance during play.
      await (database.update(
        database.adversaries,
      )..where((row) => row.id.equals(templateA.id))).write(
        const db.AdversariesCompanion(
          campaignId: Value(null),
          source: Value(AdversarySource.builtin),
        ),
      );
      await encounters.addAdversary(encounterB.id, templateA.id);
      final global = (await encounters.watchAdversaries(encounterB.id).first)
          .singleWhere((instance) => instance.adversaryId == templateA.id);
      await encounters.adjustStat(global.id, EncounterAdversaryStat.hp, -2);
      await (database.update(database.adversaries)
            ..where((row) => row.id.equals(templateA.id)))
          .write(const db.AdversariesCompanion(isArchived: Value(true)));
      await encounters.duplicateAdversary(global.id);
      final copies = (await encounters.watchAdversaries(encounterB.id).first)
          .where((instance) => instance.adversaryId == templateA.id)
          .toList();
      expect(copies, hasLength(2));
      expect(copies.first.currentHp, 2);
      expect((copies.last.currentHp, copies.last.currentStress), (4, 0));
    },
  );

  test(
    'one card ignores unrelated instance changes but observes abilities and removal',
    () async {
      final updates = StreamController<List<EncounterAdversaryView>>();
      final container = ProviderContainer(
        overrides: [
          encounterAdversariesProvider.overrideWith(
            (ref, encounterId) => updates.stream,
          ),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await updates.close();
      });
      final aValues = <EncounterAdversaryView?>[];
      final bValues = <EncounterAdversaryView?>[];
      container.listen(encounterAdversaryProvider(('encounter', 'a')), (
        _,
        next,
      ) {
        if (next.hasValue) aValues.add(next.requireValue);
      });
      container.listen(encounterAdversaryProvider(('encounter', 'b')), (
        _,
        next,
      ) {
        if (next.hasValue) bValues.add(next.requireValue);
      });
      Future<void> emit(List<EncounterAdversaryView> values) async {
        updates.add(values);
        await Future<void>.delayed(Duration.zero);
        await container.pump();
      }

      await emit([_view('a'), _view('b')]);
      expect(aValues.length, 1);
      expect(bValues.length, 1);
      await emit([_view('a', hp: 4), _view('b')]);
      expect(aValues.length, 2);
      expect(
        bValues.length,
        1,
        reason:
            'Unchanged freshly decoded ability objects must not rebuild another card',
      );
      await emit([
        _view('a', hp: 4),
        _view('b', abilityText: 'A revised ability'),
      ]);
      expect(aValues.length, 2);
      expect(
        bValues.length,
        2,
        reason: 'A real ability change must update the card',
      );
      await emit([_view('b', abilityText: 'A revised ability')]);
      expect(aValues.last, isNull);
      expect(bValues.length, 2);
    },
  );
}

EncounterAdversaryView _view(
  String id, {
  int hp = 5,
  String abilityText = 'An ability',
}) => EncounterAdversaryView(
  id: id,
  encounterId: 'encounter',
  adversaryId: 'template-$id',
  displayName: 'Adversary $id',
  role: 'Standard',
  hpMax: 5,
  stressMax: 2,
  currentHp: hp,
  currentStress: 0,
  isDefeated: false,
  sortOrder: id == 'a' ? 0 : 1,
  feats: [Feat(name: 'Ability', text: abilityText)],
);
