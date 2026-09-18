import 'dart:io';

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
    },
  );
}
