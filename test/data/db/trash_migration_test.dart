import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:embervault/data/db/app_database.dart';
import 'package:embervault/features/data_portability/data/campaign_portability_service.dart';
import 'package:embervault/features/notes/data/note_repository_drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

void main() {
  test('v12 to v13 adds trash, subpages and revisions and keeps notes', () async {
    final folder = await Directory.systemTemp.createTemp('embervault-v12-v13-');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/legacy.sqlite');
    final raw = sqlite.sqlite3.open(file.path);
    final snapshot =
        jsonDecode(
              File('drift_schemas/drift_schema_v12.json').readAsStringSync(),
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
    raw.execute(
      "INSERT INTO notes(id,campaign_id,title,content_markdown,created_at,updated_at) "
      "VALUES('n1','c1','Old note','body',1000,1000)",
    );
    raw.execute('PRAGMA user_version=12');
    raw.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final note = await db.select(db.notes).getSingle();
    expect(
      (note.title, note.deletedAt, note.parentId),
      ('Old note', null, null),
    );
    // The new columns are live: trashing works and the index follows.
    await NoteRepositoryDrift(db).delete('n1');
    expect((await db.select(db.notes).getSingle()).deletedAt, isNotNull);
  });

  test(
    'import drops a dangling or cyclic parentId instead of failing',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final service = CampaignPortabilityService(db);
      final source = AppDatabase(NativeDatabase.memory());
      addTearDown(source.close);
      final sourceService = CampaignPortabilityService(source);
      await source
          .into(source.campaigns)
          .insert(CampaignsCompanion.insert(id: const Value('c1'), name: 'S'));
      final notes = NoteRepositoryDrift(source);
      final a = await notes.create(campaignId: 'c1', title: 'a');
      final b = await notes.create(
        campaignId: 'c1',
        title: 'b',
        parentId: a.id,
      );
      final c = await notes.create(campaignId: 'c1', title: 'c');
      final zip = await sourceService.exportCampaign('c1');

      final archive = ZipDecoder().decodeBytes(zip);
      final data =
          jsonDecode(
                utf8.decode(
                  archive.findFile('data.json')!.content as List<int>,
                ),
              )
              as Map<String, dynamic>;
      final rows = (data['notes'] as List).cast<Map<String, dynamic>>();
      rows.firstWhere((r) => r['id'] == a.id)['parentId'] =
          b.id; // a <-> b cycle
      rows.firstWhere((r) => r['id'] == c.id)['parentId'] = 'missing';
      final bytes = utf8.encode(jsonEncode(data));
      final tampered = ZipEncoder().encode(
        Archive()..addFile(ArchiveFile('data.json', bytes.length, bytes)),
      );

      await service.importCampaign(Uint8List.fromList(tampered));
      final imported = await db.select(db.notes).get();
      expect(imported, hasLength(3));
      expect(imported.every((n) => n.parentId == null), isTrue);
    },
  );
}
