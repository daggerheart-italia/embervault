import 'package:drift/native.dart';
import 'package:embervault/data/db/app_database.dart';
import 'package:embervault/data/db/database_provider.dart';
import 'package:embervault/features/campaigns/data/campaign_repository_drift.dart';
import 'package:embervault/features/timeline/data/timeline_repository.dart';
import 'package:embervault/features/timeline/presentation/timeline_screen.dart';
import 'package:embervault/l10n/app_localization_delegates.dart';
import 'package:embervault/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('paints tracks and events, tap opens the event dialog', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    late String campaignId;
    await tester.runAsync(() async {
      campaignId = (await CampaignRepositoryDrift(db).create(name: 'C')).id;
      final repo = TimelineRepository(db);
      final t = await repo.addTrack(campaignId, 'Guerra');
      await repo.addEvent(t.id, title: 'Assedio', startDay: 0, endDay: 20);
      for (var i = 0; i < 60; i++) {
        await repo.addEvent(t.id, title: 'e$i', startDay: 40 + i);
      }
    });
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
    });
    await tester.binding.setSurfaceSize(const Size(900, 500));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          localizationsDelegates: appLocalizationDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: TimelineScreen(campaignId: campaignId),
        ),
      ),
    );
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    expect(tester.takeException(), isNull);

    // The first event ("Assedio") starts at day 0; the plot starts at x=140
    // with origin day -5 and 8 px/day, so day 0..20 is x 180..340, row 0.
    final plotTopLeft = tester.getTopLeft(
      find.byWidgetPredicate(
        (w) =>
            w is CustomPaint &&
            '${w.painter.runtimeType}' == '_TimelinePainter',
      ),
    );
    await tester.tapAt(plotTopLeft + const Offset(200, 32 + 28));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Assedio'), findsOneWidget);
  });
}
