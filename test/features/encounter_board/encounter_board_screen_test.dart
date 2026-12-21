import 'package:drift/native.dart';
import 'package:embervault/core/theme/app_theme.dart';
import 'package:embervault/data/db/app_database.dart' as db;
import 'package:embervault/data/db/database_provider.dart';
import 'package:embervault/features/adversaries/data/adversary_repository_drift.dart';
import 'package:embervault/features/campaigns/data/campaign_repository_drift.dart';
import 'package:embervault/features/encounter_board/data/encounter_board_repository_drift.dart';
import 'package:embervault/features/encounter_board/data/encounter_board_service.dart';
import 'package:embervault/features/encounter_board/domain/encounter_board.dart';
import 'package:embervault/features/encounter_board/presentation/encounter_board_screen.dart';
import 'package:embervault/features/encounters/data/encounter_repository_drift.dart';
import 'package:embervault/features/encounters/domain/encounter.dart';
import 'package:embervault/features/story_canvas/data/canvas_repository_drift.dart';
import 'package:embervault/features/settings/presentation/locale_controller.dart';
import 'package:embervault/features/story_canvas/presentation/story_canvas_screen.dart';
import 'package:embervault/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late db.AppDatabase database;
  late EncounterRepositoryDrift encounters;
  late EncounterBoardService service;
  late String campaign, encounter, instance, template;
  setUp(() async {
    database = db.AppDatabase(NativeDatabase.memory());
    encounters = EncounterRepositoryDrift(database);
    service = EncounterBoardService(database);
    campaign = (await CampaignRepositoryDrift(
      database,
    ).create(name: 'Campaign')).id;
    encounter = (await encounters.create(
      campaignId: campaign,
      name: 'Bridge',
    )).id;
    template = (await AdversaryRepositoryDrift(database).createHomebrew(
      campaignId: campaign,
      name: 'Guard',
      hpMax: 6,
      stressMax: 3,
    )).id;
    await encounters.addAdversary(encounter, template);
    instance = (await encounters.watchAdversaries(encounter).first).single.id;
  });
  tearDown(() => database.close());

  Future<void> show(
    WidgetTester tester,
    Widget screen, {
    bool dark = false,
    double width = 1200,
  }) async {
    tester.view.physicalSize = Size(width, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          activeLocaleCodeProvider.overrideWithValue('en'),
        ],
        child: MaterialApp(
          theme: dark ? AppTheme.dark() : AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: screen,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> clean(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  }

  for (final dark in [false, true]) {
    testWidgets(
      'desktop live card adjusts one instance without moving card, dark=$dark',
      (tester) async {
        await service.open(campaign, encounter);
        await service.duplicateAndPlace(campaign, encounter, instance);
        await show(
          tester,
          EncounterBoardScreen(campaignId: campaign, encounterId: encounter),
          dark: dark,
        );
        final hp = find.byKey(ValueKey('boardHp-$instance'));
        expect(hp, findsOneWidget);
        final before = (await tester.runAsync(
          () => CanvasRepositoryDrift(
            database,
          ).watchForBoard(encounterBoardId(encounter)).first,
        ))!.singleWhere((n) => n.entityId == instance);
        await tester.tap(
          find.descendant(
            of: hp,
            matching: find.byIcon(Icons.remove_circle_outline),
          ),
        );
        await tester.pumpAndSettle();
        final rows = (await tester.runAsync(
          () => encounters.watchAdversaries(encounter).first,
        ))!;
        expect(rows.singleWhere((a) => a.id == instance).currentHp, 5);
        expect(rows.singleWhere((a) => a.id != instance).currentHp, 6);
        final after = (await tester.runAsync(
          () => CanvasRepositoryDrift(
            database,
          ).watchForBoard(encounterBoardId(encounter)).first,
        ))!.singleWhere((n) => n.entityId == instance);
        expect(after.x, before.x);
        expect(after.y, before.y);
        expect(tester.takeException(), isNull);
        await clean(tester);
      },
    );
  }

  testWidgets('zoomed-out card shows a summary and restores controls', (
    tester,
  ) async {
    await service.open(campaign, encounter);
    await show(
      tester,
      EncounterBoardScreen(campaignId: campaign, encounterId: encounter),
    );
    final hp = find.byKey(ValueKey('boardHp-$instance'));
    final controller = tester
        .widget<InteractiveViewer>(find.byType(InteractiveViewer))
        .transformationController!;
    final near = controller.value.clone();
    expect(hp, findsOneWidget);

    // Zoom out around the card so it stays in view: only the zoom level differs.
    final focal = tester.getCenter(hp);
    controller.value =
        (Matrix4.translationValues(focal.dx, focal.dy, 0)
          ..scaleByDouble(0.4, 0.4, 1, 1)
          ..translateByDouble(-focal.dx, -focal.dy, 0, 1)) *
        near;
    await tester.pump();
    expect(hp, findsNothing);
    expect(find.textContaining('6/6'), findsOneWidget);

    controller.value = near;
    await tester.pump();
    expect(hp, findsOneWidget);
    await clean(tester);
  });

  testWidgets(
    '375px roster opens a usable sheet and canvas toolbar scrolls without overflow',
    (tester) async {
      await show(
        tester,
        EncounterBoardScreen(campaignId: campaign, encounterId: encounter),
        width: 375,
      );
      await tester.tap(find.byKey(ValueKey('boardRoster-$instance')));
      await tester.pumpAndSettle();
      final hp = find.byKey(ValueKey('boardHp-$instance')).last;
      await tester.tap(
        find.descendant(
          of: hp,
          matching: find.byIcon(Icons.remove_circle_outline),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        (await tester.runAsync(
          () => encounters.watchAdversaries(encounter).first,
        ))!.single.currentHp,
        5,
      );
      await tester.tap(find.byIcon(Icons.close).last);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Board'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final horizontal = find.byWidgetPredicate(
        (w) =>
            w is SingleChildScrollView && w.scrollDirection == Axis.horizontal,
      );
      expect(horizontal, findsWidgets);
      await tester.drag(horizontal.first, const Offset(-350, 0));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await clean(tester);
    },
  );

  testWidgets(
    'layout arrangement undo preserves damage and switching boards restores each viewport',
    (tester) async {
      final board = await service.open(campaign, encounter);
      final otherEncounter = (await encounters.create(
        campaignId: campaign,
        name: 'Tower',
      )).id;
      final other = await service.open(campaign, otherEncounter);
      final boards = EncounterBoardRepositoryDrift(database);
      await boards.saveViewport(
        board.id,
        const BoardViewport(x: -200000, y: -300000, scale: 0.6),
      );
      await boards.saveViewport(
        other.id,
        const BoardViewport(x: 800, y: 900, scale: 1.2),
      );
      Widget surface(String id) =>
          StoryCanvasScreen(campaignId: campaign, boardId: id, embedded: true);
      await show(tester, surface(board.id));
      await tester.tap(find.byTooltip('Arrange cards'));
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => encounters.adjustStat(instance, EncounterAdversaryStat.hp, -2),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Undo'));
      await tester.pumpAndSettle();
      expect(
        (await tester.runAsync(
          () => encounters.watchAdversaries(encounter).first,
        ))!.single.currentHp,
        4,
      );
      await show(tester, surface(other.id), dark: true);
      expect(
        (await tester.runAsync(() => boards.getById(other.id)))!.viewport.x,
        800,
      );
      expect(
        tester
            .widget<IconButton>(
              find.ancestor(
                of: find.byTooltip('Undo'),
                matching: find.byType(IconButton),
              ),
            )
            .onPressed,
        isNull,
      );
      await show(tester, surface(board.id));
      expect(
        (await tester.runAsync(() => boards.getById(board.id)))!.viewport.x,
        -200000,
      );
      expect(tester.takeException(), isNull);
      await clean(tester);
    },
  );
}
