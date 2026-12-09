import 'package:material_ui/material_ui.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../entity_links/presentation/entity_type_display.dart';
import '../domain/workspace_layout.dart';

String workspaceKindLabel(AppLocalizations l10n, String type) => switch (type) {
  'campaign' => l10n.overviewTitle,
  'note' => l10n.notesTitle,
  'character' => l10n.charactersTitle,
  'encounter' => l10n.encountersTitle,
  'npc' => l10n.npcsTitle,
  'location' => l10n.placesTitle,
  'faction' => l10n.factionsTitle,
  'graph' => l10n.graphViewTitle,
  'canvas' => l10n.storyCanvasTitle,
  'session' => l10n.sessionCardTitle,
  _ => type,
};
IconData workspaceIcon(String type) => switch (type) {
  'graph' => Icons.hub_outlined,
  'canvas' => Icons.dashboard_customize_outlined,
  'session' => Icons.play_circle_outline,
  'npc' => Icons.person_pin_outlined,
  'location' => Icons.place_outlined,
  'faction' => Icons.flag_outlined,
  _ => entityTypeIcon(type),
};
String workspaceItemTitle(AppLocalizations l10n, WorkspaceItem item) =>
    item.title.isEmpty || item.type == 'campaign'
    ? workspaceKindLabel(l10n, item.type)
    : item.title;
String workspaceLocationTitle(
  AppLocalizations l10n,
  String location,
  List<WorkspaceItem> items,
  String fallback,
) {
  for (final item in items) {
    if (item.location == location) return workspaceItemTitle(l10n, item);
  }
  final path = Uri.tryParse(location)?.pathSegments ?? [];
  if (path.length == 2) return l10n.overviewTitle;
  if (path.length == 3) {
    return workspaceKindLabel(l10n, switch (path.last) {
      'notes' => 'note',
      'characters' => 'character',
      'encounters' => 'encounter',
      _ => path.last,
    });
  }
  return fallback.isEmpty ? l10n.workspaceTitle : fallback;
}
