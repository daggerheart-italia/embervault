import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import '../../../shared/widgets/design_system.dart';
import '../../../core/theme/app_theme.dart';

import '../../../core/constants/entity_types.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../attachments/presentation/attachment_image.dart';
import '../../../shared/widgets/context_menu_region.dart';
import '../domain/campaign.dart';

class CampaignCard extends StatelessWidget {
  const CampaignCard({
    super.key,
    required this.summary,
    required this.isActive,
    required this.onOpen,
    required this.onEdit,
    required this.onDelete,
    required this.onExport,
    this.onPublishMarkdown,
    this.onPublishWiki,
  });

  final CampaignSummary summary;
  final bool isActive;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onExport;

  /// Player-safe exports (GM-only pages left out); hidden when null.
  final VoidCallback? onPublishMarkdown;
  final VoidCallback? onPublishWiki;

  @override
  Widget build(BuildContext context) {
    final campaign = summary.campaign;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return ContextMenuRegion(
      actions: [
        ContextMenuAction(
          label: l10n.edit,
          icon: Icons.edit_outlined,
          onSelected: onEdit,
        ),
        ContextMenuAction(
          label: l10n.exportCampaignAction,
          icon: Icons.ios_share_outlined,
          onSelected: onExport,
        ),
        if (onPublishMarkdown != null)
          ContextMenuAction(
            label: l10n.exportMarkdownAction,
            icon: Icons.description_outlined,
            onSelected: onPublishMarkdown!,
          ),
        if (onPublishWiki != null)
          ContextMenuAction(
            label: l10n.exportWikiAction,
            icon: Icons.public,
            onSelected: onPublishWiki!,
          ),
        ContextMenuAction(
          label: l10n.delete,
          icon: Icons.delete_outline,
          isDestructive: true,
          onSelected: onDelete,
        ),
      ],
      child: AppCard(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.panel),
          side: BorderSide(
            color: isActive ? theme.colorScheme.primary : theme.dividerColor,
            width: isActive ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          onTap: onOpen,
          borderRadius: BorderRadius.circular(AppRadii.panel),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.panel),
            child: Stack(
              children: [
                Positioned.fill(
                  child: AttachmentImage(
                    ownerType: EntityTypes.campaign,
                    ownerId: campaign.id,
                    role: 'banner',
                    cacheWidth: 600,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LayoutBuilder(
                        builder: (context, constraints) => Row(
                          children: [
                            Expanded(
                              child: Text(
                                campaign.name,
                                style: theme.textTheme.headlineSmall,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (isActive)
                              Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child:
                                    (MediaQuery.textScalerOf(context).scale(1) >
                                            1.3 ||
                                        constraints.maxWidth < 240)
                                    ? Tooltip(
                                        message: l10n.activeBadge,
                                        child: Icon(
                                          Icons.check_circle_outline,
                                          color: theme.colorScheme.primary,
                                        ),
                                      )
                                    : Chip(
                                        label: Text(l10n.activeBadge),
                                        visualDensity: VisualDensity.compact,
                                        labelStyle: theme.textTheme.labelLarge,
                                      ),
                              ),
                            PopupMenuButton<_CampaignAction>(
                              key: const Key('campaignCardMenu'),
                              onSelected: (action) => switch (action) {
                                _CampaignAction.edit => onEdit(),
                                _CampaignAction.export => onExport(),
                                _CampaignAction.markdown =>
                                  onPublishMarkdown?.call(),
                                _CampaignAction.wiki => onPublishWiki?.call(),
                                _CampaignAction.delete => onDelete(),
                              },
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                  value: _CampaignAction.edit,
                                  child: Text(l10n.edit),
                                ),
                                PopupMenuItem(
                                  value: _CampaignAction.export,
                                  child: Text(l10n.exportCampaignAction),
                                ),
                                if (onPublishMarkdown != null)
                                  PopupMenuItem(
                                    value: _CampaignAction.markdown,
                                    child: Text(l10n.exportMarkdownAction),
                                  ),
                                if (onPublishWiki != null)
                                  PopupMenuItem(
                                    value: _CampaignAction.wiki,
                                    child: Text(l10n.exportWikiAction),
                                  ),
                                PopupMenuItem(
                                  value: _CampaignAction.delete,
                                  child: Text(l10n.delete),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        campaign.description.isEmpty
                            ? l10n.noDescription
                            : campaign.description,
                        style: theme.textTheme.bodySmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Icon(
                            Icons.event_note_outlined,
                            size: 16,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              l10n.sessionCount(summary.sessionCount),
                              style: theme.textTheme.bodySmall,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              l10n.updatedOn(
                                DateFormat.yMMMd().format(campaign.updatedAt),
                              ),
                              style: theme.textTheme.bodySmall,
                              textAlign: TextAlign.end,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum _CampaignAction { edit, export, markdown, wiki, delete }
