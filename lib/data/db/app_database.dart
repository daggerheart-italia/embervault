import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:uuid/uuid.dart';

import 'tables/adversaries_table.dart';
import 'tables/attachments_table.dart';
import 'tables/maps_table.dart';
import 'tables/revisions_table.dart';
import 'tables/timeline_table.dart';
import 'tables/campaigns_table.dart';
import 'tables/canvas_nodes_table.dart';
import 'tables/canvas_boards_table.dart';
import 'tables/characters_table.dart';
import 'tables/countdowns_table.dart';
import 'tables/encounter_adversaries_table.dart';
import 'tables/encounters_table.dart';
import 'tables/entity_links_table.dart';
import 'tables/environments_table.dart';
import 'tables/fear_history_table.dart';
import 'tables/notes_table.dart';
import 'tables/sessions_table.dart';
import 'tables/srd_reference_entries_table.dart';
import 'tables/tags_table.dart';
import 'tables/world_entries_table.dart';
import 'search_index.dart';
import 'trash.dart';

part 'app_database.g.dart';

/// The single embervault database. All campaigns live in one file,
/// partitioned by `campaignId` — see ADR-002 for the reasoning.
///
/// Schema changes MUST bump [schemaVersion] and add a migration step in
/// [migration]; never edit an already-shipped migration in place.
@DriftDatabase(
  tables: [
    Campaigns,
    Sessions,
    Notes,
    Tags,
    EntityTags,
    EntityLinks,
    Characters,
    Countdowns,
    FearHistory,
    Adversaries,
    AdversaryTranslations,
    Environments,
    EnvironmentTranslations,
    SrdReferenceEntries,
    Encounters,
    EncounterAdversaries,
    CanvasNodes,
    CanvasBoards,
    EncounterMinionGroups,
    EncounterMinionMembers,
    EncounterBudgetDrafts,
    WorldEntries,
    Attachments,
    CampaignMaps,
    MapPins,
    TimelineTracks,
    TimelineEvents,
    Revisions,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 15;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await SearchIndex.install(this);
      await _installBoardIndexes();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        // Milestone 3: GM Session (Fear tracker, Characters, Countdowns).
        await m.addColumn(campaigns, campaigns.fear);
        await m.addColumn(sessions, sessions.scratchpadContent);
        await m.createTable(characters);
        await m.createTable(countdowns);
        await m.createTable(fearHistory);
      }
      if (from < 3) {
        // Milestone 4a: Adversary/Environment library, SRD import (ADR-006).
        await m.createTable(adversaries);
        await m.createTable(environments);
        await m.createTable(srdReferenceEntries);
      }
      if (from < 4) {
        // Milestone 4b: Encounter builder, Active Encounter dashboard.
        await m.createTable(encounters);
        await m.createTable(encounterAdversaries);
      }
      if (from < 5) {
        // Milestone 6: Knowledge system (backlinks, Graph View, Story Canvas).
        await m.createTable(canvasNodes);
      }
      if (from < 6) {
        // Milestone 4 / ADR-008: i18n for Adversaries & Environments.
        if (from >= 3) {
          // If from < 3, createTable(adversaries/environments) above already
          // created them with the new columns.
          await m.addColumn(adversaries, adversaries.sourceBook);
          await m.addColumn(adversaries, adversaries.defaultLocale);
          await m.addColumn(environments, environments.sourceBook);
          await m.addColumn(environments, environments.defaultLocale);
        }
        await m.createTable(adversaryTranslations);
        await m.createTable(environmentTranslations);

        // Migrate existing rows to have default translation (en)
        await customStatement('''
          INSERT INTO adversary_translations (
            adversary_id, locale, name, original_name, role, description,
            motives_and_tactics, attack_name, attack_range, experience, feats_json
          )
          SELECT id, 'en', name, name, role, description,
                 motives_and_tactics, attack_name, attack_range, experience, feats_json
          FROM adversaries;
        ''');

        await customStatement('''
          INSERT INTO environment_translations (
            environment_id, locale, name, original_name, type, description,
            impulses, potential_adversaries, feats_json
          )
          SELECT id, 'en', name, name, type, description,
                 impulses, potential_adversaries, feats_json
          FROM environments;
        ''');
      }
      if (from < 7) {
        // ADR-008 §4: soft-retirement flag for builtin rows no longer in the
        // bundled SRD but still referenced by saved content.
        // If from < 3, createTable(adversaries/environments) above already
        // created them with the is_archived column.
        if (from >= 3) {
          await m.addColumn(adversaries, adversaries.isArchived);
          await m.addColumn(environments, environments.isArchived);
        }
      }
      if (from < 8) {
        // NPCs, places and factions.
        await m.createTable(worldEntries);
      }
      if (from < 9) {
        if (from >= 8) {
          await m.addColumn(worldEntries, worldEntries.propertiesJson);
          await m.addColumn(worldEntries, worldEntries.blocksJson);
        }
        // install() filters on the trash column, which a chained upgrade has
        // not reached yet.
        await _addTrashColumns(m);
        await SearchIndex.install(this);
      }
      if (from < 10) await m.createTable(attachments);
      if (from < 11) {
        await m.createTable(campaignMaps);
        await m.createTable(mapPins);
      }
      if (from < 12) {
        // An older step of a chained upgrade may already have created
        // canvas_nodes with today's columns, so add only the missing ones.
        final existing = {
          for (final r in await customSelect(
            'PRAGMA table_info(canvas_nodes)',
          ).get())
            r.read<String>('name'),
        };
        if (!existing.contains('kind')) {
          await m.addColumn(canvasNodes, canvasNodes.kind);
          await customStatement(
            "UPDATE canvas_nodes SET kind = 'entity' "
            'WHERE entity_type IS NOT NULL',
          );
        }
        if (!existing.contains('title')) {
          await m.addColumn(canvasNodes, canvasNodes.title);
        }
        if (!existing.contains('width')) {
          await m.addColumn(canvasNodes, canvasNodes.width);
        }
        if (!existing.contains('height')) {
          await m.addColumn(canvasNodes, canvasNodes.height);
        }
        await m.createTable(timelineTracks);
        await m.createTable(timelineEvents);
      }
      if (from < 13) {
        await _addTrashColumns(m);
        await m.createTable(revisions);
      }
      if (from < 14) await _addGmOnlyColumns(m);
      if (from < 15) {
        await m.createTable(canvasBoards);
        await m.createTable(encounterMinionGroups);
        await m.createTable(encounterMinionMembers);
        await m.createTable(encounterBudgetDrafts);
        final columns = {
          for (final row in await customSelect(
            'PRAGMA table_info(canvas_nodes)',
          ).get())
            row.read<String>('name'),
        };
        if (!columns.contains('board_id')) {
          await m.addColumn(canvasNodes, canvasNodes.boardId);
        }
        if (!columns.contains('locked')) {
          await m.addColumn(canvasNodes, canvasNodes.locked);
        }
        if (!columns.contains('collapsed')) {
          await m.addColumn(canvasNodes, canvasNodes.collapsed);
        }
        await customStatement(
          "INSERT INTO canvas_boards (id,campaign_id,title) SELECT 'story:' || id,id,'' FROM campaigns",
        );
        await customStatement(
          "UPDATE canvas_nodes SET board_id = 'story:' || campaign_id WHERE board_id IS NULL",
        );
        await _installBoardIndexes();
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await SearchIndex.ensure(this);
      await Trash.purgeExpired(this);
    },
  );

  Future<void> _installBoardIndexes() async {
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS canvas_boards_story ON canvas_boards(campaign_id) WHERE encounter_id IS NULL',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS canvas_nodes_board ON canvas_nodes(board_id)',
    );
    // Historical Story Canvas files may contain duplicate placements; retain
    // every node/attachment rather than deleting user content during upgrade.
    await customStatement(
      "CREATE UNIQUE INDEX IF NOT EXISTS canvas_nodes_board_target ON canvas_nodes(board_id,entity_type,entity_id) WHERE board_id NOT LIKE 'story:%' AND entity_type IS NOT NULL AND entity_id IS NOT NULL",
    );
  }

  /// Adds `deleted_at` (notes, world entries) and `parent_id` (notes) where the
  /// table exists without them; safe to call repeatedly in a chained upgrade.
  Future<void> _addTrashColumns(Migrator m) async {
    Future<Set<String>> columns(String table) async => {
      for (final r in await customSelect('PRAGMA table_info($table)').get())
        r.read<String>('name'),
    };
    final notesColumns = await columns('notes');
    if (notesColumns.isNotEmpty && !notesColumns.contains('deleted_at')) {
      await m.addColumn(notes, notes.deletedAt);
    }
    if (notesColumns.isNotEmpty && !notesColumns.contains('parent_id')) {
      await m.addColumn(notes, notes.parentId);
    }
    final worldColumns = await columns('world_entries');
    if (worldColumns.isNotEmpty && !worldColumns.contains('deleted_at')) {
      await m.addColumn(worldEntries, worldEntries.deletedAt);
    }
  }

  /// Adds `gm_only` to notes and world entries where it is missing (a chained
  /// upgrade can create these tables with the current definition first).
  Future<void> _addGmOnlyColumns(Migrator m) async {
    Future<bool> has(String table) async => (await customSelect(
      'PRAGMA table_info($table)',
    ).get()).any((r) => r.read<String>('name') == 'gm_only');
    if (!await has('notes')) await m.addColumn(notes, notes.gmOnly);
    if (!await has('world_entries')) {
      await m.addColumn(worldEntries, worldEntries.gmOnly);
    }
  }

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'embervault');
  }
}
