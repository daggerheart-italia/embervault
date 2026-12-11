import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:embervault/data/db/app_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

void main() {
  test('v10 to v11 adds maps and pins and keeps existing data', () async {
    final folder = await Directory.systemTemp.createTemp('embervault-v10-v11-');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/legacy.sqlite');
    final raw = sqlite.sqlite3.open(file.path);
    final snapshot =
        jsonDecode(
              File('drift_schemas/drift_schema_v10.json').readAsStringSync(),
            )
            as Map;
    for (final entity in snapshot['fixed_sql'] as List) {
      for (final statement in entity['sql'] as List) {
        if (statement['dialect'] == 'sqlite') {
          raw.execute(statement['sql'] as String);
        }
      }
    }
    raw.execute(
      "INSERT INTO campaigns(id,name,created_at,updated_at) VALUES('c1','Legacy',1000,1000)",
    );
    raw.execute('PRAGMA user_version=10');
    raw.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    expect((await db.select(db.campaigns).getSingle()).id, 'c1');
    final map = await db
        .into(db.campaignMaps)
        .insertReturning(
          CampaignMapsCompanion.insert(campaignId: 'c1', name: 'M'),
        );
    await db
        .into(db.mapPins)
        .insert(MapPinsCompanion.insert(mapId: map.id, x: .1, y: .2));
    expect((await db.select(db.mapPins).getSingle()).color, 0);
  });
}
