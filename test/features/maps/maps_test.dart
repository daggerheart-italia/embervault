import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:embervault/data/db/app_database.dart';
import 'package:embervault/features/attachments/data/attachment_service.dart';
import 'package:embervault/features/campaigns/data/campaign_repository_drift.dart';
import 'package:embervault/features/data_portability/data/campaign_portability_service.dart';
import 'package:embervault/features/maps/data/map_repository.dart';
import 'package:embervault/features/maps/domain/map_clusters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('clusterPins', () {
    test('merges nearby pins, keeps far ones, averages the center', () {
      final pins = [const Offset(10, 10), Offset(20, 20), Offset(500, 500)];
      final c = clusterPins<Offset>(pins, (p) => p, 40);
      expect(c, hasLength(2));
      final merged = c.firstWhere((e) => e.items.length == 2);
      expect(merged.center, Offset(15, 15));
    });

    test('200 pins cluster well inside a frame budget', () {
      final pins = [
        for (var i = 0; i < 200; i++)
          Offset((i * 37) % 1000.0, (i * 91) % 700.0),
      ];
      final sw = Stopwatch()..start();
      for (var i = 0; i < 100; i++) {
        clusterPins<Offset>(pins, (p) => p, 33);
      }
      // 100 passes; one pass must be far below the 16 ms frame.
      expect(sw.elapsedMilliseconds / 100, lessThan(2));
    });
  });

  group('repository and export', () {
    late AppDatabase db;
    late Directory dir, dir2;
    late AttachmentService service;
    late String campaignId;
    final png = Uint8List.fromList([1, 2, 3, 4]);

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      dir = Directory.systemTemp.createTempSync('maps');
      dir2 = Directory.systemTemp.createTempSync('maps2');
      service = AttachmentService(db, dir);
      campaignId = (await CampaignRepositoryDrift(db).create(name: 'C')).id;
    });
    tearDown(() async {
      await db.close();
      dir.deleteSync(recursive: true);
      dir2.deleteSync(recursive: true);
    });

    test('pin coordinates are clamped to 0..1', () async {
      final repo = MapRepository(db);
      final map = await repo.createMap(campaignId, 'M');
      final pin = await repo.addPin(map.id, x: -3, y: 9);
      expect((pin.x, pin.y), (0.0, 1.0));
      await repo.updatePin(pin.id, x: 2);
      expect((await db.select(db.mapPins).getSingle()).x, 1.0);
    });

    test('deleting a map removes its pins and image', () async {
      final repo = MapRepository(db);
      final map = await repo.createMap(campaignId, 'M');
      final row = await service.put(
        campaignId: campaignId,
        ownerType: 'map',
        ownerId: map.id,
        role: 'base',
        extension: 'png',
        bytes: png,
      );
      await repo.addPin(map.id, x: .5, y: .5);
      await repo.deleteMap(map.id, service);
      expect(await db.select(db.mapPins).get(), isEmpty);
      expect(await db.select(db.attachments).get(), isEmpty);
      expect(service.fileOf(row).existsSync(), isFalse);
    });

    test(
      'export/import round trip keeps maps, pins and the base image',
      () async {
        final repo = MapRepository(db);
        final map = await repo.createMap(campaignId, 'Regno');
        await service.put(
          campaignId: campaignId,
          ownerType: 'map',
          ownerId: map.id,
          role: 'base',
          extension: 'png',
          bytes: png,
        );
        final pin = await repo.addPin(map.id, x: .25, y: .75, label: 'Porto');
        final zip = await CampaignPortabilityService(
          db,
          () async => service,
        ).exportCampaign(campaignId);
        await CampaignRepositoryDrift(db).delete(campaignId);
        expect(await db.select(db.mapPins).get(), isEmpty);

        final target = AttachmentService(db, dir2);
        await CampaignPortabilityService(
          db,
          () async => target,
        ).importCampaign(zip);
        final pins = await db.select(db.mapPins).get();
        expect(pins.single.id, pin.id);
        expect((pins.single.x, pins.single.label), (.25, 'Porto'));
        expect((await db.select(db.campaignMaps).getSingle()).name, 'Regno');
        expect(
          await target.readBytes(await db.select(db.attachments).getSingle()),
          png,
        );
      },
    );
  });
}
