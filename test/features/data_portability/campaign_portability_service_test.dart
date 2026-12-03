import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:embervault/core/constants/entity_types.dart';
import 'package:embervault/data/db/app_database.dart'
    hide Adversary, Environment;
import 'package:embervault/features/adversaries/data/adversary_repository_drift.dart';
import 'package:embervault/features/adversaries/domain/adversary.dart';
import 'package:embervault/features/campaigns/data/campaign_repository_drift.dart';
import 'package:embervault/features/characters/data/character_repository_drift.dart';
import 'package:embervault/features/countdowns/data/countdown_repository_drift.dart';
import 'package:embervault/features/countdowns/domain/countdown.dart';
import 'package:embervault/features/data_portability/data/campaign_portability_service.dart';
import 'package:embervault/features/data_portability/domain/campaign_portability_exceptions.dart';
import 'package:embervault/features/encounters/data/encounter_repository_drift.dart';
import 'package:embervault/features/entity_links/data/entity_link_repository_drift.dart';
import 'package:embervault/features/environments/data/environment_repository_drift.dart';
import 'package:embervault/features/environments/domain/environment.dart';
import 'package:embervault/features/notes/data/note_repository_drift.dart';
import 'package:embervault/features/sessions/data/session_repository_drift.dart';
import 'package:embervault/features/story_canvas/data/canvas_repository_drift.dart';
import 'package:embervault/features/tags/data/tag_repository_drift.dart';
import 'package:flutter_test/flutter_test.dart';

const _builtinAdversary = Adversary(
  id: 'placeholder',
  campaignId: null,
  name: 'Frost Wolf',
  tier: 1,
  role: 'Skulk',
  description: '',
  motivesAndTactics: '',
  difficulty: 10,
  thresholds: '',
  hpMax: 5,
  stressMax: 3,
  attackModifier: '',
  attackName: '',
  attackRange: '',
  damage: '',
  experience: '',
  feats: [],
  source: AdversarySource.builtin,
  isFavorite: false,
);

const _builtinEnvironment = Environment(
  id: 'placeholder',
  campaignId: null,
  name: 'Frozen Pass',
  tier: 1,
  type: 'Exploration',
  description: '',
  impulses: '',
  difficulty: '',
  potentialAdversaries: '',
  feats: [],
  source: EnvironmentSource.builtin,
  isFavorite: false,
);

