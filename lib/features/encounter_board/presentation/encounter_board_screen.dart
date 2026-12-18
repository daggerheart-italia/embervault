import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/entity_types.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/design_system.dart';
import '../../encounters/data/encounter_providers.dart';
import '../../encounters/presentation/adversary_picker_dialog.dart';
import '../../story_canvas/data/canvas_providers.dart';
import '../../story_canvas/domain/canvas_node.dart';
import '../../story_canvas/presentation/story_canvas_screen.dart';
import '../data/encounter_board_providers.dart';
import '../data/encounter_board_service.dart';
import '../domain/battle_points.dart';
import '../domain/encounter_board.dart';
import 'encounter_live_card.dart';

final _openedBoardProvider = FutureProvider.autoDispose
    .family<CanvasBoard, (String, String)>(
      (ref, key) =>
          ref.watch(encounterBoardServiceProvider).open(key.$1, key.$2),
    );

/// A spatial encounter view; combat state is subscribed to inside each card,
/// not at this screen's root, so one HP change leaves other stat blocks alone.
class EncounterBoardScreen extends ConsumerStatefulWidget {
  const EncounterBoardScreen({
    super.key,
    required this.campaignId,
    required this.encounterId,
    this.focusEntityId,
  });
  final String campaignId, encounterId;
  final String? focusEntityId;
  @override
  ConsumerState<EncounterBoardScreen> createState() =>
      _EncounterBoardScreenState();
}

class _EncounterBoardScreenState extends ConsumerState<EncounterBoardScreen> {
  bool _showCanvasOnPhone = false;
  Future<void> _add() async {
    final campaignId = widget.campaignId;
    final encounterId = widget.encounterId;
    final service = ref.read(encounterBoardServiceProvider);
    final before = await service.instanceIds(encounterId);
    if (!mounted) return;
    await showAdversaryPickerDialog(
      context,
      campaignId: campaignId,
      encounterId: encounterId,
    );
    final added = (await service.instanceIds(encounterId)).difference(before);
    if (added.isNotEmpty) {
      await service.placeUnplaced(campaignId, encounterId, instanceIds: added);
    }
  }

