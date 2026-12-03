import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'shortcut_codec.dart';

/// Every globally customizable keyboard shortcut in the app. Deliberately
/// limited to actions that make sense with no screen-specific context (open
/// the command palette, toggle fullscreen) — a shortcut like "new note"
/// would need to know which campaign/screen is active, which is out of
/// scope for this first cut of hotkey customization. See ARCHITECTURE.md.
enum AppShortcutId { commandPalette, toggleFullscreen }

/// Keyboard shortcuts only exist on desktop; Android/iOS have no hardware
/// keyboard assumption, so their UI hides every shortcut hint.
bool get shortcutsSupported =>
    Platform.isWindows || Platform.isMacOS || Platform.isLinux;

/// Appends the live platform label of [id]'s default binding to [label] on
/// desktop (e.g. "Command palette (Ctrl+K)"), returns it unchanged on mobile.
String withShortcutHint(String label, AppShortcutId id) => shortcutsSupported
    ? '$label (${describeActivator(defaultActivatorFor(id))})'
    : label;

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
