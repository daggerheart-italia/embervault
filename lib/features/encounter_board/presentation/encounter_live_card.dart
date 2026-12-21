import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/entity_types.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/design_system.dart';
import '../../../shared/widgets/feats_list.dart';
import '../../../shared/widgets/numeric_stepper.dart';
import '../../encounters/data/encounter_providers.dart';
import '../../encounters/domain/encounter.dart';
import '../../environments/data/environment_providers.dart';
import '../../notes/presentation/entity_tags_editor.dart';
import '../../story_canvas/data/canvas_providers.dart';
import '../../story_canvas/domain/canvas_node.dart';
import '../../story_canvas/presentation/story_canvas_screen.dart'
    show CanvasZoomFar;
import '../data/encounter_board_providers.dart';
import '../data/encounter_board_service.dart';
import '../domain/encounter_board.dart';

Future<void> boardAction(
  BuildContext context,
  Future<void> Function() action,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final text = AppLocalizations.of(context)!.encounterBoardActionFailed;
  try {
    await action();
  } catch (_) {
    if (context.mounted) messenger.showSnackBar(SnackBar(content: Text(text)));
  }
}

Future<void> showEncounterInstanceSheet(
  BuildContext context, {
  required String campaignId,
  required String encounterId,
  required String instanceId,
}) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  useSafeArea: true,
  isScrollControlled: true,
  builder: (context) => SizedBox(
    height: MediaQuery.sizeOf(context).height * 0.88,
    child: Column(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: IconButton(
            tooltip: AppLocalizations.of(context)!.doneAction,
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: EncounterInstanceBody(
              campaignId: campaignId,
              encounterId: encounterId,
              instanceId: instanceId,
            ),
          ),
        ),
      ],
    ),
  ),
);

class EncounterBoardNodeCard extends ConsumerWidget {
  const EncounterBoardNodeCard({
    super.key,
    required this.campaignId,
    required this.encounterId,
    required this.node,
    required this.dragHandle,
    required this.removePlacement,
  });
  final String campaignId, encounterId;
  final CanvasNode node;
  final Widget dragHandle;
  final Future<void> Function() removePlacement;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    if (CanvasZoomFar.of(context)) {
      return AppCard(
        margin: EdgeInsets.zero,
        child: Row(
          children: [
            dragHandle,
            Expanded(
              child: node.entityType == EntityTypes.encounterAdversary
                  ? _FarSummary(
                      encounterId: encounterId,
                      instanceId: node.entityId!,
                    )
                  : Text(
                      node.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
            ),
          ],
        ),
      );
    }
    final repository = ref.read(canvasRepositoryProvider);
    final content = switch (node.entityType) {
      EntityTypes.encounterAdversary => SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: EncounterInstanceBody(
          campaignId: campaignId,
          encounterId: encounterId,
          instanceId: node.entityId!,
          compact: node.collapsed,
        ),
      ),
      minionGroupEntityType => _MinionGroupBody(
        campaignId: campaignId,
        encounterId: encounterId,
        groupId: node.entityId!,
        compact: node.collapsed,
      ),
      EntityTypes.environment => SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: _EnvironmentBody(
          environmentId: node.entityId!,
          compact: node.collapsed,
        ),
      ),
      _ => Center(
        child: Text(node.title.isEmpty ? l.workspaceNotFound : node.title),
      ),
    };
    return AppCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
            ),
            child: Row(
              children: [
                dragHandle,
                Expanded(
                  child: Text(
                    node.entityType == minionGroupEntityType
                        ? l.encounterBoardMinions
                        : node.entityType == EntityTypes.environment
                        ? l.environmentLabel
                        : l.adversariesTabLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: l.encounterBoardCardActions,
                  onSelected: (action) => boardAction(context, () async {
                    if (action == 'remove') {
                      await removePlacement();
                    }
                    if (action == 'lock') {
                      await repository.updatePresentation(
                        node.id,
                        locked: !node.locked,
                      );
                    }
                    if (action == 'collapse') {
                      await repository.updatePresentation(
                        node.id,
                        collapsed: !node.collapsed,
                      );
                    }
                  }),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'collapse',
                      child: Text(
                        node.collapsed
                            ? l.encounterBoardExpand
                            : l.encounterBoardCollapse,
                      ),
                    ),
                    PopupMenuItem(
                      value: 'lock',
                      child: Text(
                        node.locked
                            ? l.encounterBoardUnlock
                            : l.encounterBoardLock,
                      ),
                    ),
                    PopupMenuItem(
                      value: 'remove',
                      child: Text(l.encounterBoardRemovePlacement),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(child: content),
        ],
      ),
    );
  }
}

