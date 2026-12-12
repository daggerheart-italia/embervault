import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/core_providers.dart';

/// Campaign tools that can be switched off from the dashboard (ADR-017).
/// Hiding a module only removes its dashboard card: routes and data stay, so
/// nothing is lost and deep links keep working.
enum ToolModule { graph, canvas, timeline, maps, playerView }

/// The set of modules the user has switched off. Default: none, so every
/// existing user keeps seeing everything.
final disabledToolsProvider = NotifierProvider<DisabledTools, Set<ToolModule>>(
  DisabledTools.new,
);

class DisabledTools extends Notifier<Set<ToolModule>> {
  static const key = 'tools.disabled';

  @override
  Set<ToolModule> build() {
    final raw = ref.watch(localSettingsStoreProvider).get<List<dynamic>>(key);
    final names = raw?.whereType<String>().toSet() ?? const <String>{};
    return {
      for (final m in ToolModule.values)
        if (names.contains(m.name)) m,
    };
  }

  Future<void> setEnabled(ToolModule module, bool enabled) async {
    final next = {...state};
    enabled ? next.remove(module) : next.add(module);
    await ref.read(localSettingsStoreProvider).set(key, [
      for (final m in next) m.name,
    ]);
    state = next;
  }
}

const onboardingSeenKey = 'onboarding.seen';
