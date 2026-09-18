import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:uuid/uuid.dart';

import 'tables/adversaries_table.dart';
import 'tables/campaigns_table.dart';
import 'tables/canvas_nodes_table.dart';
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
    Environments,
    SrdReferenceEntries,
    Encounters,
    EncounterAdversaries,
    CanvasNodes,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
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
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'embervault');
  }
}
