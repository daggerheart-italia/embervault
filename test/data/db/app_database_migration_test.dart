import 'dart:io';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:embervault/data/db/app_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sqlite3;

void main() {
  test(
    'migrates a schema v1 database all the way to v5, preserving existing data',
    () async {
      final dir = await Directory.systemTemp.createTemp(
        'embervault_migration_test',
      );
      addTearDown(() => dir.delete(recursive: true));
      final file = File(p.join(dir.path, 'legacy.sqlite'));

      // Hand-build the exact shape the database had at schema v1 (Milestones
      // 0-2): no `campaigns.fear`, no `sessions.scratchpad_content`, and none
      // of the Milestone 3 tables.
      final legacyDb = sqlite3.sqlite3.open(file.path);
      legacyDb.execute('''
      CREATE TABLE campaigns (
        id TEXT NOT NULL PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        banner_image_path TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      );
    ''');
      legacyDb.execute('''
      CREATE TABLE notes (
        id TEXT NOT NULL PRIMARY KEY,
        campaign_id TEXT NOT NULL REFERENCES campaigns(id) ON DELETE CASCADE,
        title TEXT NOT NULL,
        content_markdown TEXT NOT NULL DEFAULT '',
        is_pinned INTEGER NOT NULL DEFAULT 0,
        is_favorite INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      );
    ''');
      legacyDb.execute('''
      CREATE TABLE sessions (
        id TEXT NOT NULL PRIMARY KEY,
        campaign_id TEXT NOT NULL REFERENCES campaigns(id) ON DELETE CASCADE,
        number INTEGER NOT NULL,
        title TEXT NOT NULL DEFAULT '',
        date INTEGER NOT NULL,
        status TEXT NOT NULL DEFAULT 'planned',
        recap_note_id TEXT REFERENCES notes(id) ON DELETE SET NULL,
        created_at INTEGER NOT NULL
      );
    ''');
      legacyDb.execute(
        "INSERT INTO campaigns (id, name, description, created_at, updated_at) "
        "VALUES ('c1', 'Legacy Campaign', 'A campaign from before Milestone 3', 1000, 1000);",
      );
      legacyDb.execute(
        "INSERT INTO sessions (id, campaign_id, number, date, created_at) "
        "VALUES ('s1', 'c1', 1, 1000, 1000);",
      );
      legacyDb.execute('PRAGMA user_version = 1;');
      legacyDb.close();

      final db = AppDatabase(NativeDatabase(file));
      addTearDown(db.close);

      final campaign = await (db.select(
        db.campaigns,
      )..where((t) => t.id.equals('c1'))).getSingle();
      expect(campaign.name, 'Legacy Campaign');
      expect(
        campaign.fear,
        0,
        reason: 'new column should default to 0 for existing rows',
      );

      final session = await (db.select(
        db.sessions,
      )..where((t) => t.id.equals('s1'))).getSingle();
      expect(session.scratchpadContent, '');

      expect(await db.select(db.characters).get(), isEmpty);
      expect(await db.select(db.countdowns).get(), isEmpty);
      expect(await db.select(db.fearHistory).get(), isEmpty);

      // Milestone 4 tables (v3, v4) should also exist — a real upgrading
      // install jumps straight from v1 to the current version in one run.
      expect(await db.select(db.adversaries).get(), isEmpty);
      expect(await db.select(db.environments).get(), isEmpty);
      expect(await db.select(db.srdReferenceEntries).get(), isEmpty);
      expect(await db.select(db.encounters).get(), isEmpty);
      expect(await db.select(db.encounterAdversaries).get(), isEmpty);

      // Milestone 6 table (v5).
      expect(await db.select(db.canvasNodes).get(), isEmpty);

      // Milestone 4 / ADR-008 tables (v6).
      expect(await db.select(db.adversaryTranslations).get(), isEmpty);
      expect(await db.select(db.environmentTranslations).get(), isEmpty);
    },
  );

  test(
    'migrates from schema v5 to v6, populating translations and new columns for existing adversaries and environments',
    () async {
      final dir = await Directory.systemTemp.createTemp(
        'embervault_migration_v5_v6_test',
      );
      addTearDown(() => dir.delete(recursive: true));
      final file = File(p.join(dir.path, 'v5.sqlite'));

      final legacyDb = sqlite3.sqlite3.open(file.path);
      // Create v5 tables for adversaries and environments (without source_book, default_locale, and translations)
      legacyDb.execute('''
        CREATE TABLE adversaries (
          id TEXT NOT NULL PRIMARY KEY,
          campaign_id TEXT,
          name TEXT NOT NULL,
          tier INTEGER NOT NULL DEFAULT 1,
          role TEXT NOT NULL DEFAULT '',
          description TEXT NOT NULL DEFAULT '',
          motives_and_tactics TEXT NOT NULL DEFAULT '',
          difficulty INTEGER NOT NULL DEFAULT 0,
          thresholds TEXT NOT NULL DEFAULT '',
          hp_max INTEGER NOT NULL DEFAULT 0,
          stress_max INTEGER NOT NULL DEFAULT 0,
          attack_modifier TEXT NOT NULL DEFAULT '',
          attack_name TEXT NOT NULL DEFAULT '',
          attack_range TEXT NOT NULL DEFAULT '',
          damage TEXT NOT NULL DEFAULT '',
          experience TEXT NOT NULL DEFAULT '',
          feats_json TEXT NOT NULL DEFAULT '[]',
          source TEXT NOT NULL DEFAULT 'homebrew',
          is_favorite INTEGER NOT NULL DEFAULT 0
        );
      ''');
      legacyDb.execute('''
        CREATE TABLE environments (
          id TEXT NOT NULL PRIMARY KEY,
          campaign_id TEXT,
          name TEXT NOT NULL,
          tier INTEGER NOT NULL DEFAULT 1,
          type TEXT NOT NULL DEFAULT '',
          description TEXT NOT NULL DEFAULT '',
          impulses TEXT NOT NULL DEFAULT '',
          difficulty TEXT NOT NULL DEFAULT '',
          potential_adversaries TEXT NOT NULL DEFAULT '',
          feats_json TEXT NOT NULL DEFAULT '[]',
          source TEXT NOT NULL DEFAULT 'homebrew',
          is_favorite INTEGER NOT NULL DEFAULT 0
        );
      ''');

      legacyDb.execute('''
        INSERT INTO adversaries (id, name, role, description, motives_and_tactics, attack_name, attack_range, damage, experience, feats_json)
        VALUES ('adv-1', 'Acid Burrower', 'Solo', 'Insectoid terror', 'Burrow and bite', 'Claws', 'Close', '1d12 phy', 'Tremor +2', '[{"name":"Bite","text":"Acidic"}]');
      ''');
      legacyDb.execute('''
        INSERT INTO environments (id, name, type, description, impulses, potential_adversaries, feats_json)
        VALUES ('env-1', 'Ancient Woods', 'Exploration', 'Dark forest', 'Lurk, trap', 'Bears, Wolves', '[]');
      ''');

      completeLegacyTables(legacyDb, 5);
      legacyDb.execute('PRAGMA user_version = 5;');
      legacyDb.close();

      final db = AppDatabase(NativeDatabase(file));
      addTearDown(db.close);

      final adv = await (db.select(
        db.adversaries,
      )..where((t) => t.id.equals('adv-1'))).getSingle();
      expect(adv.sourceBook, 'core');
      expect(adv.defaultLocale, 'en');

      final advTranslation =
          await (db.select(db.adversaryTranslations)..where(
                (t) => t.adversaryId.equals('adv-1') & t.locale.equals('en'),
              ))
              .getSingle();
      expect(advTranslation.name, 'Acid Burrower');
      expect(advTranslation.originalName, 'Acid Burrower');
      expect(advTranslation.role, 'Solo');
      expect(advTranslation.description, 'Insectoid terror');
      expect(advTranslation.motivesAndTactics, 'Burrow and bite');
      expect(advTranslation.attackName, 'Claws');
      expect(advTranslation.featsJson, '[{"name":"Bite","text":"Acidic"}]');

      final env = await (db.select(
        db.environments,
      )..where((t) => t.id.equals('env-1'))).getSingle();
      expect(env.sourceBook, 'core');
      expect(env.defaultLocale, 'en');

      final envTranslation =
          await (db.select(db.environmentTranslations)..where(
                (t) => t.environmentId.equals('env-1') & t.locale.equals('en'),
              ))
              .getSingle();
      expect(envTranslation.name, 'Ancient Woods');
      expect(envTranslation.originalName, 'Ancient Woods');
      expect(envTranslation.type, 'Exploration');
      expect(envTranslation.description, 'Dark forest');
      expect(envTranslation.impulses, 'Lurk, trap');
      expect(envTranslation.potentialAdversaries, 'Bears, Wolves');
    },
  );

  test(
    'migrates from schema v6 to v7, adding is_archived defaulting to 0 and preserving data',
    () async {
      final dir = await Directory.systemTemp.createTemp(
        'embervault_migration_v6_v7_test',
      );
      addTearDown(() => dir.delete(recursive: true));
      final file = File(p.join(dir.path, 'v6.sqlite'));

      final legacyDb = sqlite3.sqlite3.open(file.path);
      legacyDb.execute('''
        CREATE TABLE adversaries (
          id TEXT NOT NULL PRIMARY KEY,
          campaign_id TEXT,
          name TEXT NOT NULL,
          tier INTEGER NOT NULL DEFAULT 1,
          role TEXT NOT NULL DEFAULT '',
          description TEXT NOT NULL DEFAULT '',
          motives_and_tactics TEXT NOT NULL DEFAULT '',
          difficulty INTEGER NOT NULL DEFAULT 0,
          thresholds TEXT NOT NULL DEFAULT '',
          hp_max INTEGER NOT NULL DEFAULT 0,
          stress_max INTEGER NOT NULL DEFAULT 0,
          attack_modifier TEXT NOT NULL DEFAULT '',
          attack_name TEXT NOT NULL DEFAULT '',
          attack_range TEXT NOT NULL DEFAULT '',
          damage TEXT NOT NULL DEFAULT '',
          experience TEXT NOT NULL DEFAULT '',
          feats_json TEXT NOT NULL DEFAULT '[]',
          source TEXT NOT NULL DEFAULT 'homebrew',
          source_book TEXT NOT NULL DEFAULT 'core',
          default_locale TEXT NOT NULL DEFAULT 'en',
          is_favorite INTEGER NOT NULL DEFAULT 0
        );
      ''');
      legacyDb.execute('''
        CREATE TABLE environments (
          id TEXT NOT NULL PRIMARY KEY,
          campaign_id TEXT,
          name TEXT NOT NULL,
          tier INTEGER NOT NULL DEFAULT 1,
          type TEXT NOT NULL DEFAULT '',
          description TEXT NOT NULL DEFAULT '',
          impulses TEXT NOT NULL DEFAULT '',
          difficulty TEXT NOT NULL DEFAULT '',
          potential_adversaries TEXT NOT NULL DEFAULT '',
          feats_json TEXT NOT NULL DEFAULT '[]',
          source TEXT NOT NULL DEFAULT 'homebrew',
          source_book TEXT NOT NULL DEFAULT 'core',
          default_locale TEXT NOT NULL DEFAULT 'en',
          is_favorite INTEGER NOT NULL DEFAULT 0
        );
      ''');

      legacyDb.execute('''
        INSERT INTO adversaries (id, name, role, hp_max, stress_max, source)
        VALUES ('srd:adversary:acid-burrower', 'Acid Burrower', 'Solo', 8, 3, 'builtin');
      ''');
      legacyDb.execute('''
        INSERT INTO environments (id, name, type, source)
        VALUES ('srd:environment:abandoned-grove', 'Abandoned Grove', 'Exploration', 'builtin');
      ''');
      completeLegacyTables(legacyDb, 6);
      legacyDb.execute('PRAGMA user_version = 6;');
      legacyDb.close();

      final db = AppDatabase(NativeDatabase(file));
      addTearDown(db.close);

      final adv = await (db.select(
        db.adversaries,
      )..where((t) => t.id.equals('srd:adversary:acid-burrower'))).getSingle();
      expect(adv.isArchived, isFalse, reason: 'new column defaults to 0');
      expect(adv.name, 'Acid Burrower');

      final env =
          await (db.select(db.environments)
                ..where((t) => t.id.equals('srd:environment:abandoned-grove')))
              .getSingle();
      expect(env.isArchived, isFalse);
      expect(env.name, 'Abandoned Grove');
    },
  );
}

// The original focused fixtures only declared adversaries/environments. The
// real v5/v6 database also had the campaign/note/character/SRD tables, which the
// v9 full-text backfill must inspect. Retain the old table definitions above;
// fill only absent tables from the committed v7 snapshot (unchanged in v7).
void completeLegacyTables(sqlite3.Database database, int version) {
  final snapshot =
      jsonDecode(File('drift_schemas/drift_schema_v7.json').readAsStringSync())
          as Map;
  for (final entity in snapshot['fixed_sql'] as List) {
    final name = entity['name'] as String;
    if (version < 6 &&
        ['adversary_translations', 'environment_translations'].contains(name)) {
      continue;
    }
    for (final statement in entity['sql'] as List) {
      if (statement['dialect'] == 'sqlite') {
        database.execute(statement['sql'] as String);
      }
    }
  }
}