  Widget? _entity(
    BuildContext context,
    CanvasNode node,
    Widget handle,
    Future<void> Function() remove,
  ) {
    if (![
      EntityTypes.encounterAdversary,
      minionGroupEntityType,
      EntityTypes.environment,
    ].contains(node.entityType)) {
      return null;
    }
    return EncounterBoardNodeCard(
      key: ValueKey('boardCard-${node.id}'),
      campaignId: widget.campaignId,
      encounterId: widget.encounterId,
      node: node,
      dragHandle: handle,
      removePlacement: remove,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final encounter = ref.watch(encounterByIdProvider(widget.encounterId));
    final opened = ref.watch(
      _openedBoardProvider((widget.campaignId, widget.encounterId)),
    );
    return AppScaffold(
      fullBleed: true,
      appBar: AppBar(
        title: Text(
          encounter.value?.name ?? l.encounterBoardTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            key: const Key('boardAddAdversary'),
            tooltip: l.addAdversaryTitle,
            icon: const Icon(Icons.person_add_alt),
            onPressed: () => boardAction(context, _add),
          ),
          IconButton(
            tooltip: l.encounterBoardRoster,
            icon: const Icon(Icons.view_list_outlined),
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              useRootNavigator: true,
              isScrollControlled: true,
              useSafeArea: true,
              builder: (context) => SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.8,
                child: EncounterBoardRoster(
                  campaignId: widget.campaignId,
                  encounterId: widget.encounterId,
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: l.edit,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push(
              '/campaigns/${widget.campaignId}/encounters/${widget.encounterId}',
            ),
          ),
        ],
      ),
      body: opened.when(
        loading: () => AppLoadingState(label: l.loadingEllipsis),
        error: (_, _) => AppEmptyState(
          icon: Icons.dashboard_outlined,
          title: l.encounterBoardActionFailed,
        ),
        data: (board) => LayoutBuilder(
          builder: (context, constraints) {
            final phone = constraints.maxWidth < 700;
            final surface = StoryCanvasScreen(
              key: ValueKey('canvas-${board.id}'),
              campaignId: widget.campaignId,
              boardId: board.id,
              embedded: true,
              entityBuilder: _entity,
              focusEntityId: widget.focusEntityId,
              extraActions: [
                IconButton(
                  key: const Key('boardPlaceAll'),
                  icon: const Icon(Icons.playlist_add),
                  tooltip: l.encounterBoardPlaceAll,
                  onPressed: () => boardAction(
                    context,
                    () => ref
                        .read(encounterBoardServiceProvider)
                        .placeUnplaced(widget.campaignId, widget.encounterId),
                  ),
                ),
              ],
            );
            return Column(
              children: [
                _InitialComposition(boardId: board.id),
                if (phone)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        ChoiceChip(
                          label: Text(l.encounterBoardRoster),
                          selected: !_showCanvasOnPhone,
                          onSelected: (_) =>
                              setState(() => _showCanvasOnPhone = false),
                        ),
                        ChoiceChip(
                          label: Text(l.encounterBoardCanvas),
                          selected: _showCanvasOnPhone,
                          onSelected: (_) =>
                              setState(() => _showCanvasOnPhone = true),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: phone
                      ? IndexedStack(
                          index: _showCanvasOnPhone ? 1 : 0,
                          children: [
                            ExcludeFocus(
                              excluding: _showCanvasOnPhone,
                              child: EncounterBoardRoster(
                                campaignId: widget.campaignId,
                                encounterId: widget.encounterId,
                              ),
                            ),
                            ExcludeFocus(
                              excluding: !_showCanvasOnPhone,
                              child: TickerMode(
                                enabled: _showCanvasOnPhone,
                                child: surface,
                              ),
                            ),
                          ],
                        )
                      : surface,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _InitialComposition extends ConsumerWidget {
  const _InitialComposition({required this.boardId});
  final String boardId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final board = ref.watch(encounterBoardProvider(boardId)).value;
    if (board == null || board.budget.isEmpty) return const SizedBox.shrink();
    BattlePlan plan;
    try {
      plan = BattlePlan.fromJson(board.budget);
    } catch (_) {
      return const SizedBox.shrink();
    }
    final l = AppLocalizations.of(context)!;
    final budget = plan.calculate();
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            Text(
              l.encounterBoardInitialComposition,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            Text(
              l.encounterBoardBudgetSummary(
                budget.spent,
                budget.adjustedBudget,
              ),
            ),
            if (plan.damageBoost != BattleDamageBoost.none)
              Text(
                l.encounterBoardDamageReminder(
                  plan.damageBoost == BattleDamageBoost.d4 ? '+1d4' : '+2',
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class EncounterBoardRoster extends ConsumerWidget {
  const EncounterBoardRoster({
    super.key,
    required this.campaignId,
    required this.encounterId,
  });
  final String campaignId, encounterId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    // Stable projection: HP changes do not reconstruct this ListView's children.
    final state = ref.watch(
      encounterAdversariesProvider(encounterId).select(
        (value) => (
          value.hasError,
          value.value?.map((instance) => instance.id).join('\u0000'),
        ),
      ),
    );
    final ids = state.$2;
    final nodes =
        ref
            .watch(boardCanvasNodesProvider(encounterBoardId(encounterId)))
            .value ??
        const <CanvasNode>[];
    final groups =
        ref.watch(encounterMinionGroupsProvider(encounterId)).value ??
        const <EncounterMinionGroup>[];
    final placed = {
      for (final node in nodes)
        if (node.entityType == EntityTypes.encounterAdversary) node.entityId,
    };
    for (final group in groups) {
      if (nodes.any(
        (node) =>
            node.entityType == minionGroupEntityType &&
            node.entityId == group.id,
      )) {
        placed.addAll(group.instanceIds);
      }
    }
    if (state.$1) {
      return AppEmptyState(
        icon: Icons.error_outline,
        title: l.encounterBoardActionFailed,
      );
    }
    if (ids == null) return AppLoadingState(label: l.loadingEllipsis);
    final roster = ids.isEmpty ? <String>[] : ids.split('\u0000');
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l.encounterBoardRoster,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.playlist_add),
              tooltip: l.encounterBoardPlaceAll,
              onPressed: () => boardAction(
                context,
                () => ref
                    .read(encounterBoardServiceProvider)
                    .placeUnplaced(campaignId, encounterId),
              ),
            ),
          ],
        ),
        if (roster.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l.noAdversariesFound),
          ),
        for (final id in roster)
          _RosterTile(
            key: ValueKey('boardRoster-$id'),
            campaignId: campaignId,
            encounterId: encounterId,
            instanceId: id,
            placed: placed.contains(id),
          ),
      ],
    );
  }
}

class _RosterTile extends ConsumerWidget {
  const _RosterTile({
    super.key,
    required this.campaignId,
    required this.encounterId,
    required this.instanceId,
    required this.placed,
  });
  final String campaignId, encounterId, instanceId;
  final bool placed;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final instance = ref
        .watch(encounterAdversaryProvider((encounterId, instanceId)))
        .value;
    if (instance == null) return const SizedBox.shrink();
    return AppCard(
      child: ListTile(
        title: Text(instance.displayName),
        subtitle: Text(
          '${l.hpLabel} ${instance.currentHp}/${instance.hpMax} · ${l.stressLabel} ${instance.currentStress}/${instance.stressMax}',
        ),
        onTap: () => showEncounterInstanceSheet(
          context,
          campaignId: campaignId,
          encounterId: encounterId,
          instanceId: instanceId,
        ),
        trailing: placed
            ? Icon(
                Icons.check_circle_outline,
                semanticLabel: l.encounterBoardPlaced,
              )
            : IconButton(
                icon: const Icon(Icons.add_box_outlined),
                tooltip: l.encounterBoardPlace,
                onPressed: () => boardAction(
                  context,
                  () => ref
                      .read(encounterBoardServiceProvider)
                      .placeUnplaced(
                        campaignId,
                        encounterId,
                        instanceIds: {instanceId},
                      ),
                ),
              ),
      ),
    );
  }
}
