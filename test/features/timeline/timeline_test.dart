import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:embervault/data/db/app_database.dart';
import 'package:embervault/features/attachments/data/attachment_service.dart';
import 'package:embervault/features/campaigns/data/campaign_repository_drift.dart';
import 'package:embervault/features/data_portability/data/campaign_portability_service.dart';
import 'package:embervault/features/timeline/data/timeline_repository.dart';
import 'package:embervault/features/timeline/domain/timeline_layout.dart';
import 'package:flutter_test/flutter_test.dart';

List<TimelineItem> _layout(List<TimelineSpan> s, double ppd) => layoutTimeline(
  s,
  pixelsPerDay: ppd,
  originDay: 0,
  rowHeight: 56,
  pillHeight: 28,
);

void main() {
  group('layoutTimeline', () {
    const spans = [
      TimelineSpan(id: 'a', trackIndex: 0, startDay: 0),
      TimelineSpan(id: 'b', trackIndex: 0, startDay: 1),
      TimelineSpan(id: 'c', trackIndex: 0, startDay: 100),
      TimelineSpan(id: 'd', trackIndex: 1, startDay: 1),
    ];

    test('zoomed out, close events merge into a +N cluster', () {
      final items = _layout(spans, 2);
      final cluster = items.firstWhere((i) => i.ids.contains('a'));
      expect(cluster.ids, ['a', 'b']);
      expect(cluster.isCluster, isTrue);
      // Other tracks never merge with it.
      expect(items.any((i) => i.ids.contains('d') && i.isCluster), isFalse);
    });

    test('zoomed in, the same events separate', () {
      final items = _layout(spans, 100);
      expect(items.where((i) => i.isCluster), isEmpty);
      expect(items, hasLength(4));
    });

    test('a ranged event spans its days and absorbs overlapping ones', () {
      final items = _layout(const [
        TimelineSpan(id: 'r', trackIndex: 0, startDay: 0, endDay: 50),
        TimelineSpan(id: 's', trackIndex: 0, startDay: 20),
      ], 10);
      expect(items.single.ids, ['r', 's']);
      expect(items.single.rect.width, 500);
    });

    test('rows are placed by track index', () {
      final items = _layout(spans, 100);
      final byId = {for (final i in items) i.ids.single: i};
      expect(byId['d']!.rect.top, byId['a']!.rect.top + 56);
    });

    test('5000 events lay out well inside a frame', () {
      final many = [
        for (var i = 0; i < 5000; i++)
          TimelineSpan(id: '$i', trackIndex: i % 8, startDay: i * 3),
      ];
      _layout(many, 4); // warm-up: JIT and first allocations aren't layout cost
      // Best of 20 single runs: robust to a loaded machine or a GC pause.
      var best = double.infinity;
      for (var i = 0; i < 20; i++) {
        final sw = Stopwatch()..start();
        _layout(many, 4);
        final ms = sw.elapsedMicroseconds / 1000;
        if (ms < best) best = ms;
      }
      expect(best, lessThan(8));
    });
  });

  group('repository and export', () {
    late AppDatabase db;
    late String campaignId;
    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      campaignId = (await CampaignRepositoryDrift(db).create(name: 'C')).id;
    });
    tearDown(() => db.close());

    test('an end day not after the start is stored as a single day', () async {
      final repo = TimelineRepository(db);
      final t = await repo.addTrack(campaignId, 'Politica');
      final e = await repo.addEvent(t.id, title: 'x', startDay: 10, endDay: 4);
      expect(e.endDay, isNull);
      await repo.updateEvent(e.id, title: 'x', startDay: 10, endDay: 10);
      expect((await db.select(db.timelineEvents).getSingle()).endDay, isNull);
    });

    test(
      'deleting a track deletes its events; events are per campaign',
      () async {
        final repo = TimelineRepository(db);
        final other = (await CampaignRepositoryDrift(db).create(name: 'O')).id;
        final t = await repo.addTrack(campaignId, 'A');
        final o = await repo.addTrack(other, 'B');
        await repo.addEvent(t.id, title: 'e1', startDay: 1);
        await repo.addEvent(o.id, title: 'e2', startDay: 2);
        expect((await repo.watchEvents(campaignId).first).map((e) => e.title), [
          'e1',
        ]);
        await repo.deleteTrack(t.id);
        expect(await db.select(db.timelineEvents).get(), hasLength(1));
      },
    );

    test(
      'export/import keeps tracks, events and canvas node geometry',
      () async {
        final repo = TimelineRepository(db);
        final t = await repo.addTrack(campaignId, 'Guerra', color: 2);
        await repo.addEvent(t.id, title: 'Assedio', startDay: 5, endDay: 9);
        await db
            .into(db.canvasNodes)
            .insert(
              CanvasNodesCompanion.insert(
                campaignId: campaignId,
                kind: const Value('group'),
                title: const Value('Atto I'),
                width: const Value(500),
                height: const Value(300),
              ),
            );
        final dir = Directory.systemTemp.createTempSync('tl');
        addTearDown(() => dir.deleteSync(recursive: true));
        final service = AttachmentService(db, dir);
        final zip = await CampaignPortabilityService(
          db,
          () async => service,
        ).exportCampaign(campaignId);
        await CampaignRepositoryDrift(db).delete(campaignId);
        await CampaignPortabilityService(
          db,
          () async => service,
        ).importCampaign(Uint8List.fromList(zip));

        final track = await db.select(db.timelineTracks).getSingle();
        expect((track.name, track.color), ('Guerra', 2));
        final event = await db.select(db.timelineEvents).getSingle();
        expect((event.title, event.startDay, event.endDay), ('Assedio', 5, 9));
        final node = await db.select(db.canvasNodes).getSingle();
        expect(
          (node.kind, node.title, node.width, node.height),
          ('group', 'Atto I', 500.0, 300.0),
        );
      },
    );
  });
}
