import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/core_providers.dart';
import '../../core/navigation/root_navigator_key.dart';
import '../command_palette/command_palette.dart';
import 'app_shortcut_id.dart';
import 'shortcut_settings_controller.dart';

class _ToggleFullscreenIntent extends Intent {
  const _ToggleFullscreenIntent();
}

class _OpenCommandPaletteIntent extends Intent {
  const _OpenCommandPaletteIntent();
}

/// Centralized keyboard shortcut registry, driven by
/// [shortcutSettingsControllerProvider] so every binding here is
/// user-customizable from Settings > Shortcuts. Always add new global
/// hotkeys through this single widget so bindings stay discoverable in one
/// place instead of scattered across screens.
class AppShortcuts extends ConsumerWidget {
  const AppShortcuts({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bindings = ref.watch(shortcutSettingsControllerProvider);

    return Shortcuts(
      shortcuts: {
        bindings[AppShortcutId.commandPalette]!:
            const _OpenCommandPaletteIntent(),
        bindings[AppShortcutId.toggleFullscreen]!:
            const _ToggleFullscreenIntent(),
      },
      child: Actions(
        actions: {
          _ToggleFullscreenIntent: CallbackAction<_ToggleFullscreenIntent>(
            onInvoke: (intent) {
              ref.read(appWindowManagerProvider).toggleFullscreen();
              return null;
            },
          ),
          _OpenCommandPaletteIntent: CallbackAction<_OpenCommandPaletteIntent>(
            onInvoke: (intent) {
              // `context` here is above the router's Navigator (this widget
              // wraps it via MaterialApp.router's `builder`), so a dialog
              // needs the router's own navigator context instead.
              final navigatorContext = rootNavigatorKey.currentContext;
              if (navigatorContext != null) {
                showCommandPalette(navigatorContext);
              }
              return null;
            },
          ),
        },
        child: FocusScope(autofocus: true, child: child),
      ),
    );
  }
}
