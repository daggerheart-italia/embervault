import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:embervault/core/constants/entity_types.dart';
import 'package:embervault/data/db/app_database.dart';
import 'package:embervault/features/attachments/data/attachment_service.dart';
import 'package:embervault/features/campaigns/data/campaign_repository_drift.dart';
import 'package:embervault/features/data_portability/data/campaign_portability_service.dart';
import 'package:embervault/features/data_portability/domain/campaign_portability_exceptions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late Directory dir, dir2;
  late AttachmentService service;
  late String campaignId;
  final png = Uint8List.fromList([1, 2, 3, 4]);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    dir = Directory.systemTemp.createTempSync('att');
    dir2 = Directory.systemTemp.createTempSync('att2');
    service = AttachmentService(db, dir);
    campaignId = (await CampaignRepositoryDrift(db).create(name: 'C')).id;
  });
  tearDown(() async {
    await db.close();
    dir.deleteSync(recursive: true);
    dir2.deleteSync(recursive: true);
  });

  Future<AttachmentRow> put([Uint8List? b, String ext = 'png']) => service.put(
    campaignId: campaignId,
    ownerType: EntityTypes.campaign,
    ownerId: campaignId,
    role: 'banner',
    extension: ext,
    bytes: b ?? png,
  );

  test('put replaces the previous image for the same role', () async {
    final first = await put();
    final second = await put(Uint8List.fromList([9, 9]));
    expect(await db.select(db.attachments).get(), hasLength(1));
    expect(service.fileOf(first).existsSync(), isFalse);
    expect(await service.readBytes(second), [9, 9]);
  });

  test('put rejects bad type and oversize', () async {
    expect(() => put(null, 'exe'), throwsA(isA<InvalidAttachmentException>()));
    expect(
      () => put(Uint8List(attachmentMaxBytes + 1)),
      throwsA(isA<InvalidAttachmentException>()),
    );
  });

  test('sweepOrphans drops rows of deleted owners and stray files', () async {
    final row = await service.put(
      campaignId: campaignId,
      ownerType: EntityTypes.character,
      ownerId: 'gone',
      role: 'portrait',
      extension: 'png',
      bytes: png,
    );
    File('${dir.path}/stray.png').writeAsBytesSync(png);
    await service.sweepOrphans();
    expect(await db.select(db.attachments).get(), isEmpty);
    expect(service.fileOf(row).existsSync(), isFalse);
    expect(File('${dir.path}/stray.png').existsSync(), isFalse);
  });

  test('export/import round trip keeps images', () async {
    final row = await put();
    final zip = await CampaignPortabilityService(
      db,
      () async => service,
    ).exportCampaign(campaignId);
    await CampaignRepositoryDrift(db).delete(campaignId);
    final target = AttachmentService(db, dir2);
    await CampaignPortabilityService(
      db,
      () async => target,
    ).importCampaign(zip);
    final imported = await db.select(db.attachments).getSingle();
    expect(imported.id, row.id);
    expect(await target.readBytes(imported), png);
  });

  test('import rejects an attachment with a bad extension', () async {
    await put();
    final zip = await CampaignPortabilityService(
      db,
      () async => service,
    ).exportCampaign(campaignId);
    final archive = ZipDecoder().decodeBytes(zip);
    final data =
        jsonDecode(
              utf8.decode(archive.findFile('data.json')!.content as List<int>),
            )
            as Map<String, dynamic>;
    (data['attachments'] as List).first['extension'] = 'exe';
    final bad = Archive()
      ..addFile(ArchiveFile('data.json', 0, utf8.encode(jsonEncode(data))));
    await CampaignRepositoryDrift(db).delete(campaignId);
    expect(
      () => CampaignPortabilityService(
        db,
        () async => service,
      ).importCampaign(Uint8List.fromList(ZipEncoder().encode(bad))),
      throwsA(isA<InvalidCampaignFileException>()),
    );
  });
}
