import 'dart:ffi';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:window_manager/window_manager.dart';

import '../storage/settings_store.dart';
import 'window_size_preset.dart';

/// Thin wrapper around `window_manager`, scoped to the desktop platforms it
/// actually supports (Windows/macOS/Linux). Owns startup mode, size presets
/// and persistence of the last known bounds/mode across launches.
class AppWindowManager {
  AppWindowManager(this._settings);

  static bool get isSupported =>
      Platform.isWindows || Platform.isMacOS || Platform.isLinux;

  static const _kBoundsKey = 'window.bounds'; // [x, y, w, h]
  static const _kStartupModeKey = 'window.startupMode';
  static const _kPresetKey = 'window.preset';

  final SettingsStore _settings;
  Window? _window;
  ListenerId? _listenerId;

  Future<void> init() async {
    if (!isSupported) return;

    final Window? window;
    if (Platform.isWindows) {
      // The runner window is still hidden, so getCurrent() may return null.
      final handle = await const MethodChannel(
        'embervault/window',
      ).invokeMethod<int>('getNativeHandle');
      if (handle == null || handle == 0) {
        throw StateError('The Flutter runner did not provide a window handle.');
      }
      window = Window.createWithNativeWindow(Pointer<Void>.fromAddress(handle));
    } else {
      window = WindowManager.instance.getCurrent();
    }
    if (window == null) {
      throw StateError('The application window is unavailable.');
    }
    _window = window;

    final startupMode = _readStartupMode();
    final savedBounds = _readSavedBounds();

    window.backgroundColor = const Color(0x00000000).toNative();
    window.titleBarStyle = TitleBarStyle.normal;
    if (savedBounds != null) {
      window.bounds = savedBounds.toNative();
    } else {
      window.setSize(WindowSizePreset.medium.size!.toNative(), false);
      window.center();
    }
    switch (startupMode) {
      case WindowStartupMode.fullscreen:
        window.isFullScreen = true;
      case WindowStartupMode.maximized:
        window.maximize();
      case WindowStartupMode.windowed:
        break;
    }
    _listenerId = window.addListener((event) async {
      if (event is WindowResizedEvent || event is WindowMovedEvent) {
        await _saveBounds();
      }
    });
    window.show();
    window.focus();
  }

  Future<void> toggleFullscreen() async {
    final window = _window;
    if (window == null) return;
    final isFullscreen = window.isFullScreen;
    window.isFullScreen = !isFullscreen;
    await _settings.set(
      _kStartupModeKey,
      (!isFullscreen
              ? WindowStartupMode.fullscreen
              : WindowStartupMode.windowed)
          .name,
    );
  }

  Future<void> applyPreset(WindowSizePreset preset) async {
    final window = _window;
    if (window == null) return;
    if (window.isFullScreen) {
      window.isFullScreen = false;
    }
    if (window.isMaximized) {
      window.unmaximize();
    }
    await _settings.set(_kPresetKey, preset.name);
    if (preset.size != null) {
      window.setSize(preset.size!.toNative(), false);
      window.center();
    }
  }

  Future<void> maximize() async {
    final window = _window;
    if (window == null) return;
    window.maximize();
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

  Future<void> _saveBounds() async {
    final window = _window;
    if (window == null) return;
    final bounds = window.bounds.toRect();
    await _settings.set(_kBoundsKey, [
      bounds.left,
      bounds.top,
      bounds.width,
      bounds.height,
    ]);
  }

  void dispose() {
    final listenerId = _listenerId;
    if (listenerId != null) _window?.removeListener(listenerId);
    _listenerId = null;
    _window = null;
  }
}
