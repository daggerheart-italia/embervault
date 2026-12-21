// Run: flutter run --profile -d windows -t tool/encounter_board_profile.dart
// Measures engine FrameTiming on the Encounter Board (warm, desktop window).
// Not a physical mobile GPU measurement.
import 'dart:convert';
import 'dart:developer' show Timeline;
import 'dart:io';
import 'dart:ui' show FramePhase;

import 'package:embervault/app/app.dart';
import 'package:embervault/app/router/app_router.dart';
import 'package:embervault/core/core_providers.dart';
import 'package:embervault/features/adversaries/data/adversary_providers.dart';
import 'package:embervault/features/encounter_board/data/encounter_board_service.dart';
import 'package:embervault/features/encounter_board/domain/encounter_board.dart';
import 'package:embervault/features/encounters/data/encounter_providers.dart';
import 'package:embervault/features/story_canvas/data/canvas_providers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:window_manager/window_manager.dart';

import 'redesign_fixture.dart';

// PLAN=true: the release-plan fixture (100 instances, 20 expanded, 500 mixed
// nodes) with three 10 s phases (pan, zoom, mixed) instead of single gestures.
const _plan = bool.fromEnvironment('PLAN');
// PLAN_EXTRA: none | sticky | group | mixed (default) kind of the 400 extra nodes.
const _extra = String.fromEnvironment('PLAN_EXTRA', defaultValue: 'mixed');
// PHASE=mixed runs only the mixed phase (faster A/B runs).
const _phase = String.fromEnvironment('PHASE');
const _only = String.fromEnvironment('SIZES');
final _sizes = _plan
    ? [100]
    : _only.isEmpty
    ? [8, 24, 48]
    : [for (final v in _only.split(',')) int.parse(v)];
const _frame = Duration(milliseconds: 16);

