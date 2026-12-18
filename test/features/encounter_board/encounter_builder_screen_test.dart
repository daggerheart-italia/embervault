import 'dart:async';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:embervault/data/db/app_database.dart' as db;
import 'package:embervault/data/db/database_provider.dart';
import 'package:embervault/features/adversaries/data/adversary_providers.dart';
import 'package:embervault/features/adversaries/domain/adversary.dart';
import 'package:embervault/features/campaigns/data/campaign_repository_drift.dart';
import 'package:embervault/features/encounter_board/data/encounter_board_repository_drift.dart';
import 'package:embervault/features/encounter_board/data/encounter_board_providers.dart';
import 'package:embervault/features/encounter_board/domain/encounter_board.dart';
import 'package:embervault/features/encounter_board/domain/encounter_board_repository.dart';
import 'package:embervault/features/encounter_board/domain/battle_points.dart';
import 'package:embervault/features/encounter_board/presentation/encounter_builder_screen.dart';
import 'package:embervault/features/environments/data/environment_providers.dart';
import 'package:embervault/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late db.AppDatabase database;
  late EncounterBoardRepositoryDrift repository;
  late String campaignId;
  late db.Adversary source;
  late Adversary adversary;

  setUp(() async {
    database = db.AppDatabase(NativeDatabase.memory());
    repository = EncounterBoardRepositoryDrift(database);
    campaignId = (await CampaignRepositoryDrift(database).create(name: 'Test')).id;
    source = await database.into(database.adversaries).insertReturning(
      db.AdversariesCompanion.insert(name: 'Wolf', role: const Value('Standard')));
    adversary = Adversary(id: source.id, campaignId: null, name: 'Wolf',
      tier: source.tier, role: 'Standard', description: 'A watchful wolf',
      motivesAndTactics: '', difficulty: 10, thresholds: '', hpMax: 3,
      stressMax: 2, attackModifier: '+1', attackName: 'Bite', attackRange: 'Melee',
      damage: '1d6', experience: '', feats: const [],
      source: AdversarySource.builtin, isFavorite: false);
  });
  tearDown(() => database.close());

  Future<String> save({int quantity = 1}) async => (await repository.saveDraft(
    campaignId: campaignId, payload: BattlePlan(name: 'Forest watch', lines: [
      BattleLine(id: 'wolves', adversaryId: source.id, role: BattleRole.standard,
        tier: source.tier, quantity: quantity, displayName: 'Wolf',
        sourceRole: 'Standard', sourceBook: source.sourceBook),
    ]).toJson(),
  )).id;

  Future<GoRouter> show(WidgetTester tester, String? draftId, {Size size = const Size(1250, 1700), EncounterBoardRepository? repositoryOverride}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final router = GoRouter(initialLocation: '/home', routes: [
      GoRoute(path: '/home', builder: (_, _) => const Scaffold(body: Text('Home destination'))),
      GoRoute(path: '/builder', builder: (_, state) => EncounterBuilderScreen(
        key: ValueKey((campaignId, state.uri.queryParameters['draft'])),
        campaignId: campaignId, draftId: state.uri.queryParameters['draft'])),
      GoRoute(path: '/campaigns/:campaign/encounters/:encounter/board', builder: (_, _) => const Scaffold(body: Text('Board destination'))),
    ]);
    await tester.pumpWidget(ProviderScope(overrides: [
      appDatabaseProvider.overrideWithValue(database),
      if (repositoryOverride != null) encounterBoardRepositoryProvider.overrideWithValue(repositoryOverride),
      adversaryLibraryProvider(campaignId).overrideWith((_) => Stream.value([adversary])),
      builderSourceCatalogProvider(campaignId).overrideWith((_) => Stream.value([adversary])),
      environmentLibraryProvider(campaignId).overrideWith((_) => Stream.value([])),
    ], child: MaterialApp.router(routerConfig: router,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'))));
    await tester.pumpAndSettle();
    unawaited(router.push('/builder${draftId == null ? '' : '?draft=$draftId'}'));
    if (repositoryOverride == null) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
    }
    return router;
  }

  Future<void> clean(WidgetTester tester, GoRouter router) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 500));
    router.dispose();
  }

  testWidgets('resumes a draft and saves quantity edits before disposal', (tester) async {
    final id = await save();
    final router = await show(tester, id);
    expect(find.text('Forest watch'), findsOneWidget);
    final quantity = find.widgetWithText(TextFormField, 'Quantity');
    await tester.ensureVisible(quantity);
    await tester.enterText(quantity, '3');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.runAsync(() async { await Future<void>.delayed(const Duration(milliseconds: 30)); });
    await tester.pumpAndSettle();
    expect(BattlePlan.fromJson((await repository.getDraft(id))!.payload).lines.single.quantity, 3);
    await tester.enterText(quantity, '0');
    await tester.pump();
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Create encounter board')).onPressed, isNull);
    expect(BattlePlan.fromJson((await repository.getDraft(id))!.payload).lines.single.quantity, 3);
    await clean(tester, router);
  });

  testWidgets('over-budget confirmation cancels cleanly and creates one board on acceptance', (tester) async {
    final id = await save(quantity: 20);
    final router = await show(tester, id);
    await tester.tap(find.text('Create encounter board'));
    await tester.pumpAndSettle();
    expect(find.text('Create above budget?'), findsOneWidget);
    expect(await database.select(database.encounters).get(), isEmpty);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(await database.select(database.encounters).get(), isEmpty);
    await tester.tap(find.text('Create encounter board'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create above budget'));
    await tester.pumpAndSettle();
    expect(find.text('Board destination'), findsOneWidget);
    expect((await database.select(database.encounters).get()).length, 1);
    expect((await database.select(database.encounterAdversaries).get()).length, 20);
    expect((await repository.getDraft(id))!.committedEncounterId, isNotNull);
    await clean(tester, router);
  });

  testWidgets('phone layout keeps summary and catalog readable', (tester) async {
    final router = await show(tester, null, size: const Size(390, 844));
    expect(find.text('Adversary catalog'), findsWidgets);
    await tester.enterText(find.widgetWithText(TextField, 'Search names and descriptions'), 'missing');
    await tester.pumpAndSettle();
    expect(find.text('No matching adversaries'), findsOneWidget);
    expect(find.text('Create encounter board'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await clean(tester, router);
  });

  testWidgets('Back while a resumed draft is loading never overwrites it', (tester) async {
    final id = await save(quantity: 5);
    final delayed = _DelayedDraftRepository(repository);
    final router = await show(tester, id, repositoryOverride: delayed);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Home destination'), findsOneWidget);
    expect(BattlePlan.fromJson((await repository.getDraft(id))!.payload).lines.single.quantity, 5);
    delayed.ready.complete();
    await tester.pumpAndSettle();
    await clean(tester, router);
  });

  testWidgets('switching keyed draft routes reloads and saves the selected draft', (tester) async {
    final first = await save(quantity: 2);
    final second = await save(quantity: 7);
    final router = await show(tester, first);
    router.go('/builder?draft=$second');
    await tester.pumpAndSettle();
    final quantity = find.widgetWithText(TextFormField, 'Quantity');
    await tester.ensureVisible(quantity);
    await tester.enterText(quantity, '8');
    // Remove the screen before its debounce fires to exercise the dispose flush.
    await clean(tester, router);
    expect(BattlePlan.fromJson((await repository.getDraft(first))!.payload).lines.single.quantity, 2);
    expect(BattlePlan.fromJson((await repository.getDraft(second))!.payload).lines.single.quantity, 8);
  });
}

class _DelayedDraftRepository implements EncounterBoardRepository {
  _DelayedDraftRepository(this.delegate);
  final EncounterBoardRepository delegate;
  final ready = Completer<void>();
  @override
  Future<EncounterBudgetDraft?> getDraft(String id) async {
    await ready.future;
    return delegate.getDraft(id);
  }
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnsupportedError('${invocation.memberName}');
}
