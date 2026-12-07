import 'package:material_ui/material_ui.dart';

import '../../../core/constants/entity_types.dart';
import '../../../core/theme/app_theme.dart';

Color entityTypeColor(BuildContext context, String type) {
  final palette = AppPalette.of(context);
  return switch (type) {
    EntityTypes.character => palette.hope,
    EntityTypes.encounter || EntityTypes.adversary => palette.fear,
    EntityTypes.environment => palette.arcane,
    _ => palette.ember,
  };
}

/// Icon for an entity type — reused across the backlinks list, Graph View
/// and Story Canvas so a node always looks the same everywhere. Mirrors the
/// icons already used by each feature's own list screens.
IconData entityTypeIcon(String type) => switch (type) {
  EntityTypes.campaign => Icons.auto_stories_outlined,
  EntityTypes.note => Icons.description_outlined,
  EntityTypes.character => Icons.person_outline,
  EntityTypes.encounter => Icons.local_fire_department_outlined,
  EntityTypes.adversary => Icons.shield_outlined,
  EntityTypes.environment => Icons.terrain_outlined,
  _ => Icons.circle_outlined,
};

/// The route to open [type]/[id], or `null` if that type has no detail
/// screen to navigate to yet. [campaignId] is the *owning* campaign for
/// campaign-scoped types (from `EntityLookup.campaignId`) — for Adversary
////Environment it's ignored since the Library isn't campaign-parameterized.
String? entityTypeRoute(String type, String id, String? campaignId) {
  switch (type) {
    case EntityTypes.campaign:
      return '/campaigns/$id';
    case EntityTypes.note:
      return campaignId == null ? null : '/campaigns/$campaignId/notes/$id';
    case EntityTypes.character:
      return campaignId == null ? null : '/campaigns/$campaignId/characters';
    case EntityTypes.encounter:
      return campaignId == null
          ? null
          : '/campaigns/$campaignId/encounters/$id';
    case EntityTypes.adversary:
    case EntityTypes.environment:
      return '/library';
    default:
      return null;
  }
}
