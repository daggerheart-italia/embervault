import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Every globally customizable keyboard shortcut in the app. Deliberately
/// limited to actions that make sense with no screen-specific context (open
/// the command palette, toggle fullscreen) — a shortcut like "new note"
/// would need to know which campaign/screen is active, which is out of
/// scope for this first cut of hotkey customization. See ARCHITECTURE.md.
enum AppShortcutId { commandPalette, toggleFullscreen }

SingleActivator defaultActivatorFor(AppShortcutId id) => switch (id) {
  AppShortcutId.commandPalette => SingleActivator(
    LogicalKeyboardKey.keyK,
    control: !Platform.isMacOS,
    meta: Platform.isMacOS,
  ),
  AppShortcutId.toggleFullscreen => const SingleActivator(
    LogicalKeyboardKey.f11,
  ),
};
