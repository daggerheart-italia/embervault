// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shortcut_settings_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Resolved (default, overridden by the user, or reset) keybinding for every
/// [AppShortcutId] — the single source of truth [AppShortcuts] renders as a
/// `Shortcuts` map, and the Settings > Shortcuts screen edits.

@ProviderFor(ShortcutSettingsController)
final shortcutSettingsControllerProvider =
    ShortcutSettingsControllerProvider._();

/// Resolved (default, overridden by the user, or reset) keybinding for every
/// [AppShortcutId] — the single source of truth [AppShortcuts] renders as a
/// `Shortcuts` map, and the Settings > Shortcuts screen edits.
final class ShortcutSettingsControllerProvider
    extends
        $NotifierProvider<
          ShortcutSettingsController,
          Map<AppShortcutId, SingleActivator>
        > {
  /// Resolved (default, overridden by the user, or reset) keybinding for every
  /// [AppShortcutId] — the single source of truth [AppShortcuts] renders as a
  /// `Shortcuts` map, and the Settings > Shortcuts screen edits.
  ShortcutSettingsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'shortcutSettingsControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$shortcutSettingsControllerHash();

  @$internal
  @override
  ShortcutSettingsController create() => ShortcutSettingsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<AppShortcutId, SingleActivator> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<AppShortcutId, SingleActivator>>(
        value,
      ),
    );
  }
}

String _$shortcutSettingsControllerHash() =>
    r'f237bc1e9b9a3cfaeb020c8ba67966469695b7c1';

/// Resolved (default, overridden by the user, or reset) keybinding for every
/// [AppShortcutId] — the single source of truth [AppShortcuts] renders as a
/// `Shortcuts` map, and the Settings > Shortcuts screen edits.

abstract class _$ShortcutSettingsController
    extends $Notifier<Map<AppShortcutId, SingleActivator>> {
  Map<AppShortcutId, SingleActivator> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              Map<AppShortcutId, SingleActivator>,
              Map<AppShortcutId, SingleActivator>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                Map<AppShortcutId, SingleActivator>,
                Map<AppShortcutId, SingleActivator>
              >,
              Map<AppShortcutId, SingleActivator>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
