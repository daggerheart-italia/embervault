import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:embervault/features/attachments/presentation/attachment_picker.dart';
import 'package:embervault/l10n/app_localization_delegates.dart';
import 'package:embervault/l10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('crop dialog returns a PNG with the requested ratio', (
    tester,
  ) async {
    late Uint8List source;
    await tester.runAsync(() async {
      final rec = ui.PictureRecorder();
      ui.Canvas(rec).drawRect(
        const Rect.fromLTWH(0, 0, 400, 400),
        Paint()..color = const Color(0xFF3366CC),
      );
      final img = await rec.endRecording().toImage(400, 400);
      source = (await img.toByteData(
        format: ui.ImageByteFormat.png,
      ))!.buffer.asUint8List();
    });
    Uint8List? result;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showDialog<Uint8List>(
              context: context,
              builder: (_) =>
                  AttachmentCropDialog(bytes: source, aspectRatio: 16 / 9),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
    }
    await tester.tap(find.byType(FilledButton));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    await tester.pumpAndSettle();
    expect(result, isNotNull);
    late ui.Image decoded;
    await tester.runAsync(() async {
      decoded = (await (await ui.instantiateImageCodec(
        result!,
      )).getNextFrame()).image;
    });
    expect(decoded.width / decoded.height, closeTo(16 / 9, 0.02));
  });
}
