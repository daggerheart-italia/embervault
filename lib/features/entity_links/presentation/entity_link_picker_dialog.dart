import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../data/entity_link_providers.dart';
import 'entity_picker_dialog.dart';

/// Lets the GM manually connect [sourceType]/[sourceId] to any other entity
/// in the campaign — the counterpart to automatic `[[wikilink]]` links,
/// for entities that don't have their own linking syntax (Encounters,
/// Characters, ...) or for linking a Note to something other than another
/// Note.
Future<void> showEntityLinkPickerDialog(
  BuildContext context, {
  required String campaignId,
  required String sourceType,
  required String sourceId,
}) {
  return showEntityPickerDialog(
    context,
    campaignId: campaignId,
    title: AppLocalizations.of(context)!.linkToEntityTitle,
    excludeType: sourceType,
    excludeId: sourceId,
    onSelected: (ref, result) => ref
        .read(entityLinkRepositoryProvider)
        .addLink(
          campaignId: campaignId,
          sourceType: sourceType,
          sourceId: sourceId,
          targetType: entityTypeOfSearchResult(result.type),
          targetId: result.id,
        ),
  );
}