void main() {
  group('CampaignPortabilityService', () {
    late AppDatabase sourceDb;
    late CampaignPortabilityService sourceService;
    late String campaignId;

    setUp(() async {
      sourceDb = AppDatabase(NativeDatabase.memory());
      sourceService = CampaignPortabilityService(sourceDb);

      final campaign = await CampaignRepositoryDrift(
        sourceDb,
      ).create(name: 'Ashfall');
      campaignId = campaign.id;

      final note = await NoteRepositoryDrift(
        sourceDb,
      ).create(campaignId: campaignId, title: 'Ambush plans');
      final character = await CharacterRepositoryDrift(
        sourceDb,
      ).create(campaignId: campaignId, name: 'Arannis', hpMax: 6);
      await TagRepositoryDrift(sourceDb).setTagsForEntity(
        campaignId: campaignId,
        entityType: EntityTypes.note,
        entityId: note.id,
        tagNames: ['important'],
      );
      await EntityLinkRepositoryDrift(sourceDb).addLink(
        campaignId: campaignId,
        sourceType: EntityTypes.note,
        sourceId: note.id,
        targetType: EntityTypes.character,
        targetId: character.id,
      );
      final session = await SessionRepositoryDrift(sourceDb).start(campaignId);
      await CampaignRepositoryDrift(
        sourceDb,
      ).adjustFear(campaignId, 2, sessionId: session.id);
      await CountdownRepositoryDrift(sourceDb).create(
        campaignId: campaignId,
        sessionId: session.id,
        name: 'The bridge collapses',
        type: CountdownType.numeric,
        maxValue: 6,
      );

      final homebrewAdversary = await AdversaryRepositoryDrift(sourceDb)
          .createHomebrew(
            campaignId: campaignId,
            name: 'Raider',
            role: 'Standard',
            hpMax: 6,
            stressMax: 3,
          );
      final homebrewEnvironment = await EnvironmentRepositoryDrift(
        sourceDb,
      ).createHomebrew(campaignId: campaignId, name: 'Ruined Bridge');
      await AdversaryRepositoryDrift(sourceDb).upsertBuiltin(_builtinAdversary);
      await EnvironmentRepositoryDrift(
        sourceDb,
      ).upsertBuiltin(_builtinEnvironment);

      await CanvasRepositoryDrift(
        sourceDb,
      ).addStickyNode(campaignId: campaignId, x: 10, y: 20);
      await CanvasRepositoryDrift(sourceDb).addEntityNode(
        campaignId: campaignId,
        entityType: EntityTypes.note,
        entityId: note.id,
        x: 30,
        y: 40,
      );

      final encounters = EncounterRepositoryDrift(sourceDb);
      final homebrewEncounter = await encounters.create(
        campaignId: campaignId,
        name: 'Homebrew ambush',
      );
      await encounters.setEnvironment(
        homebrewEncounter.id,
        homebrewEnvironment.id,
      );
      await encounters.addAdversary(homebrewEncounter.id, homebrewAdversary.id);

      final builtinEncounter = await encounters.create(
        campaignId: campaignId,
        name: 'Frost Wolf den',
      );
      final builtinEnvRow = await (sourceDb.select(
        sourceDb.environments,
      )..where((t) => t.name.equals('Frozen Pass'))).getSingle();
      await encounters.setEnvironment(builtinEncounter.id, builtinEnvRow.id);
      final builtinAdvRow = await (sourceDb.select(
        sourceDb.adversaries,
      )..where((t) => t.name.equals('Frost Wolf'))).getSingle();
      await encounters.addAdversary(builtinEncounter.id, builtinAdvRow.id);
    });

    tearDown(() => sourceDb.close());

    test(
      'exports and re-imports into a fresh install, preserving everything',
      () async {
        final bytes = await sourceService.exportCampaign(campaignId);

        final destDb = AppDatabase(NativeDatabase.memory());
        addTearDown(destDb.close);
        // A different install's SRD import gives "Frost Wolf"/"Frozen Pass" a
        // different id than the source install's — that's the case this test
        // exists to cover.
        await AdversaryRepositoryDrift(destDb).upsertBuiltin(_builtinAdversary);
        await EnvironmentRepositoryDrift(
          destDb,
        ).upsertBuiltin(_builtinEnvironment);
        final destBuiltinAdvId = (await (destDb.select(
          destDb.adversaries,
        )..where((t) => t.name.equals('Frost Wolf'))).getSingle()).id;
        final destBuiltinEnvId = (await (destDb.select(
          destDb.environments,
        )..where((t) => t.name.equals('Frozen Pass'))).getSingle()).id;

        final result = await CampaignPortabilityService(
          destDb,
        ).importCampaign(bytes);

        expect(result.campaignId, campaignId);
        expect(result.campaignName, 'Ashfall');

        final campaign = await (destDb.select(
          destDb.campaigns,
        )..where((t) => t.id.equals(campaignId))).getSingle();
        expect(campaign.name, 'Ashfall');
        expect(
          campaign.fear,
          2,
          reason: 'fear + fear history should carry over',
        );

        expect(await destDb.select(destDb.notes).get(), hasLength(1));
        expect(await destDb.select(destDb.characters).get(), hasLength(1));
        expect(await destDb.select(destDb.sessions).get(), hasLength(1));
        expect(await destDb.select(destDb.countdowns).get(), hasLength(1));
        expect(await destDb.select(destDb.tags).get(), hasLength(1));
        expect(await destDb.select(destDb.entityTags).get(), hasLength(1));
        expect(await destDb.select(destDb.canvasNodes).get(), hasLength(2));

        final links = await destDb.select(destDb.entityLinks).get();
        expect(links, hasLength(1));
        expect(links.single.sourceType, EntityTypes.note);

        // Homebrew adversary/environment keep their original ids.
        final homebrewEncounterRow = await (destDb.select(
          destDb.encounters,
        )..where((t) => t.name.equals('Homebrew ambush'))).getSingle();
        final homebrewEnv = await (destDb.select(
          destDb.environments,
        )..where((t) => t.name.equals('Ruined Bridge'))).getSingle();
        expect(homebrewEncounterRow.environmentId, homebrewEnv.id);

        // Builtin adversary/environment are re-resolved to *this* install's
        // ids, not copied verbatim from the source install.
        final builtinEncounterRow = await (destDb.select(
          destDb.encounters,
        )..where((t) => t.name.equals('Frost Wolf den'))).getSingle();
        expect(builtinEncounterRow.environmentId, destBuiltinEnvId);

        final encounterAdversaries = await (destDb.select(
          destDb.encounterAdversaries,
        )..where((t) => t.encounterId.equals(builtinEncounterRow.id))).get();
        expect(encounterAdversaries.single.adversaryId, destBuiltinAdvId);
      },
    );

    test(
      're-resolves a builtin reference to the canonical srd row even when '
      'the destination has a duplicate legacy UUID row for the same name',
      () async {
        final bytes = await sourceService.exportCampaign(campaignId);

        final destDb = AppDatabase(NativeDatabase.memory());
        addTearDown(destDb.close);
        // Simulate an un-cleaned install: the canonical importer row plus a
        // leftover legacy UUID row for the same "Frost Wolf" name. A naive
        // getSingleOrNull would throw here.
        const canonicalAdv = Adversary(
          id: 'srd:adversary:frost-wolf',
          campaignId: null,
          name: 'Frost Wolf',
          tier: 1,
          role: 'Skulk',
          description: '',
          motivesAndTactics: '',
          difficulty: 10,
          thresholds: '',
          hpMax: 5,
          stressMax: 3,
          attackModifier: '',
          attackName: '',
          attackRange: '',
          damage: '',
          experience: '',
          feats: [],
          source: AdversarySource.builtin,
          isFavorite: false,
        );
        await AdversaryRepositoryDrift(destDb).upsertBuiltin(canonicalAdv);
        // A legacy duplicate with a *different* (random-looking) id.
        await AdversaryRepositoryDrift(destDb).upsertBuiltin(
          const Adversary(
            id: 'legacy-uuid-frost-wolf',
            campaignId: null,
            name: 'Frost Wolf',
            tier: 1,
            role: 'Skulk',
            description: '',
            motivesAndTactics: '',
            difficulty: 10,
            thresholds: '',
            hpMax: 5,
            stressMax: 3,
            attackModifier: '',
            attackName: '',
            attackRange: '',
            damage: '',
            experience: '',
            feats: [],
            source: AdversarySource.builtin,
            isFavorite: false,
          ),
        );
        const canonicalEnv = Environment(
          id: 'srd:environment:frozen-pass',
          campaignId: null,
          name: 'Frozen Pass',
          tier: 1,
          type: 'Exploration',
          description: '',
          impulses: '',
          difficulty: '',
          potentialAdversaries: '',
          feats: [],
          source: EnvironmentSource.builtin,
          isFavorite: false,
        );
        await EnvironmentRepositoryDrift(destDb).upsertBuiltin(canonicalEnv);
        // A legacy duplicate with a *different* (random-looking) id.
        await EnvironmentRepositoryDrift(destDb).upsertBuiltin(
          const Environment(
            id: 'legacy-uuid-frozen-pass',
            campaignId: null,
            name: 'Frozen Pass',
            tier: 1,
            type: 'Exploration',
            description: '',
            impulses: '',
            difficulty: '',
            potentialAdversaries: '',
            feats: [],
            source: EnvironmentSource.builtin,
            isFavorite: false,
          ),
        );

        await CampaignPortabilityService(destDb).importCampaign(bytes);

        final builtinEncounterRow = await (destDb.select(
          destDb.encounters,
        )..where((t) => t.name.equals('Frost Wolf den'))).getSingle();
        expect(
          builtinEncounterRow.environmentId,
          'srd:environment:frozen-pass',
        );

        final encounterAdversaries = await (destDb.select(
          destDb.encounterAdversaries,
        )..where((t) => t.encounterId.equals(builtinEncounterRow.id))).get();
        expect(
          encounterAdversaries.single.adversaryId,
          'srd:adversary:frost-wolf',
          reason: 'canonical srd row preferred over legacy UUID duplicate',
        );
      },
    );

    test(
      'imports a legacy v1 export (name-only builtin references) against '
      'canonical srd ids',
      () async {
        final bytes = await sourceService.exportCampaign(campaignId);

        // Rewrite the archive as a v1-style file: builtin references carry
        // only the plaintext name (no canonical id was ever stored in v1).
        final archive = ZipDecoder().decodeBytes(bytes);
        final dataFile = archive.findFile('data.json')!;
        final raw = jsonDecode(utf8.decode(dataFile.content as List<int>))
            as Map<String, dynamic>;
        (raw['manifest'] as Map)['formatVersion'] = 1;
        for (final row in (raw['encounterAdversaries'] as List)) {
          final m = row as Map<String, dynamic>;
          if (m['builtinAdversaryName'] != null) m['adversaryId'] = '';
        }
        final legacyEnvId = (await (sourceDb.select(sourceDb.environments)
              ..where((t) => t.name.equals('Frozen Pass'))).getSingle())
            .id;
        for (final row in (raw['encounters'] as List)) {
          final m = row as Map<String, dynamic>;
          if (m['builtinEnvironmentName'] != null) {
            m['environmentId'] = legacyEnvId;
          }
        }
        final legacyZip = ZipEncoder().encode(
          Archive()
            ..addFile(
              ArchiveFile(
                'data.json',
                utf8.encode(jsonEncode(raw)).length,
                utf8.encode(jsonEncode(raw)),
              ),
            ),
        );

        final destDb = AppDatabase(NativeDatabase.memory());
        addTearDown(destDb.close);
        await AdversaryRepositoryDrift(destDb).upsertBuiltin(_builtinAdversary);
        await EnvironmentRepositoryDrift(
          destDb,
        ).upsertBuiltin(_builtinEnvironment);

        await CampaignPortabilityService(destDb).importCampaign(
          Uint8List.fromList(legacyZip),
        );

        final builtinEncounterRow = await (destDb.select(
          destDb.encounters,
        )..where((t) => t.name.equals('Frost Wolf den'))).getSingle();
        expect(
          builtinEncounterRow.environmentId,
          isNotNull,
          reason: 'v1 name-based reference still resolves on import',
        );
        final encounterAdversaries = await (destDb.select(
          destDb.encounterAdversaries,
        )..where((t) => t.encounterId.equals(builtinEncounterRow.id))).get();
        expect(encounterAdversaries, hasLength(1));
      },
    );

    test(
      'skips an EncounterAdversary whose builtin template no longer exists on this install',
      () async {
        final bytes = await sourceService.exportCampaign(campaignId);

        // No SRD content seeded here at all.
        final destDb = AppDatabase(NativeDatabase.memory());
        addTearDown(destDb.close);

        await CampaignPortabilityService(destDb).importCampaign(bytes);

        final builtinEncounterRow = await (destDb.select(
          destDb.encounters,
        )..where((t) => t.name.equals('Frost Wolf den'))).getSingle();
        expect(
          builtinEncounterRow.environmentId,
          isNull,
          reason:
              'unresolvable builtin environment reference clears rather than dangles',
        );
        final encounterAdversaries = await (destDb.select(
          destDb.encounterAdversaries,
        )..where((t) => t.encounterId.equals(builtinEncounterRow.id))).get();
        expect(
          encounterAdversaries,
          isEmpty,
          reason:
              'unresolvable builtin adversary instance is skipped, not left dangling',
        );
      },
    );

    test('importing the same export twice refuses the second one', () async {
      final bytes = await sourceService.exportCampaign(campaignId);
      final destDb = AppDatabase(NativeDatabase.memory());
      addTearDown(destDb.close);
      final destService = CampaignPortabilityService(destDb);
      await destService.importCampaign(bytes);

      await expectLater(
        destService.importCampaign(bytes),
        throwsA(isA<CampaignAlreadyExistsException>()),
      );
    });

    test(
      'importing garbage bytes throws InvalidCampaignFileException',
      () async {
        final destDb = AppDatabase(NativeDatabase.memory());
        addTearDown(destDb.close);

        await expectLater(
          CampaignPortabilityService(
            destDb,
          ).importCampaign(Uint8List.fromList([1, 2, 3])),
          throwsA(isA<InvalidCampaignFileException>()),
        );
      },
    );
  });
}
