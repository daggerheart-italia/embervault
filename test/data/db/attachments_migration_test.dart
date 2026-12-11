import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:embervault/data/db/app_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

void main() {
  test('v9 to v10 adds attachments and keeps existing data', () async {
    final folder = await Directory.systemTemp.createTemp('embervault-v9-v10-');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/legacy.sqlite');
    final raw = sqlite.sqlite3.open(file.path);
    final snapshot =
        jsonDecode(
              File('drift_schemas/drift_schema_v9.json').readAsStringSync(),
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
    raw.execute('PRAGMA user_version=9');
    raw.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    expect((await db.select(db.campaigns).getSingle()).id, 'c1');
    expect(await db.select(db.attachments).get(), isEmpty);
    await db
        .into(db.attachments)
        .insert(
          AttachmentsCompanion.insert(
            campaignId: 'c1',
            ownerType: 'campaign',
            ownerId: 'c1',
            role: 'banner',
            extension: 'png',
            byteSize: 1,
          ),
        );
    expect(await db.select(db.attachments).get(), hasLength(1));
  });
}
