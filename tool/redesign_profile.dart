// Run: flutter run --profile -d windows -t tool/redesign_profile.dart
// Add --dart-define=COMPACT_PREVIEW=true for a phone-sized desktop window.
import 'dart:convert';
import 'dart:developer' show Timeline;
import 'dart:io';
import 'dart:ui' show FramePhase;

import 'package:embervault/app/app.dart';
import 'package:embervault/app/router/app_router.dart';
import 'package:embervault/core/core_providers.dart';
import 'package:embervault/features/settings/presentation/appearance_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:window_manager/window_manager.dart';

import 'redesign_fixture.dart';

typedef _MeasurementWindow = ({
  String label,
  int startMicros,
  int endMicros,
  Map<String, Object> viewport,
});

Map<String, Object> _viewportMetrics() {
  final view = WidgetsBinding.instance.platformDispatcher.views.first;
  final logicalSize = view.physicalSize / view.devicePixelRatio;
  return {
    'viewId': view.viewId,
    'devicePixelRatio': view.devicePixelRatio,
    'physicalWidth': view.physicalSize.width,
    'physicalHeight': view.physicalSize.height,
    'logicalWidth': logicalSize.width,
    'logicalHeight': logicalSize.height,
  };
}

Map<String, num> _frameData(FrameTiming timing) => {
  'frameNumber': timing.frameNumber,
  'vsyncStartMicros': timing.timestampInMicroseconds(FramePhase.vsyncStart),
  'buildStartMicros': timing.timestampInMicroseconds(FramePhase.buildStart),
  'buildFinishMicros': timing.timestampInMicroseconds(FramePhase.buildFinish),
  'rasterStartMicros': timing.timestampInMicroseconds(FramePhase.rasterStart),
  'rasterFinishMicros': timing.timestampInMicroseconds(FramePhase.rasterFinish),
  'buildMs': timing.buildDuration.inMicroseconds / 1000,
  'rasterMs': timing.rasterDuration.inMicroseconds / 1000,
  'vsyncOverheadMs': timing.vsyncOverhead.inMicroseconds / 1000,
  'rasterQueueMs':
      (timing.timestampInMicroseconds(FramePhase.rasterStart) -
          timing.timestampInMicroseconds(FramePhase.buildFinish)) /
      1000,
  'totalMs': timing.totalSpan.inMicroseconds / 1000,
};