Future<void> main() async {
  if (!kProfileMode) {
    throw StateError('Use --profile to measure engine frames.');
  }
  WidgetsFlutterBinding.ensureInitialized();
  final fixture = await RedesignFixture.create();
  final c = fixture.container;
  await c.read(appWindowManagerProvider).init();
  runApp(UncontrolledProviderScope(container: c, child: const EmbervaultApp()));
  await WidgetsBinding.instance.endOfFrame;
  WindowManager.instance.getCurrent()!.setSize(
    const Size(1280, 900).toNative(),
    false,
  );
  final router = c.read(appRouterProvider);
  final campaign = fixture.campaignId;
  final adversary = await c
      .read(adversaryRepositoryProvider)
      .createHomebrew(
        campaignId: campaign,
        name: 'Bench raider',
        role: 'Standard',
        tier: 1,
        difficulty: 12,
        hpMax: 6,
        stressMax: 3,
        description: 'Benchmark adversary.',
      );

  final view = WidgetsBinding.instance.platformDispatcher.views.first;
  final center = (view.physicalSize / view.devicePixelRatio).center(
    Offset.zero,
  );
  final gesture = GestureBinding.instance;
  const device = 77;
  void send(PointerEvent e) => gesture.handlePointerEvent(e);
  Future<void> pan([Offset step = const Offset(-4, -2), int steps = 90]) async {
    send(
      PointerAddedEvent(
        viewId: view.viewId,
        device: device,
        kind: PointerDeviceKind.mouse,
        position: center,
      ),
    );
    send(
      PointerDownEvent(
        viewId: view.viewId,
        device: device,
        kind: PointerDeviceKind.mouse,
        buttons: kPrimaryButton,
        position: center,
      ),
    );
    for (var i = 1; i <= steps; i++) {
      send(
        PointerMoveEvent(
          viewId: view.viewId,
          device: device,
          kind: PointerDeviceKind.mouse,
          buttons: kPrimaryButton,
          position: center + step * i.toDouble(),
          delta: step,
        ),
      );
      await Future<void>.delayed(_frame);
    }
    send(
      PointerUpEvent(
        viewId: view.viewId,
        device: device,
        kind: PointerDeviceKind.mouse,
        position: center + step * steps.toDouble(),
      ),
    );
  }

  Future<void> zoom(double dy, [int steps = 30]) async {
    for (var i = 0; i < steps; i++) {
      send(
        PointerScrollEvent(
          viewId: view.viewId,
          device: device,
          kind: PointerDeviceKind.mouse,
          position: center,
          scrollDelta: Offset(0, dy),
        ),
      );
      await Future<void>.delayed(_frame);
    }
  }

  Future<void> loopFor(Duration d, Future<void> Function() step) async {
    final end = DateTime.now().add(d);
    while (DateTime.now().isBefore(end)) {
      await step();
    }
  }

  final collected = <FrameTiming>[];
  void record(List<FrameTiming> v) => collected.addAll(v);
  final results = <String, Object>{};

  for (final n in _sizes) {
    final encounter = await c
        .read(encounterRepositoryProvider)
        .create(campaignId: campaign, name: 'Bench $n');
    for (var i = 0; i < n; i++) {
      await c
          .read(encounterRepositoryProvider)
          .addAdversary(encounter.id, adversary.id);
    }
    if (_plan) {
      // Open once to place the 100 instances, then collapse all but 20 and
      // add 400 sticky/group nodes around them (500 nodes in total).
      await c.read(encounterBoardServiceProvider).open(campaign, encounter.id);
      final canvas = c.read(canvasRepositoryProvider);
      final boardId = encounterBoardId(encounter.id);
      final placed = await canvas.watchForBoard(boardId).first;
      for (final (i, node) in placed.indexed) {
        if (i >= 20) await canvas.updatePresentation(node.id, collapsed: true);
      }
      for (var i = 0; i < (_extra == 'none' ? 0 : 400); i++) {
        final x = 1400.0 + (i % 20) * 260;
        final y = 60.0 + (i ~/ 20) * 220;
        if (_extra == 'group' || (_extra == 'mixed' && i % 8 == 0)) {
          await canvas.addGroupNode(
            campaignId: campaign,
            boardId: boardId,
            x: x,
            y: y,
            title: 'Group $i',
          );
        } else {
          await canvas.addStickyNode(
            campaignId: campaign,
            boardId: boardId,
            x: x,
            y: y,
          );
        }
      }
      final total = (await canvas.watchForBoard(boardId).first).length;
      final expected = _extra == 'none' ? 100 : 500;
      if (total != expected) {
        throw StateError('Fixture has $total nodes, expected $expected.');
      }
    }
    final path = '/campaigns/$campaign/encounters/${encounter.id}/board';
    router.go(
      '/campaigns/$campaign',
    ); // warm-up open, then measure a second open
    await Future<void>.delayed(const Duration(milliseconds: 400));
    router.go(path);
    await Future<void>.delayed(const Duration(seconds: 2));
    router.go('/campaigns/$campaign');
    await Future<void>.delayed(const Duration(milliseconds: 400));

    final windows = <String, (int, int)>{};
    Future<void> measure(String label, Future<void> Function() action) async {
      final start = Timeline.now;
      await action();
      await Future<void>.delayed(const Duration(milliseconds: 800));
      windows[label] = (start, Timeline.now);
    }

    collected.clear();
    SchedulerBinding.instance.addTimingsCallback(record);
    await measure('open', () async => router.go(path));
    if (_plan) {
      const ten = Duration(seconds: 10);
      if (_phase.isEmpty) {
        await measure(
          'pan10s',
          () => loopFor(ten, () async {
            await pan(const Offset(0, 12), 120);
            await pan(const Offset(0, -12), 120);
          }),
        );
        await measure(
          'zoom10s',
          () => loopFor(ten, () async {
            await zoom(-40, 20);
            await zoom(40, 20);
          }),
        );
      }
      await measure(
        'mixed10s',
        () => loopFor(ten, () async {
          await pan(const Offset(0, 12), 60);
          await zoom(40, 15);
          await pan(const Offset(-12, 0), 60);
          await zoom(-40, 15);
        }),
      );
    } else {
      await measure('pan', pan);
      await measure('zoomIn', () => zoom(-40));
      await measure('zoomOut', () => zoom(40));
    }
    await Future<void>.delayed(const Duration(seconds: 2)); // flush batching
    SchedulerBinding.instance.removeTimingsCallback(record);

    final perSize = <String, Object>{};
    for (final e in windows.entries) {
      final f = collected.where((t) {
        final b = t.timestampInMicroseconds(FramePhase.buildStart);
        return b >= e.value.$1 && b < e.value.$2;
      }).toList();
      double pct(double q) {
        if (f.isEmpty) return -1;
        final s = f.map((t) => t.totalSpan.inMicroseconds / 1000).toList()
          ..sort();
        return s[((s.length - 1) * q).round()];
      }

      double part(Duration Function(FrameTiming) d) {
        if (f.isEmpty) return -1;
        final s = f.map((t) => d(t).inMicroseconds / 1000).toList()..sort();
        return s[((s.length - 1) * .95).round()];
      }

      perSize[e.key] = {
        'buildP95Ms': part((t) => t.buildDuration),
        'rasterP95Ms': part((t) => t.rasterDuration),
        'frames': f.length,
        'p50Ms': pct(.5),
        'p95Ms': pct(.95),
        'p99Ms': pct(.99),
        'worstMs': pct(1),
        'over16ms': f.where((t) => t.totalSpan.inMicroseconds > 16000).length,
      };
    }
    results['$n instances'] = perSize;
    router.go('/campaigns/$campaign');
    await Future<void>.delayed(const Duration(milliseconds: 400));
  }

  final file = File(
    'build/redesign/profile-encounter-board${_plan ? '-plan-$_extra' : ''}.json',
  );
  await file.parent.create(recursive: true);
  await file.writeAsString(
    const JsonEncoder.withIndent('  ').convert({
      'mode': 'profile',
      'platform': Platform.operatingSystem,
      'note':
          'Engine FrameTiming (build+raster span), warm route, desktop window 1280x900, synthetic mouse input.',
      'results': results,
    }),
  );
  stdout.writeln('Frame timings: ${file.absolute.path}');
  exit(0);
}
