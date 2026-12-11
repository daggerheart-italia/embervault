import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:embervault/data/db/app_database.dart';
import 'package:embervault/data/db/database_provider.dart';
import 'package:embervault/features/attachments/data/attachment_providers.dart';
import 'package:embervault/features/attachments/data/attachment_service.dart';
import 'package:embervault/features/campaigns/data/campaign_repository_drift.dart';
import 'package:embervault/features/maps/data/map_repository.dart';
import 'package:embervault/features/maps/presentation/map_view_screen.dart';
import 'package:embervault/l10n/app_localization_delegates.dart';
import 'package:embervault/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('long-press on the map creates a pin and opens its dialog', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final dir = Directory.systemTemp.createTempSync('mapview');
    final service = AttachmentService(db, dir);
    late MapRow map;
    await tester.runAsync(() async {
      final campaign = await CampaignRepositoryDrift(db).create(name: 'C');
      map = await MapRepository(db).createMap(campaign.id, 'Regno');
      final rec = ui.PictureRecorder();
      ui.Canvas(rec).drawRect(
        const Rect.fromLTWH(0, 0, 200, 100),
        Paint()..color = const Color(0xFF88AA66),
      );
      final img = await rec.endRecording().toImage(200, 100);
      await service.put(
        campaignId: campaign.id,
        ownerType: 'map',
        ownerId: map.id,
        role: 'base',
        extension: 'png',
        bytes: (await img.toByteData(
          format: ui.ImageByteFormat.png,
        ))!.buffer.asUint8List(),
      );
    });
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(
        () => db.close().timeout(const Duration(seconds: 5), onTimeout: () {}),
      );
    });
    await tester.binding.setSurfaceSize(const Size(1000, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          attachmentServiceProvider.overrideWith((ref) async => service),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MapViewScreen(campaignId: map.campaignId, mapId: map.id),
        ),
      ),
    );
    for (var i = 0; i < 30; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      if (find.byType(InteractiveViewer).evaluate().isNotEmpty) break;
    }
    expect(find.byType(InteractiveViewer), findsOneWidget);

    await tester.longPressAt(const Offset(300, 300));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Porto');
    await tester.tap(find.byType(FilledButton));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump(const Duration(milliseconds: 400));
    final pins = await tester.runAsync(() => db.select(db.mapPins).get());
    expect(pins!.single.label, 'Porto');
    expect(pins.single.x, inInclusiveRange(0, 1));
  });
}
