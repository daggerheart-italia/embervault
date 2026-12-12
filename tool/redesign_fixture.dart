// Isolated sample workspace for visual regression tests and profile runs.
// It uses an in-memory database and never opens the user's campaigns/settings.
import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:embervault/core/backup/backup_service.dart';
import 'package:embervault/core/core_providers.dart';
import 'package:embervault/core/storage/settings_store.dart';
import 'package:embervault/core/window/app_window_manager.dart';
import 'package:embervault/data/db/app_database.dart';
import 'package:embervault/data/db/database_provider.dart';
import 'package:embervault/features/adversaries/data/adversary_providers.dart';
import 'package:embervault/features/campaigns/data/campaign_providers.dart';
import 'package:embervault/features/campaigns/presentation/active_campaign_controller.dart';
import 'package:embervault/features/characters/data/character_providers.dart';
import 'package:embervault/features/countdowns/data/countdown_providers.dart';
import 'package:embervault/features/countdowns/domain/countdown.dart'
    show CountdownType;
import 'package:embervault/features/encounters/data/encounter_providers.dart';
import 'package:embervault/features/entity_links/data/entity_link_providers.dart';
import 'package:embervault/features/notes/data/note_providers.dart';
import 'package:embervault/features/sessions/data/session_providers.dart';
import 'package:embervault/features/story_canvas/data/canvas_providers.dart';

class PreviewSettingsStore implements SettingsStore {
  PreviewSettingsStore(ThemeMode mode)
    : _values = {
        'app.languageCode': 'en',
        'app.themeMode': mode.name,
        'onboarding.seen': true,
      };
  final Map<String, Object?> _values;
  @override
  T? get<T>(String key) => _values[key] as T?;
  @override
  Future<void> set(String key, Object? value) async => _values[key] = value;
}

class _PreviewBackups extends BackupService {
  _PreviewBackups(super.db, super.settings);
  @override
  Future<List<File>> listBackups() async => [];
}

class RedesignFixture {
  RedesignFixture._(
    this.db,
    this.settings,
    this.container,
    this.campaignId,
    this.noteId,
    this.encounterId,
  );
  final AppDatabase db;
  final PreviewSettingsStore settings;
  final ProviderContainer container;
  final String campaignId, noteId, encounterId;
  Map<String, String> get routes => {
    'campaigns': '/campaigns',
    'overview': '/campaigns/$campaignId',
    'notes': '/campaigns/$campaignId/notes',
    'editor': '/campaigns/$campaignId/notes/$noteId',
    'session': '/campaigns/$campaignId/session',
    'encounters': '/campaigns/$campaignId/encounters',
    'encounter': '/campaigns/$campaignId/encounters/$encounterId',
    'library': '/library',
    'graph': '/campaigns/$campaignId/graph',
    'canvas': '/campaigns/$campaignId/canvas',
    'settings': '/settings',
  };

  static Future<RedesignFixture> create({
    ThemeMode mode = ThemeMode.light,
    List<ProviderObserver> observers = const [],
    Duration? Function(int, Object)? retry,
  }) async {
    final db = AppDatabase(NativeDatabase.memory());
    final settings = PreviewSettingsStore(mode);
    final container = ProviderContainer(
      observers: observers,
      retry: retry ?? ProviderContainer.defaultRetry,
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        localSettingsStoreProvider.overrideWithValue(settings),
        appWindowManagerProvider.overrideWithValue(AppWindowManager(settings)),
        backupServiceProvider.overrideWithValue(_PreviewBackups(db, settings)),
      ],
    );
    final campaign = await container
        .read(campaignRepositoryProvider)
        .create(
          name: 'The Ashen Marches',
          description:
              'Beyond the last watchtower, old roads lead to forgotten kingdoms. A Daggerheart campaign of discovery, danger and unlikely alliances.',
        );
    await container.read(campaignRepositoryProvider).adjustFear(campaign.id, 4);
    await container
        .read(activeCampaignControllerProvider.notifier)
        .setActive(campaign.id);
    await container
        .read(characterRepositoryProvider)
        .create(
          campaignId: campaign.id,
          name: 'Arannis Vale',
          className: 'Ranger',
          hpMax: 6,
          stressMax: 6,
          armorMax: 3,
          hope: 2,
        );
    final notes = <String>[];
    for (final title in [
      'The ruined watchtower',
      'A pact with the river',
      'Paths through the marsh',
    ]) {
      final note = await container
          .read(noteRepositoryProvider)
          .create(campaignId: campaign.id, title: title);
      await container
          .read(noteRepositoryProvider)
          .update(
            note.id,
            contentMarkdown:
                '## Field notes\nThe journey begins at dusk. Keep an eye on the western road.',
            isPinned: notes.isEmpty,
          );
      notes.add(note.id);
    }
    final session = await container
        .read(sessionRepositoryProvider)
        .start(campaign.id);
    await container
        .read(countdownRepositoryProvider)
        .create(
          campaignId: campaign.id,
          sessionId: session.id,
          name: 'The storm arrives',
          type: CountdownType.segmented,
          maxValue: 6,
        );
    final encounter = await container
        .read(encounterRepositoryProvider)
        .create(campaignId: campaign.id, name: 'Ambush at the crossing');
    final adversary = await container
        .read(adversaryRepositoryProvider)
        .createHomebrew(
          campaignId: campaign.id,
          name: 'Marsh stalker',
          role: 'Skulk',
          tier: 1,
          difficulty: 12,
          hpMax: 5,
          stressMax: 3,
          description: 'A silent hunter among the reeds.',
        );
    await container
        .read(encounterRepositoryProvider)
        .addAdversary(encounter.id, adversary.id);
    await container
        .read(entityLinkRepositoryProvider)
        .addLink(
          campaignId: campaign.id,
          sourceType: 'encounter',
          sourceId: encounter.id,
          targetType: 'note',
          targetId: notes.first,
        );
    await container
        .read(entityLinkRepositoryProvider)
        .addLink(
          campaignId: campaign.id,
          sourceType: 'note',
          sourceId: notes.first,
          targetType: 'note',
          targetId: notes[1],
        );
    for (var i = 0; i < 2; i++) {
      await container
          .read(canvasRepositoryProvider)
          .addEntityNode(
            campaignId: campaign.id,
            entityType: 'note',
            entityId: notes[i],
            x: 40 + i * 200,
            y: 80 + i * 100,
          );
    }
    final sticky = await container
        .read(canvasRepositoryProvider)
        .addStickyNode(campaignId: campaign.id, x: 60, y: 320);
    await container
        .read(canvasRepositoryProvider)
        .updateStickyText(sticky.id, 'What is waiting beyond the old bridge?');
    return RedesignFixture._(
      db,
      settings,
      container,
      campaign.id,
      notes.first,
      encounter.id,
    );
  }

  Future<void> dispose() async {
    container.dispose();
    await db.close();
  }
}
