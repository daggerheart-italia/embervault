import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/design_system.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/context_menu_region.dart';
import '../data/encounter_providers.dart';
import '../domain/encounter.dart';
import '../../encounter_board/data/encounter_board_providers.dart';

class EncountersListScreen extends ConsumerWidget {
  const EncountersListScreen({super.key, required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final encountersAsync = ref.watch(
      encountersForCampaignProvider(campaignId),
    );

    return AppScaffold(
      appBar: AppBar(
        title: Text(l10n.encountersTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.calculate_outlined),
            tooltip: l10n.builderNew,
            onPressed: () => context.push('/campaigns/$campaignId/encounters/build'),
          ),
          ref.watch(encounterBudgetDraftsProvider(campaignId)).when(
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
            data: (drafts) {
              final available = drafts.where((draft) => draft.committedEncounterId == null).toList();
              if (available.isEmpty) return const SizedBox.shrink();
              return PopupMenuButton<String>(
                tooltip: l10n.builderResume,
                icon: const Icon(Icons.restore),
                onSelected: (id) => context.push('/campaigns/$campaignId/encounters/build?draft=$id'),
                itemBuilder: (context) => [for (final draft in available)
                  PopupMenuItem(value: draft.id, child: Text(
                    draft.payload['name'] is String && (draft.payload['name'] as String).trim().isNotEmpty
                      ? draft.payload['name'] as String : l10n.builderTitle)),
                ],
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: l10n.newEncounterTooltip,
            onPressed: () => _createEncounter(context, ref),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: encountersAsync.when(
        loading: () => AppLoadingState(label: l10n.loadingEllipsis),
        error: (error, stackTrace) => Center(child: Text('$error')),
        data: (encounterList) {
          if (encounterList.isEmpty) {
            return AppEmptyState(
              icon: Icons.local_fire_department_outlined,
              title: l10n.noEncountersYet,
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: encounterList.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final encounter = encounterList[index];
              return ContextMenuRegion(
                actions: [
                  ContextMenuAction(
                    label: l10n.delete,
                    icon: Icons.delete_outline,
                    isDestructive: true,
                    onSelected: () => ref
                        .read(encounterRepositoryProvider)
                        .delete(encounter.id),
                  ),
                ],
                child: AppListTile(
                  leading: Icon(_statusIcon(encounter.status)),
                  title: Text(encounter.name),
                  subtitle: Text(_statusLabel(l10n, encounter.status)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(
                    '/campaigns/$campaignId/encounters/${encounter.id}',
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _createEncounter(BuildContext context, WidgetRef ref) async {
    final encounter = await ref
        .read(encounterRepositoryProvider)
        .create(
          campaignId: campaignId,
          name: AppLocalizations.of(context)!.newEncounterTitle,
        );
    if (context.mounted) {
      context.push('/campaigns/$campaignId/encounters/${encounter.id}');
    }
  }

  IconData _statusIcon(EncounterStatus status) => switch (status) {
    EncounterStatus.prepared => Icons.edit_note,
    EncounterStatus.active => Icons.play_circle_outline,
    EncounterStatus.completed => Icons.check_circle_outline,
  };

  String _statusLabel(AppLocalizations l10n, EncounterStatus status) =>
      switch (status) {
        EncounterStatus.prepared => l10n.encounterStatusPrepared,
        EncounterStatus.active => l10n.encounterStatusActive,
        EncounterStatus.completed => l10n.encounterStatusCompleted,
      };
}