Future<void> main() async {
  if (!kProfileMode) {
    throw StateError('Use --profile to measure engine frames.');
  }
  WidgetsFlutterBinding.ensureInitialized();
  final fixture = await RedesignFixture.create();
  final manager = fixture.container.read(appWindowManagerProvider);
  await manager.init();
  const compact = bool.fromEnvironment('COMPACT_PREVIEW');
  runApp(
    UncontrolledProviderScope(
      container: fixture.container,
      child: const EmbervaultApp(),
    ),
  );
  await WidgetsBinding.instance.endOfFrame;
  final window = WindowManager.instance.getCurrent()!;
  window.setSize(
    (compact ? const Size(390, 844) : const Size(1280, 900)).toNative(),
    false,
  );
  final router = fixture.container.read(appRouterProvider);

  // Warm font/layout/shader caches; cold startup isn't a route transition.
  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    await fixture.container
        .read(appearanceControllerProvider.notifier)
        .setMode(mode);
    for (final path in fixture.routes.values) {
      router.go(path);
      await Future<void>.delayed(const Duration(milliseconds: 350));
    }
  }
  await Future<void>.delayed(const Duration(seconds: 2));
  final collectedFrames = <FrameTiming>[];
  final windows = <_MeasurementWindow>[];
  final initialViewport = _viewportMetrics();
  void record(List<FrameTiming> values) => collectedFrames.addAll(values);
  Future<void> measure(String label, Future<void> Function() action) async {
    final viewport = _viewportMetrics();
    final startMicros = Timeline.now;
    await action();
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    windows.add((
      label: label,
      startMicros: startMicros,
      endMicros: Timeline.now,
      viewport: viewport,
    ));
  }

  SchedulerBinding.instance.addTimingsCallback(record);
  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    await measure(
      '${mode.name}/theme-switch',
      () => fixture.container
          .read(appearanceControllerProvider.notifier)
          .setMode(mode),
    );
    for (final entry in fixture.routes.entries) {
      await measure('${mode.name}/${entry.key}', () async {
        router.go(entry.value);
      });
    }
  }
  // onReportTimings batches callbacks (documented as about 100 ms in profile
  // mode). Flush after closing the final measurement window, then attribute
  // every frame by its own timestamp rather than the callback arrival time.
  await Future<void>.delayed(const Duration(seconds: 2));
  SchedulerBinding.instance.removeTimingsCallback(record);
  final frames = <String, List<FrameTiming>>{
    for (final window in windows) window.label: [],
  };
  final unassignedFrames = <FrameTiming>[];
  // Timeline.now uses Dart_TimelineGetMicros (Dart SDK developer/timeline.dart).
  // Flutter's engine.h documents a common Dart/FML monotonic clock, and
  // runtime/dart_vm_initializer.cc sets FML to DartTimelineTicksSinceEpoch.
  // Frame buildStart uses this clock; rasterFinishWallTime deliberately does
  // not, so it must not be used for attribution.
  for (final timing in collectedFrames) {
    final buildStart = timing.timestampInMicroseconds(FramePhase.buildStart);
    var assigned = false;
    for (final window in windows) {
      if (buildStart >= window.startMicros && buildStart < window.endMicros) {
        frames[window.label]!.add(timing);
        assigned = true;
        break;
      }
    }
    if (!assigned) {
      unassignedFrames.add(timing);
    }
  }
  double worst(Iterable<Duration> values) => values.fold<double>(
    0,
    (maximum, value) => value.inMicroseconds / 1000 > maximum
        ? value.inMicroseconds / 1000
        : maximum,
  );
  final report = {
    'mode': 'profile',
    'platform': Platform.operatingSystem,
    'formFactor': compact ? 'phone-sized desktop window' : 'desktop',
    'viewportAtStart': initialViewport,
    'viewportAtEnd': _viewportMetrics(),
    'disableAnimations': WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .disableAnimations,
    'note':
        'Engine FrameTiming, warm routes. This is not a physical mobile GPU measurement.',
    'attribution':
        'Frame buildStart falls within a Timeline.now monotonic measurement window; callback arrival time is ignored.',
    'budgetMs': 16,
    'collectedFrames': collectedFrames.length,
    'unassignedFrames': unassignedFrames.length,
    'unassignedFrameData': unassignedFrames.map(_frameData).toList(),
    'routes': {
      for (final window in windows)
        window.label: {
          'startMicros': window.startMicros,
          'endMicros': window.endMicros,
          'viewport': window.viewport,
          'frames': frames[window.label]!.length,
          'worstBuildMs': worst(
            frames[window.label]!.map((t) => t.buildDuration),
          ),
          'worstRasterMs': worst(
            frames[window.label]!.map((t) => t.rasterDuration),
          ),
          'worstVsyncOverheadMs': worst(
            frames[window.label]!.map((t) => t.vsyncOverhead),
          ),
          'worstTotalMs': worst(frames[window.label]!.map((t) => t.totalSpan)),
          'overBudget': frames[window.label]!
              .where((t) => t.totalSpan.inMicroseconds > 16000)
              .length,
          'buildOverBudget': frames[window.label]!
              .where((t) => t.buildDuration.inMicroseconds > 16000)
              .length,
          'rasterOverBudget': frames[window.label]!
              .where((t) => t.rasterDuration.inMicroseconds > 16000)
              .length,
          'stageOverBudget': frames[window.label]!
              .where(
                (t) =>
                    t.buildDuration.inMicroseconds > 16000 ||
                    t.rasterDuration.inMicroseconds > 16000,
              )
              .length,
          'frameData': frames[window.label]!.map(_frameData).toList(),
        },
    },
  };
  final file = File(
    'build/redesign/profile-${compact ? "phone" : "desktop"}.json',
  );
  await file.parent.create(recursive: true);
  await file.writeAsString(const JsonEncoder.withIndent('  ').convert(report));
  stdout.writeln('Frame timings: ${file.absolute.path}');
  runApp(const SizedBox.shrink());
  await WidgetsBinding.instance.endOfFrame;
  manager.dispose();
  await fixture.dispose();
  exit(0);
}
