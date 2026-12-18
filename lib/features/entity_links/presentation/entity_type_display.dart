import 'package:material_ui/material_ui.dart';

import '../../../core/constants/entity_types.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../srd_reference/presentation/srd_category_label.dart';

String entityTypeLabel(AppLocalizations l, String type) => switch (type) {
  'campaign' => l.campaignsTitle,
  'note' => l.notesTitle,
  'character' => l.charactersTitle,
  'encounter' => l.encountersTitle,
  'encounterAdversary' => l.adversariesTabLabel,
  'encounterMinionGroup' => l.encounterBoardMinions,
  'npc' => l.npcsTitle,
  'location' => l.placesTitle,
  'faction' => l.factionsTitle,
  'adversary' => l.adversariesTabLabel,
  'environment' => l.environmentsTabLabel,
  _ => l.libraryTitle,
};
String entitySearchSubtitle(AppLocalizations l, String type, String value) =>
    type == 'srdReference' ? srdCategoryLabel(l, value) : value;

Color entityTypeColor(BuildContext context, String type) {
  final palette = AppPalette.of(context);
  return switch (type) {
    EntityTypes.character => palette.hope,
    EntityTypes.encounter ||
    EntityTypes.adversary ||
    EntityTypes.encounterAdversary ||
    EntityTypes.encounterMinionGroup => palette.fear,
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
  EntityTypes.encounterAdversary => Icons.shield_outlined,
  EntityTypes.encounterMinionGroup => Icons.groups_outlined,
  EntityTypes.environment => Icons.terrain_outlined,
  EntityTypes.npc => Icons.person_pin_outlined,
  EntityTypes.location => Icons.place_outlined,
  EntityTypes.faction => Icons.flag_outlined,
  EntityTypes.srdReference => Icons.menu_book_outlined,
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
      return campaignId == null
          ? null
          : '/campaigns/$campaignId/characters/${Uri.encodeComponent(id)}';
    case EntityTypes.encounter:
      return campaignId == null
          ? null
          : '/campaigns/$campaignId/encounters/$id';
    case EntityTypes.adversary:
      return '/library/adversaries/${Uri.encodeComponent(id)}';
    case EntityTypes.encounterAdversary:
    case EntityTypes.encounterMinionGroup:
      final segment = type == EntityTypes.encounterAdversary
          ? 'instances'
          : 'minion-groups';
      return campaignId == null
          ? null
          : '/campaigns/$campaignId/$segment/${Uri.encodeComponent(id)}';
    case EntityTypes.environment:
      return '/library/environments/${Uri.encodeComponent(id)}';
    case EntityTypes.srdReference:
      return '/library/reference/${Uri.encodeComponent(id)}';
    case EntityTypes.npc:
    case EntityTypes.location:
    case EntityTypes.faction:
      final kind = type == EntityTypes.location ? 'place' : type;
      return campaignId == null
          ? null
          : '/campaigns/$campaignId/world/$kind/${Uri.encodeComponent(id)}';
    default:
      return null;
  }
}
