import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/design_system.dart';
import '../data/tool_modules.dart';

String toolModuleLabel(AppLocalizations l10n, ToolModule m) => switch (m) {
  ToolModule.graph => l10n.graphViewTitle,
  ToolModule.canvas => l10n.storyCanvasTitle,
  ToolModule.timeline => l10n.timelineTitle,
  ToolModule.maps => l10n.mapsTitle,
  ToolModule.playerView => l10n.playerViewTitle,
};

/// Switches for the optional dashboard modules (Settings > Tools).
class ToolsSettingsCard extends ConsumerWidget {
  const ToolsSettingsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final disabled = ref.watch(disabledToolsProvider);
    return AppCard(
      child: Column(
        children: [
          for (final module in ToolModule.values)
            SwitchListTile(
              key: ValueKey('tool-${module.name}'),
              title: Text(toolModuleLabel(l10n, module)),
              value: !disabled.contains(module),
              onChanged: (v) => ref
                  .read(disabledToolsProvider.notifier)
                  .setEnabled(module, v),
            ),
        ],
      ),
    );
  }
}
