import 'dart:io';
import 'dart:convert';
import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:embervault/data/db/app_database.dart';
import 'package:embervault/features/global_search/data/global_search_repository_drift.dart';

void main() {
  test(
    'v8 to v9 preserves world IDs, text and dates and backfills the FTS index',
    () async {
      final folder = await Directory.systemTemp.createTemp('embervault-v8-v9-');
      addTearDown(() => folder.delete(recursive: true));
      final file = File('${folder.path}/legacy.sqlite');
      final raw = sqlite.sqlite3.open(file.path);
      final snapshot =
          jsonDecode(
                File('drift_schemas/drift_schema_v7.json').readAsStringSync(),
              )
              as Map;
      for (final entity in snapshot['fixed_sql'] as List) {
        for (final statement in entity['sql'] as List) {
          if (statement['dialect'] == 'sqlite') {
            raw.execute(statement['sql'] as String);
          }
        }
      }
      raw.execute('''CREATE TABLE world_entries(id TEXT NOT NULL PRIMARY KEY,
      campaign_id TEXT NOT NULL REFERENCES campaigns(id) ON DELETE CASCADE,
      kind TEXT NOT NULL, name TEXT NOT NULL, description TEXT NOT NULL DEFAULT '',
      created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL)''');
      raw.execute(
        "INSERT INTO campaigns(id,name,created_at,updated_at) VALUES('c1','Legacy',1000,1000)",
      );
      raw.execute(
        "INSERT INTO world_entries VALUES('w1','c1','place',? ,?,1001,2020)",
        ['Città antica', 'A café beyond the gate.'],
      );
      raw.execute(
        "INSERT INTO notes(id,campaign_id,title,content_markdown,created_at,updated_at) VALUES('n1','c1','Legacy note','Old trail',1001,2020)",
      );
      raw.execute('PRAGMA user_version=8');
      raw.close();
      final database = AppDatabase(NativeDatabase(file));
      addTearDown(database.close);
      final row = await database.select(database.worldEntries).getSingle();
      expect(row.id, 'w1');
      expect(row.name, 'Città antica');
      expect(row.description, 'A café beyond the gate.');
      expect(row.createdAt.millisecondsSinceEpoch, 1001000);
      expect(row.updatedAt.millisecondsSinceEpoch, 2020000);
      expect(row.propertiesJson, '[]');
      expect(row.blocksJson, '[]');
      final search = GlobalSearchRepositoryDrift(database);
      expect((await search.search('citta')).single.id, 'w1');
      expect((await search.search('trail')).single.id, 'n1');
    },
  );
}
