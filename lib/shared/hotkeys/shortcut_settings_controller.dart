import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/core_providers.dart';
import 'app_shortcut_id.dart';
import 'shortcut_codec.dart';

part 'shortcut_settings_controller.g.dart';

const _settingsKey = 'shortcuts.v1';

/// Resolved (default, overridden by the user, or reset) keybinding for every
/// [AppShortcutId] — the single source of truth [AppShortcuts] renders as a
/// `Shortcuts` map, and the Settings > Shortcuts screen edits.
@riverpod
class ShortcutSettingsController extends _$ShortcutSettingsController {
  @override
  Map<AppShortcutId, SingleActivator> build() {
    final stored = ref
        .watch(localSettingsStoreProvider)
        .get<Map<String, dynamic>>(_settingsKey);
    return {
      for (final id in AppShortcutId.values) id: _resolve(id, stored?[id.name]),
    };
  }

  SingleActivator _resolve(AppShortcutId id, dynamic stored) {
    if (stored is Map<String, dynamic>) {
      final decoded = decodeActivator(stored);
      if (decoded != null) return decoded;
    }
    return defaultActivatorFor(id);
  }

  /// Returns `false` without saving if [activator] is already bound to a
  /// different shortcut — two actions can't share one keybinding.
  Future<bool> rebind(AppShortcutId id, SingleActivator activator) async {
    for (final entry in state.entries) {
      if (entry.key != id && activatorsMatch(entry.value, activator)) {
        return false;
      }
    }
    final settings = ref.read(localSettingsStoreProvider);
    final raw = Map<String, dynamic>.from(
      settings.get<Map<String, dynamic>>(_settingsKey) ?? const {},
    );
    raw[id.name] = encodeActivator(activator);
    await settings.set(_settingsKey, raw);
    state = {...state, id: activator};
    return true;
  }

  Future<void> resetToDefault(AppShortcutId id) async {
    final settings = ref.read(localSettingsStoreProvider);
    final raw = Map<String, dynamic>.from(
      settings.get<Map<String, dynamic>>(_settingsKey) ?? const {},
    );
    raw.remove(id.name);
    await settings.set(_settingsKey, raw);
    state = {...state, id: defaultActivatorFor(id)};
  }
}
