import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/design_system.dart';
import '../../../shared/widgets/entity_peek.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/entity_link_providers.dart';
import 'entity_link_picker_dialog.dart';
import 'entity_type_display.dart';

/// Generic "Links to" (outgoing) / "Linked from" (backlinks) panel for any
/// entity — Notes, Encounters, and any future feature that wants the same
/// knowledge-graph affordances without reimplementing them. Only the
/// outgoing side offers add/remove: backlinks are a read-only reflection of
/// some other entity's outgoing links.
class EntityLinksSection extends StatelessWidget {
  const EntityLinksSection({
    super.key,
    required this.campaignId,
    required this.entityType,
    required this.entityId,
  });

  final String campaignId;
  final String entityType;
  final String entityId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.linksSectionTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.hub_outlined),
                  tooltip: l10n.viewInGraphAction,
                  onPressed: () => context.push(
                    '/campaigns/$campaignId/graph?focusType=$entityType&focusId=$entityId',
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add_link),
                  tooltip: l10n.addLinkAction,
                  onPressed: () => showEntityLinkPickerDialog(
                    context,
                    campaignId: campaignId,
                    sourceType: entityType,
                    sourceId: entityId,
                  ),
                ),
              ],
            ),
            _OutgoingLinksList(entityType: entityType, entityId: entityId),
            const SizedBox(height: 12),
            Text(
              l10n.linkedFromTitle,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            _BacklinksList(entityType: entityType, entityId: entityId),
          ],
        ),
      ),
    );
  }
}

class _OutgoingLinksList extends ConsumerWidget {
  const _OutgoingLinksList({required this.entityType, required this.entityId});

  final String entityType;
  final String entityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final linksAsync = ref.watch(outgoingLinksProvider((entityType, entityId)));
    return linksAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: LinearProgressIndicator(),
      ),
      error: (error, stackTrace) => Text('$error'),
      data: (links) {
        if (links.isEmpty) {
          return Text(
            l10n.noOutgoingLinks,
            style: Theme.of(context).textTheme.bodySmall,
          );
        }
        return Column(
          children: [
            for (final link in links)
              _LinkTile(
                type: link.targetType,
                id: link.targetId,
                onRemove: link.relationLabel == 'wikilink'
                    ? null
                    : () => ref
                          .read(entityLinkRepositoryProvider)
                          .removeLink(link.id),
              ),
          ],
        );
      },
    );
  }
}

class _BacklinksList extends ConsumerWidget {
  const _BacklinksList({required this.entityType, required this.entityId});

  final String entityType;
  final String entityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final linksAsync = ref.watch(backlinksProvider((entityType, entityId)));
    return linksAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: LinearProgressIndicator(),
      ),
      error: (error, stackTrace) => Text('$error'),
      data: (links) {
        if (links.isEmpty) {
          return Text(
            l10n.noBacklinksYet,
            style: Theme.of(context).textTheme.bodySmall,
          );
        }
        return Column(
          children: [
            for (final link in links)
              _LinkTile(type: link.sourceType, id: link.sourceId),
          ],
        );
      },
    );
  }
}

class _LinkTile extends ConsumerWidget {
  const _LinkTile({required this.type, required this.id, this.onRemove});

  final String type;
  final String id;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final lookupAsync = ref.watch(entityLookupProvider((type, id)));
    final lookup = lookupAsync.value;
    final route = lookup == null
        ? null
        : entityTypeRoute(type, id, lookup.campaignId);

    return EntityPeek(
      type: type,
      id: id,
      child: ListTile(
        dense: true,
        contentPadding: EdgeInsets.zero,
        leading: Icon(entityTypeIcon(type)),
        title: Text(
          lookup?.name ??
              (lookupAsync.isLoading
                  ? l10n.loadingEllipsis
                  : l10n.workspaceNotFound),
        ),
        onTap: route == null ? null : () => context.push(route),
        trailing: onRemove == null
            ? null
            : IconButton(
                icon: const Icon(Icons.close),
                tooltip: l10n.removeLinkTooltip,
                onPressed: onRemove,
              ),
      ),
    );
  }
}
