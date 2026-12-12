import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../shared/widgets/design_system.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/navigation/workspace_scope.dart';

import '../../../core/constants/entity_types.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../tools/data/tool_modules.dart';
import '../../tools/presentation/fear_sparkline.dart';
import '../../attachments/data/attachment_providers.dart';
import '../../attachments/presentation/attachment_image.dart';
import '../../maps/data/map_providers.dart';
import '../../world/data/world_providers.dart';
import '../../world/domain/world_entry.dart';
import '../../world/presentation/world_entries_screen.dart';
import '../../characters/data/character_providers.dart';
import '../../encounters/data/encounter_providers.dart';
import '../../entity_links/data/entity_link_providers.dart';
import '../../notes/data/note_providers.dart';
import '../../story_canvas/data/canvas_providers.dart';
import '../../sessions/data/session_providers.dart';
import '../data/campaign_providers.dart';
import 'active_campaign_controller.dart';
import 'campaign_form_dialog.dart';

class CampaignDetailScreen extends ConsumerStatefulWidget {
  const CampaignDetailScreen({super.key, required this.campaignId});

  final String campaignId;

  @override
  ConsumerState<CampaignDetailScreen> createState() =>
      _CampaignDetailScreenState();
}

class _CampaignDetailScreenState extends ConsumerState<CampaignDetailScreen> {
  @override
  void initState() {
    super.initState();
    // Opening a campaign's detail screen is what "switching" means for
    // Milestone 1: whichever campaign was last opened becomes active.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(activeCampaignControllerProvider.notifier)
          .setActive(widget.campaignId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final campaignAsync = ref.watch(campaignByIdProvider(widget.campaignId));
    final disabledTools = ref.watch(disabledToolsProvider);

    return AppScaffold(
      body: campaignAsync.when(
        loading: () => AppLoadingState(label: l10n.loadingEllipsis),
        error: (error, stackTrace) =>
            Center(child: Text(l10n.failedToLoadCampaign(error.toString()))),
        data: (campaign) {
          if (campaign == null) {
            return Center(child: Text(l10n.campaignNoLongerExists));
          }
          final hasBanner =
              ref
                  .watch(
                    attachmentProvider((
                      ownerType: EntityTypes.campaign,
                      ownerId: campaign.id,
                      role: 'banner',
                    )),
                  )
                  .value !=
              null;
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                title: Text(campaign.name),
                pinned: true,
                expandedHeight: hasBanner ? 180 : null,
                flexibleSpace: hasBanner
                    ? FlexibleSpaceBar(
                        background: AttachmentImage(
                          ownerType: EntityTypes.campaign,
                          ownerId: campaign.id,
                          role: 'banner',
                          cacheWidth: 1600,
                        ),
                      )
                    : null,
                actions: [
                  if (WorkspacePaneScope.maybeOf(context) == null)
                    IconButton(
                      icon: const Icon(Icons.view_quilt_outlined),
                      tooltip: l10n.workspaceOpen,
                      onPressed: () =>
                          context.push('/campaigns/${campaign.id}/workspace'),
                    ),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    tooltip: l10n.editCampaignTooltip,
                    onPressed: () =>
                        showCampaignFormDialog(context, campaign: campaign),
                  ),
                ],
              ),
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList.list(
                  children: [
                    GlassPanel(
                      child: Text(
                        campaign.description.isEmpty
                            ? l10n.noDescriptionYet
                            : campaign.description,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                    const SizedBox(height: 24),
                    AppCard(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.overviewTitle,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 12),
                            FearSparkline(campaignId: campaign.id),
                            _InfoRow(
                              label: l10n.createdLabel,
                              value: DateFormat.yMMMd().format(
                                campaign.createdAt,
                              ),
                            ),
                            _InfoRow(
                              label: l10n.lastUpdatedLabel,
                              value: DateFormat.yMMMd().format(
                                campaign.updatedAt,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _DashboardGrid(
                      children: [
                        _SessionEntryCard(campaignId: campaign.id),
                        _CharactersEntryCard(campaignId: campaign.id),
                        _NotesEntryCard(campaignId: campaign.id),
                        _EncountersEntryCard(campaignId: campaign.id),
                        if (!disabledTools.contains(ToolModule.graph))
                          _GraphViewEntryCard(campaignId: campaign.id),
                        if (!disabledTools.contains(ToolModule.canvas))
                          _StoryCanvasEntryCard(campaignId: campaign.id),
                        if (!disabledTools.contains(ToolModule.playerView))
                          _PlayerViewEntryCard(campaignId: campaign.id),
                        if (!disabledTools.contains(ToolModule.timeline))
                          _TimelineEntryCard(campaignId: campaign.id),
                        if (!disabledTools.contains(ToolModule.maps))
                          _MapsEntryCard(campaignId: campaign.id),
                        _TrashEntryCard(campaignId: campaign.id),
                        for (final kind in WorldEntryKind.values)
                          _WorldEntryCard(campaignId: campaign.id, kind: kind),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DashboardGrid extends StatelessWidget {
  const _DashboardGrid({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = constraints.maxWidth >= 840 ? 2 : 1;
      final width =
          (constraints.maxWidth - AppSpacing.lg * (columns - 1)) / columns;
      return Wrap(
        spacing: AppSpacing.lg,
        runSpacing: AppSpacing.lg,
        children: [
          for (final child in children)
            SizedBox(
              width: width,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 104),
                child: child,
              ),
            ),
        ],
      );
    },
  );
}

class _SessionEntryCard extends ConsumerWidget {
  const _SessionEntryCard({required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final activeSessionAsync = ref.watch(activeSessionProvider(campaignId));
    final activeSession = activeSessionAsync.value;
    final stackedAction = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final action = FilledButton(
      onPressed: () async {
        if (activeSession == null) {
          await ref.read(sessionRepositoryProvider).start(campaignId);
        }
        if (context.mounted) context.push('/campaigns/$campaignId/session');
      },
      child: Text(
        activeSession == null
            ? l10n.startSessionAction
            : l10n.resumeSessionAction,
      ),
    );

    final details = ListTile(
      leading: const Icon(Icons.play_circle_outline),
      title: Text(l10n.sessionCardTitle),
      subtitle: Text(
        activeSession == null
            ? l10n.noActiveSession
            : l10n.sessionInProgress(activeSession.number),
      ),
      trailing: stackedAction ? null : action,
    );
    return AppCard(
      child: stackedAction
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                details,
                Padding(padding: const EdgeInsets.all(16), child: action),
              ],
            )
          : details,
    );
  }
}

class _CharactersEntryCard extends ConsumerWidget {
  const _CharactersEntryCard({required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final charactersAsync = ref.watch(
      charactersForCampaignProvider(campaignId),
    );
    final count = charactersAsync.value?.length;

    return AppCard(
      child: ListTile(
        leading: const Icon(Icons.groups_outlined),
        title: Text(l10n.charactersTitle),
        subtitle: Text(
          count == null ? l10n.loadingEllipsis : l10n.characterCount(count),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/campaigns/$campaignId/characters'),
      ),
    );
  }
}

class _NotesEntryCard extends ConsumerWidget {
  const _NotesEntryCard({required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final notesAsync = ref.watch(notesForCampaignProvider(campaignId));
    final count = notesAsync.value?.length;

    return AppCard(
      child: ListTile(
        leading: const Icon(Icons.description_outlined),
        title: Text(l10n.notesTitle),
        subtitle: Text(
          count == null ? l10n.loadingEllipsis : l10n.noteCount(count),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/campaigns/$campaignId/notes'),
      ),
    );
  }
}

class _EncountersEntryCard extends ConsumerWidget {
  const _EncountersEntryCard({required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final encountersAsync = ref.watch(
      encountersForCampaignProvider(campaignId),
    );
    final count = encountersAsync.value?.length;

    return AppCard(
      child: ListTile(
        leading: const Icon(Icons.local_fire_department_outlined),
        title: Text(l10n.encountersTitle),
        subtitle: Text(
          count == null ? l10n.loadingEllipsis : l10n.encounterCount(count),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/campaigns/$campaignId/encounters'),
      ),
    );
  }
}

class _GraphViewEntryCard extends ConsumerWidget {
  const _GraphViewEntryCard({required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final linksAsync = ref.watch(allLinksForCampaignProvider(campaignId));
    final count = linksAsync.value?.length;

    return AppCard(
      child: ListTile(
        leading: const Icon(Icons.hub_outlined),
        title: Text(l10n.graphViewTitle),
        subtitle: Text(
          count == null ? l10n.loadingEllipsis : l10n.linkCount(count),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/campaigns/$campaignId/graph'),
      ),
    );
  }
}

class _StoryCanvasEntryCard extends ConsumerWidget {
  const _StoryCanvasEntryCard({required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final nodesAsync = ref.watch(canvasNodesProvider(campaignId));
    final count = nodesAsync.value?.length;

    return AppCard(
      child: ListTile(
        leading: const Icon(Icons.dashboard_customize_outlined),
        title: Text(l10n.storyCanvasTitle),
        subtitle: Text(
          count == null ? l10n.loadingEllipsis : l10n.canvasNodeCount(count),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/campaigns/$campaignId/canvas'),
      ),
    );
  }
}

class _PlayerViewEntryCard extends StatelessWidget {
  const _PlayerViewEntryCard({required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppCard(
      child: ListTile(
        leading: const Icon(Icons.visibility_outlined),
        title: Text(l10n.playerViewEntryTitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/campaigns/$campaignId/player-view'),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(
            child: Text(value, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}

class _WorldEntryCard extends ConsumerWidget {
  const _WorldEntryCard({required this.campaignId, required this.kind});

  final String campaignId;
  final WorldEntryKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final count = ref
        .watch(worldEntriesProvider((campaignId: campaignId, kind: kind)))
        .value
        ?.length;

    return AppCard(
      child: ListTile(
        leading: Icon(kind.icon),
        title: Text(kind.title(l10n)),
        subtitle: Text(count == null ? l10n.loadingEllipsis : '$count'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/campaigns/$campaignId/world/${kind.name}'),
      ),
    );
  }
}

class _MapsEntryCard extends ConsumerWidget {
  const _MapsEntryCard({required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final count = ref.watch(mapsProvider(campaignId)).value?.length;
    return AppCard(
      child: ListTile(
        leading: const Icon(Icons.map_outlined),
        title: Text(l10n.mapsTitle),
        subtitle: Text(count == null ? l10n.loadingEllipsis : '$count'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/campaigns/$campaignId/maps'),
      ),
    );
  }
}

class _TimelineEntryCard extends StatelessWidget {
  const _TimelineEntryCard({required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppCard(
      child: ListTile(
        leading: const Icon(Icons.timeline),
        title: Text(l10n.timelineTitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/campaigns/$campaignId/timeline'),
      ),
    );
  }
}

class _TrashEntryCard extends ConsumerWidget {
  const _TrashEntryCard({required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final count =
        (ref.watch(trashedNotesProvider(campaignId)).value?.length ?? 0) +
        (ref.watch(trashedWorldEntriesProvider(campaignId)).value?.length ?? 0);
    return AppCard(
      child: ListTile(
        leading: const Icon(Icons.delete_outline),
        title: Text(l10n.trashTitle),
        subtitle: Text('$count'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/campaigns/$campaignId/trash'),
      ),
    );
  }
}
