import 'package:embervault/core/core_providers.dart';
import 'package:embervault/shared/hotkeys/app_shortcut_id.dart';
import 'package:embervault/shared/hotkeys/shortcut_codec.dart';
import 'package:embervault/shared/hotkeys/shortcut_settings_controller.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/fake_local_settings_store.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer(
      overrides: [
        localSettingsStoreProvider.overrideWithValue(FakeLocalSettingsStore()),
      ],
    );
  });

  tearDown(() => container.dispose());

  test('defaults to F11 and Ctrl/Cmd+K when nothing is stored', () {
    final bindings = container.read(shortcutSettingsControllerProvider);
    expect(
      activatorsMatch(
        bindings[AppShortcutId.toggleFullscreen]!,
        const SingleActivator(LogicalKeyboardKey.f11),
      ),
      isTrue,
    );
    expect(
      bindings[AppShortcutId.commandPalette]!.trigger,
      LogicalKeyboardKey.keyK,
    );
  });

  test('rebind persists and is reflected in state', () async {
    const newActivator = SingleActivator(
      LogicalKeyboardKey.keyP,
      control: true,
    );

    final ok = await container
        .read(shortcutSettingsControllerProvider.notifier)
        .rebind(AppShortcutId.toggleFullscreen, newActivator);

    expect(ok, isTrue);
    expect(
      activatorsMatch(
        container.read(
          shortcutSettingsControllerProvider,
        )[AppShortcutId.toggleFullscreen]!,
        newActivator,
      ),
      isTrue,
    );
  });

  test(
    'rebind refuses a combination already used by another shortcut',
    () async {
      // Built fresh via defaultActivatorFor (not read back from state) so
      // this is a genuinely separate object — proves the conflict check uses
      // activatorsMatch's structural comparison, not SingleActivator's
      // identity-based default `==`, which would make this pass for the
      // wrong reason if the two activators were reused as the same instance.
      final freshCommandPaletteActivator = defaultActivatorFor(
        AppShortcutId.commandPalette,
      );

      final ok = await container
          .read(shortcutSettingsControllerProvider.notifier)
          .rebind(AppShortcutId.toggleFullscreen, freshCommandPaletteActivator);

      expect(ok, isFalse);
      expect(
        activatorsMatch(
          container.read(
            shortcutSettingsControllerProvider,
          )[AppShortcutId.toggleFullscreen]!,
          const SingleActivator(LogicalKeyboardKey.f11),
        ),
        isTrue,
        reason: 'the conflicting rebind must not have been applied',
      );
    },
  );

  test('resetToDefault restores the original binding', () async {
    final notifier = container.read(
      shortcutSettingsControllerProvider.notifier,
    );
    await notifier.rebind(
      AppShortcutId.toggleFullscreen,
      const SingleActivator(LogicalKeyboardKey.keyP, control: true),
    );

    await notifier.resetToDefault(AppShortcutId.toggleFullscreen);

    expect(
      activatorsMatch(
        container.read(
          shortcutSettingsControllerProvider,
        )[AppShortcutId.toggleFullscreen]!,
        const SingleActivator(LogicalKeyboardKey.f11),
      ),
      isTrue,
    );
  });
}