/// Name and HP/Stress only: what stays legible when the board is zoomed out.
class _FarSummary extends ConsumerWidget {
  const _FarSummary({required this.encounterId, required this.instanceId});
  final String encounterId, instanceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final instance = ref
        .watch(encounterAdversaryProvider((encounterId, instanceId)))
        .value;
    if (instance == null) return Text(l.loadingEllipsis);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          instance.copyCount > 1
              ? '${instance.displayName} · ${instance.copyIndex}'
              : instance.displayName,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: text.titleLarge,
        ),
        Text(
          '${l.hpLabel} ${instance.currentHp}/${instance.hpMax} · '
          '${l.stressLabel} ${instance.currentStress}/${instance.stressMax}',
          style: text.titleMedium,
        ),
      ],
    );
  }
}

class EncounterInstanceBody extends ConsumerWidget {
  const EncounterInstanceBody({
    super.key,
    required this.campaignId,
    required this.encounterId,
    required this.instanceId,
    this.compact = false,
  });
  final String campaignId, encounterId, instanceId;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final value = ref.watch(
      encounterAdversaryProvider((encounterId, instanceId)),
    );
    return value.when(
      loading: () => Text(l.loadingEllipsis),
      error: (_, _) => Text(l.encounterBoardActionFailed),
      data: (instance) {
        if (instance == null) return Text(l.workspaceNotFound);
        final repository = ref.read(encounterRepositoryProvider);
        final service = ref.read(encounterBoardServiceProvider);
        Widget line(String label, String value) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text('$label: $value'),
        );
        return Semantics(
          container: true,
          label: instance.displayName,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                instance.copyCount > 1
                    ? '${instance.displayName} · ${instance.copyIndex}'
                    : instance.displayName,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  decoration: instance.isDefeated
                      ? TextDecoration.lineThrough
                      : null,
                ),
              ),
              Text(
                l.tierAndRoleLine(instance.tier, instance.role),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              NumericStepper(
                key: ValueKey('boardHp-$instanceId'),
                label: l.hpLabel,
                value: instance.currentHp,
                max: instance.hpMax,
                onDecrement: () => boardAction(
                  context,
                  () => repository.adjustStat(
                    instanceId,
                    EncounterAdversaryStat.hp,
                    -1,
                  ),
                ),
                onIncrement: () => boardAction(
                  context,
                  () => repository.adjustStat(
                    instanceId,
                    EncounterAdversaryStat.hp,
                    1,
                  ),
                ),
              ),
              NumericStepper(
                key: ValueKey('boardStress-$instanceId'),
                label: l.stressLabel,
                value: instance.currentStress,
                max: instance.stressMax,
                onDecrement: () => boardAction(
                  context,
                  () => repository.adjustStat(
                    instanceId,
                    EncounterAdversaryStat.stress,
                    -1,
                  ),
                ),
                onIncrement: () => boardAction(
                  context,
                  () => repository.adjustStat(
                    instanceId,
                    EncounterAdversaryStat.stress,
                    1,
                  ),
                ),
              ),
              if (!compact) ...[
                FilterChip(
                  label: Text(l.defeatedLabel),
                  selected: instance.isDefeated,
                  onSelected: (selected) => boardAction(
                    context,
                    () => repository.setDefeated(instanceId, selected),
                  ),
                ),
                EntityTagsEditor(
                  campaignId: campaignId,
                  entityType: EntityTypes.encounterAdversary,
                  entityId: instanceId,
                ),
                const Divider(),
                line(l.difficultyLabel, '${instance.difficulty}'),
                line(l.thresholdsLabel, instance.thresholds),
                line(
                  l.attackLabel,
                  '${instance.attackModifier} · ${instance.attackName} · ${instance.attackRange}',
                ),
                line(l.encounterBoardDamage, instance.damage),
                if (instance.experience.isNotEmpty)
                  line(l.encounterBoardExperience, instance.experience),
                if (instance.motivesAndTactics.isNotEmpty)
                  line(l.motivesAndTacticsLabel, instance.motivesAndTactics),
                if (instance.description.isNotEmpty) Text(instance.description),
                FeatsList(feats: instance.feats),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      icon: const Icon(Icons.copy_outlined),
                      label: Text(l.duplicateAction),
                      onPressed: () => boardAction(
                        context,
                        () => service.duplicateAndPlace(
                          campaignId,
                          encounterId,
                          instanceId,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      icon: const Icon(Icons.person_remove_outlined),
                      label: Text(l.encounterBoardRemoveInstance),
                      onPressed: () async {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: Text(l.encounterBoardRemoveInstance),
                            content: Text(
                              l.encounterBoardRemoveInstanceConfirm,
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: Text(l.cancel),
                              ),
                              FilledButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: Text(l.delete),
                              ),
                            ],
                          ),
                        );
                        if (confirmed == true && context.mounted) {
                          await boardAction(
                            context,
                            () => repository.removeAdversary(instanceId),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ] else
                TextButton(
                  onPressed: () => showEncounterInstanceSheet(
                    context,
                    campaignId: campaignId,
                    encounterId: encounterId,
                    instanceId: instanceId,
                  ),
                  child: Text(l.encounterBoardDetails),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _MinionGroupBody extends ConsumerWidget {
  const _MinionGroupBody({
    required this.campaignId,
    required this.encounterId,
    required this.groupId,
    required this.compact,
  });
  final String campaignId, encounterId, groupId;
  final bool compact;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final groups = ref.watch(encounterMinionGroupsProvider(encounterId));
    return groups.when(
      loading: () => Center(child: Text(l.loadingEllipsis)),
      error: (_, _) => Center(child: Text(l.encounterBoardActionFailed)),
      data: (groups) {
        final matching = groups.where((group) => group.id == groupId);
        if (matching.isEmpty) return Center(child: Text(l.workspaceNotFound));
        final group = matching.first;
        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            Text(
              group.title.isEmpty ? l.encounterBoardMinions : group.title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(l.encounterBoardMemberCount(group.instanceIds.length)),
            for (final id in group.instanceIds) ...[
              const Divider(),
              EncounterInstanceBody(
                key: ValueKey('groupMember-$id'),
                campaignId: campaignId,
                encounterId: encounterId,
                instanceId: id,
                compact: true,
              ),
            ],
          ],
        );
      },
    );
  }
}

class _EnvironmentBody extends ConsumerWidget {
  const _EnvironmentBody({required this.environmentId, required this.compact});
  final String environmentId;
  final bool compact;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    return ref
        .watch(environmentByIdProvider(environmentId))
        .when(
          loading: () => Text(l.loadingEllipsis),
          error: (_, _) => Text(l.encounterBoardActionFailed),
          data: (environment) => environment == null
              ? Text(l.workspaceNotFound)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      environment.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(l.tierAndTypeLine(environment.tier, environment.type)),
                    if (!compact) ...[
                      const SizedBox(height: 12),
                      Text(environment.description),
                      Text('${l.impulsesLabel}: ${environment.impulses}'),
                      FeatsList(feats: environment.feats),
                    ],
                  ],
                ),
        );
  }
}
