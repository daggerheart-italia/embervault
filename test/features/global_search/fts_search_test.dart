import 'dart:convert';
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:embervault/data/db/app_database.dart' as db;
import 'package:embervault/features/campaigns/data/campaign_repository_drift.dart';
import 'package:embervault/features/global_search/data/global_search_repository_drift.dart';
import 'package:embervault/features/global_search/domain/search_result.dart';
import 'package:embervault/features/srd_reference/data/srd_reference_repository_drift.dart';
import 'package:embervault/features/srd_reference/domain/srd_reference_entry.dart';

void main() {
  test(
    'FTS searches bodies, accents and SRD aliases, deduplicates translations and stays in scope',
    () async {
      final database = db.AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final c = await CampaignRepositoryDrift(database).create(name: 'Scope');
      final other = await CampaignRepositoryDrift(
        database,
      ).create(name: 'Other');
      await database
          .into(database.notes)
          .insert(
            db.NotesCompanion.insert(
              id: const Value('one'),
              campaignId: c.id,
              title: 'Café',
              contentMarkdown: const Value('A hidden silver key'),
            ),
          );
      await database
          .into(database.notes)
          .insert(
            db.NotesCompanion.insert(
              id: const Value('two'),
              campaignId: other.id,
              title: 'Silver secret',
            ),
          );
      final srd = SrdReferenceRepositoryDrift(database);
      await srd.upsert(
        SrdReferenceEntry(
          id: 'sword-en',
          category: 'weapon',
          locale: 'en',
          name: 'Broadsword',
          tier: 1,
          data: const {'name': 'Broadsword', 'damage': 'd8 phy'},
        ),
      );
      await srd.upsert(
        SrdReferenceEntry(
          id: 'sword-it',
          category: 'weapon',
          locale: 'it',
          name: 'Spadone',
          tier: 1,
          data: const {
            'name': 'Spadone',
            'original': 'Broadsword',
            'damage': 'd8 fis',
          },
        ),
      );
      final search = GlobalSearchRepositoryDrift(database, locale: 'it');
      expect((await search.search('cafe')).single.id, 'one');
      expect(
        (await search.search('silver', campaignId: c.id)).single.id,
        'one',
      );
      final results = await search.search('Broadsword');
      expect(results.length, 1);
      expect(results.single.type, SearchResultType.srdReference);
      expect(results.single.title, 'Spadone');
      expect(await search.search('"\'%; --'), isEmpty);
      await (database.update(
        database.notes,
      )..where((t) => t.id.equals('one'))).write(
        const db.NotesCompanion(contentMarkdown: Value('A bronze token')),
      );
      expect(await search.search('silver', campaignId: c.id), isEmpty);
      expect((await search.search('bronze')).single.id, 'one');
      await (database.delete(
        database.notes,
      )..where((t) => t.id.equals('one'))).go();
      expect(await search.search('bronze'), isEmpty);
    },
  );
  test(
    'FTS searches 10,000 records within the 100 ms acceptance budget',
    () async {
      final database = db.AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final c = await CampaignRepositoryDrift(
        database,
      ).create(name: 'Benchmark');
      await database.batch(
        (batch) => batch.insertAll(database.notes, [
          for (var i = 0; i < 10000; i++)
            db.NotesCompanion.insert(
              id: Value('record-$i'),
              campaignId: c.id,
              title: 'Needle $i',
              contentMarkdown: Value('Archive document number $i'),
            ),
        ]),
      );
      final search = GlobalSearchRepositoryDrift(database);
      await search.search('needle', campaignId: c.id);
      final samples = <double>[];
      for (var i = 0; i < 21; i++) {
        final timer = Stopwatch()..start();
        final hits = await search.search('needle', campaignId: c.id);
        timer.stop();
        expect(hits.length, 5);
        samples.add(timer.elapsedMicroseconds / 1000);
      }
      samples.sort();
      // True p95 of 21 samples: tolerates one outlier (GC, loaded machine).
      final p95 = samples[(samples.length * 0.95).ceil() - 1];
      final report = {
        'records': 10000,
        'query': 'needle',
        'samplesMs': samples,
        'p95Ms': p95,
      };
      final file = File('build/redesign/fts-benchmark.json');
      await file.parent.create(recursive: true);
      await file.writeAsString(
        const JsonEncoder.withIndent('  ').convert(report),
      );
      expect(p95, lessThan(100), reason: 'FTS p95 on 10k records: $p95 ms');
    },
  );
}
