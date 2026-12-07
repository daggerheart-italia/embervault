import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/design_system.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/hotkeys/app_shortcut_id.dart';
import '../../../shared/hotkeys/shortcut_codec.dart';
import '../../../shared/hotkeys/shortcut_settings_controller.dart';

class ShortcutsSettingsCard extends ConsumerWidget {
  const ShortcutsSettingsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final bindings = ref.watch(shortcutSettingsControllerProvider);

    return AppCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final id in AppShortcutId.values)
            ListTile(
              title: Text(_labelFor(l10n, id)),
              trailing: Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Chip(label: Text(describeActivator(bindings[id]!))),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    tooltip: l10n.changeShortcutAction,
                    onPressed: () => _capture(context, ref, id),
                  ),
                  IconButton(
                    icon: const Icon(Icons.restore),
                    tooltip: l10n.resetAction,
                    onPressed: () => ref
                        .read(shortcutSettingsControllerProvider.notifier)
                        .resetToDefault(id),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _labelFor(AppLocalizations l10n, AppShortcutId id) => switch (id) {
    AppShortcutId.commandPalette => l10n.shortcutCommandPaletteLabel,
    AppShortcutId.toggleFullscreen => l10n.shortcutToggleFullscreenLabel,
  };

  Future<void> _capture(
    BuildContext context,
    WidgetRef ref,
    AppShortcutId id,
  ) async {
    final activator = await showDialog<SingleActivator>(
      context: context,
      builder: (context) => const _ShortcutCaptureDialog(),
    );
    if (activator == null || !context.mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final ok = await ref
        .read(shortcutSettingsControllerProvider.notifier)
        .rebind(id, activator);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.shortcutConflict)));
    }
  }
}

final _modifierKeys = {
  LogicalKeyboardKey.control,
  LogicalKeyboardKey.controlLeft,
  LogicalKeyboardKey.controlRight,
  LogicalKeyboardKey.shift,
  LogicalKeyboardKey.shiftLeft,
  LogicalKeyboardKey.shiftRight,
  LogicalKeyboardKey.alt,
  LogicalKeyboardKey.altLeft,
  LogicalKeyboardKey.altRight,
  LogicalKeyboardKey.meta,
  LogicalKeyboardKey.metaLeft,
  LogicalKeyboardKey.metaRight,
};

class _ShortcutCaptureDialog extends StatefulWidget {
  const _ShortcutCaptureDialog();

  @override
  State<_ShortcutCaptureDialog> createState() => _ShortcutCaptureDialogState();
}

class _ShortcutCaptureDialogState extends State<_ShortcutCaptureDialog> {
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _focusNode.requestFocus(),
    );
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return;
    if (_modifierKeys.contains(event.logicalKey)) return;
    Navigator.of(context).pop(
      SingleActivator(
        event.logicalKey,
        control: HardwareKeyboard.instance.isControlPressed,
        shift: HardwareKeyboard.instance.isShiftPressed,
        alt: HardwareKeyboard.instance.isAltPressed,
        meta: HardwareKeyboard.instance.isMetaPressed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.recordShortcutTitle),
      content: KeyboardListener(
        focusNode: _focusNode,
        onKeyEvent: _handleKeyEvent,
        child: SizedBox(
          width: 320,
          child: Text(
            l10n.pressKeysHint,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
      ],
    );
  }
}
