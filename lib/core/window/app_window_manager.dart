import 'dart:io';

import 'package:flutter/painting.dart';
import 'package:window_manager/window_manager.dart';

import '../storage/settings_store.dart';
import 'window_size_preset.dart';

/// Thin wrapper around `window_manager`, scoped to the desktop platforms it
/// actually supports (Windows/macOS/Linux). Owns startup mode, size presets
/// and persistence of the last known bounds/mode across launches.
class AppWindowManager with WindowListener {
  AppWindowManager(this._settings);

  static bool get isSupported =>
      Platform.isWindows || Platform.isMacOS || Platform.isLinux;

  static const _kBoundsKey = 'window.bounds'; // [x, y, w, h]
  static const _kStartupModeKey = 'window.startupMode';
  static const _kPresetKey = 'window.preset';

  final SettingsStore _settings;

  Future<void> init() async {
    if (!isSupported) return;

    await windowManager.ensureInitialized();
    windowManager.addListener(this);

    final startupMode = _readStartupMode();
    final savedBounds = _readSavedBounds();

    final options = WindowOptions(
      size: savedBounds?.size ?? WindowSizePreset.medium.size,
      center: savedBounds == null,
      backgroundColor: const Color(0x00000000),
      titleBarStyle: TitleBarStyle.normal,
    );

    await windowManager.waitUntilReadyToShow(options, () async {
      if (savedBounds != null) {
        await windowManager.setBounds(savedBounds);
      }
      switch (startupMode) {
        case WindowStartupMode.fullscreen:
          await windowManager.setFullScreen(true);
        case WindowStartupMode.maximized:
          await windowManager.maximize();
        case WindowStartupMode.windowed:
          break;
      }
      await windowManager.show();
      await windowManager.focus();
    });
  }

  Future<void> toggleFullscreen() async {
    if (!isSupported) return;
    final isFullscreen = await windowManager.isFullScreen();
    await windowManager.setFullScreen(!isFullscreen);
    await _settings.set(
      _kStartupModeKey,
      (!isFullscreen
              ? WindowStartupMode.fullscreen
              : WindowStartupMode.windowed)
          .name,
    );
  }

  Future<void> applyPreset(WindowSizePreset preset) async {
    if (!isSupported) return;
    if (await windowManager.isFullScreen()) {
      await windowManager.setFullScreen(false);
    }
    if (await windowManager.isMaximized()) {
      await windowManager.unmaximize();
    }
    await _settings.set(_kPresetKey, preset.name);
    if (preset.size != null) {
      await windowManager.setSize(preset.size!);
      await windowManager.center();
    }
  }

  Future<void> maximize() async {
    if (!isSupported) return;
    await windowManager.maximize();
    await _settings.set(_kStartupModeKey, WindowStartupMode.maximized.name);
  }

  WindowStartupMode _readStartupMode() {
    final raw = _settings.get<String>(_kStartupModeKey);
    return WindowStartupMode.values.firstWhere(
      (mode) => mode.name == raw,
      orElse: () => WindowStartupMode.windowed,
    );
  }

  Rect? _readSavedBounds() {
    final raw = _settings.get<List<dynamic>>(_kBoundsKey);
    if (raw == null || raw.length != 4) return null;
    return Rect.fromLTWH(
      (raw[0] as num).toDouble(),
      (raw[1] as num).toDouble(),
      (raw[2] as num).toDouble(),
      (raw[3] as num).toDouble(),
    );
  }

  @override
  void onWindowResize() => _saveBounds();

  @override
  void onWindowMove() => _saveBounds();

  Future<void> _saveBounds() async {
    final bounds = await windowManager.getBounds();
    await _settings.set(_kBoundsKey, [
      bounds.left,
      bounds.top,
      bounds.width,
      bounds.height,
    ]);
  }

  void dispose() {
    if (!isSupported) return;
    windowManager.removeListener(this);
  }
}
