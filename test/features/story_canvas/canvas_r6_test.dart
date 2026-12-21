import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:embervault/data/db/app_database.dart';
import 'package:embervault/data/db/database_provider.dart';
import 'package:embervault/features/campaigns/data/campaign_repository_drift.dart';
import 'package:embervault/features/story_canvas/data/canvas_repository_drift.dart';
import 'package:embervault/features/story_canvas/domain/canvas_history.dart';
import 'package:embervault/features/story_canvas/domain/canvas_node.dart';
import 'package:embervault/features/story_canvas/presentation/story_canvas_screen.dart';
import 'package:embervault/l10n/app_localization_delegates.dart';
import 'package:embervault/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

void main() {
  group('CanvasHistory', () {
    test('undo and redo replay commands in order', () async {
      final log = <String>[];
      final h = CanvasHistory();
      h.push(
        CanvasCommand(
          undo: () async => log.add('u1'),
          redo: () async => log.add('r1'),
        ),
      );
      h.push(
        CanvasCommand(
          undo: () async => log.add('u2'),
          redo: () async => log.add('r2'),
        ),
      );
      await h.undo();
      await h.undo();
      await h.redo();
      expect(log, ['u2', 'u1', 'r1']);
      expect((h.canUndo, h.canRedo), (true, true));
    });

    test('a new command clears redo; the stack is bounded', () async {
      final h = CanvasHistory(limit: 2);
      CanvasCommand c() => CanvasCommand(undo: () async {}, redo: () async {});
      h.push(c());
      await h.undo();
      expect(h.canRedo, isTrue);
      h.push(c());
      expect(h.canRedo, isFalse);
      h.push(c());
      h.push(c());
      var undone = 0;
      while (h.canUndo) {
        await h.undo();
        undone++;
      }
      expect(undone, 2);
    });

    test('a failing command stays on the stack', () async {
      final h = CanvasHistory();
      h.push(
        CanvasCommand(
          undo: () async => throw StateError('x'),
          redo: () async {},
        ),
      );
      await expectLater(h.undo(), throwsStateError);
      expect(h.canUndo, isTrue);
    });
  });

  group('repository', () {
    late AppDatabase db;
    late CanvasRepositoryDrift repo;
    late String campaignId;
    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      repo = CanvasRepositoryDrift(db);
      campaignId = (await CampaignRepositoryDrift(db).create(name: 'C')).id;
    });
    tearDown(() => db.close());

    test('remove then restore brings the node back unchanged', () async {
      final g = await repo.addGroupNode(
        campaignId: campaignId,
        x: 10,
        y: 20,
        title: 'Atto I',
      );
      await repo.updateSize(g.id, 500, 300);
      final saved = (await repo.watchAllForCampaign(campaignId).first).single;
      await repo.removeNode(g.id);
      expect(await repo.watchAllForCampaign(campaignId).first, isEmpty);
      await repo.restore(saved);
      final back = (await repo.watchAllForCampaign(campaignId).first).single;
      expect(
        (back.id, back.kind, back.title, back.width, back.height, back.x),
        (g.id, CanvasNodeKind.group, 'Atto I', 500.0, 300.0, 10.0),
      );
    });

    test('moveMany moves every node in one transaction', () async {
      final a = await repo.addStickyNode(campaignId: campaignId, x: 0, y: 0);
      final b = await repo.addStickyNode(campaignId: campaignId, x: 1, y: 1);
      await repo.moveMany({a.id: const Offset(5, 6), b.id: const Offset(7, 8)});
      final nodes = await repo.watchAllForCampaign(campaignId).first;
      expect(
        {for (final n in nodes) n.id: (n.x, n.y)},
        {a.id: (5.0, 6.0), b.id: (7.0, 8.0)},
      );
    });
  });

  test('v11 to v12 keeps canvas nodes and derives their kind', () async {
    final folder = await Directory.systemTemp.createTemp('embervault-v11-v12-');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/legacy.sqlite');
    final raw = sqlite.sqlite3.open(file.path);
    final snapshot =
        jsonDecode(
              File('drift_schemas/drift_schema_v11.json').readAsStringSync(),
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
      "INSERT INTO campaigns(id,name,created_at,updated_at) VALUES('c1','L',1,1)",
    );
    raw.execute(
      "INSERT INTO canvas_nodes(id,campaign_id,entity_type,entity_id,x,y) VALUES('n1','c1','npc','e1',1,2)",
    );
    raw.execute(
      "INSERT INTO canvas_nodes(id,campaign_id,sticky_text,x,y) VALUES('n2','c1','hi',3,4)",
    );
    raw.execute('PRAGMA user_version=11');
    raw.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final nodes = {
      for (final n in await db.select(db.canvasNodes).get()) n.id: n,
    };
    expect(nodes['n1']!.kind, 'entity');
    expect(nodes['n2']!.kind, 'sticky');
    expect(nodes['n2']!.width, 160);
    expect(await db.select(db.timelineTracks).get(), isEmpty);
  });

  testWidgets('with 500 nodes only the ones near the viewport are built', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    late String campaignId;
    await tester.runAsync(() async {
      campaignId = (await CampaignRepositoryDrift(db).create(name: 'C')).id;
      final repo = CanvasRepositoryDrift(db);
      for (var i = 0; i < 500; i++) {
        await repo.addStickyNode(
          campaignId: campaignId,
          x: (i % 25) * 200.0,
          y: (i ~/ 25) * 160.0,
        );
      }
    });
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
    });
    await tester.binding.setSurfaceSize(const Size(1000, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          localizationsDelegates: appLocalizationDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: StoryCanvasScreen(campaignId: campaignId),
        ),
      ),
    );
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      if (find.byType(TextFormField).evaluate().isNotEmpty) break;
    }
    final built = find.byType(TextFormField).evaluate().length;
    expect(built, greaterThan(0));
    expect(built, lessThan(150)); // viewport + margin, not all 500
  });

  testWidgets('zoomed out, sticky notes drop their text fields', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    late String campaignId;
    await tester.runAsync(() async {
      campaignId = (await CampaignRepositoryDrift(db).create(name: 'C')).id;
      final repo = CanvasRepositoryDrift(db);
      final note = await repo.addStickyNode(
        campaignId: campaignId,
        x: 40,
        y: 40,
      );
      await repo.updateStickyText(note.id, 'hello');
    });
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
    });
    await tester.binding.setSurfaceSize(const Size(1000, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          localizationsDelegates: appLocalizationDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: StoryCanvasScreen(campaignId: campaignId),
        ),
      ),
    );
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      if (find.byType(TextFormField).evaluate().isNotEmpty) break;
    }
    final controller = tester
        .widget<InteractiveViewer>(find.byType(InteractiveViewer))
        .transformationController!;
    expect(find.byType(TextFormField), findsOneWidget);

    controller.value = Matrix4.diagonal3Values(0.3, 0.3, 1);
    await tester.pump();
    expect(find.byType(TextFormField), findsNothing);
    expect(find.text('hello'), findsOneWidget);

    controller.value = Matrix4.identity();
    await tester.pump();
    expect(find.byType(TextFormField), findsOneWidget);
  });
}
