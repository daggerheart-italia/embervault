import 'package:flutter/painting.dart';

/// Preset windowed sizes offered in Settings > Window. `custom` has no fixed
/// size — it just means "whatever the user last resized the window to".
enum WindowSizePreset {
  compact(Size(1100, 700)),
  medium(Size(1440, 900)),
  large(Size(1920, 1080)),
  ultrawide(Size(1920, 800)),
  custom(null);

  const WindowSizePreset(this.size);

  final Size? size;
}

enum WindowStartupMode { fullscreen, maximized, windowed }
