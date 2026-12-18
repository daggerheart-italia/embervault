import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/design_system.dart';
import '../../../core/constants/entity_types.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../entity_links/presentation/entity_links_section.dart';
import '../../environments/data/environment_providers.dart';
import '../data/encounter_providers.dart';
import '../domain/encounter.dart';
import '../domain/encounter_repository.dart';
import 'adversary_picker_dialog.dart';
import 'encounter_adversary_card.dart';
import '../../../shared/widgets/feats_list.dart';
import 'environment_picker_dialog.dart';

class EncounterEditorScreen extends ConsumerStatefulWidget {
  const EncounterEditorScreen({
    super.key,
    required this.campaignId,
    required this.encounterId,
  });

  final String campaignId;
  final String encounterId;

  @override
  ConsumerState<EncounterEditorScreen> createState() =>
      _EncounterEditorScreenState();
}

class _EncounterEditorScreenState extends ConsumerState<EncounterEditorScreen> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _tierController = TextEditingController();
  final _objectivesController = TextEditingController();
  final _notesController = TextEditingController();
  final _rewardsController = TextEditingController();

  Timer? _debounce;
  bool _loadedInitial = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _nameController.dispose();
    _descriptionController.dispose();
    _tierController.dispose();
    _objectivesController.dispose();
    _notesController.dispose();
    _rewardsController.dispose();
    super.dispose();
  }

  void _scheduleSave() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), _save);
  }

  Future<void> _save() async {
    _debounce?.cancel();
    final name = _nameController.text.trim();
    await ref
        .read(encounterRepositoryProvider)
        .update(
          widget.encounterId,
          name: name.isEmpty
              ? AppLocalizations.of(context)!.newEncounterTitle
              : name,
          description: _descriptionController.text,
          tier: int.tryParse(_tierController.text.trim()) ?? 1,
          objectives: _objectivesController.text,
          notes: _notesController.text,
          rewards: _rewardsController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final encounterAsync = ref.watch(encounterByIdProvider(widget.encounterId));

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) _save();
      },
      child: AppScaffold(
        body: encounterAsync.when(
          loading: () => AppLoadingState(label: l10n.loadingEllipsis),
          error: (error, stackTrace) => Center(child: Text('$error')),
          data: (encounter) {
            if (encounter == null) {
              return Center(child: Text(l10n.encounterNoLongerExists));
            }
            if (!_loadedInitial) {
              _nameController.text = encounter.name;
              _descriptionController.text = encounter.description;
              _tierController.text = '${encounter.tier}';
              _objectivesController.text = encounter.objectives;
              _notesController.text = encounter.notes;
              _rewardsController.text = encounter.rewards;
              _loadedInitial = true;
            }
            return _buildEditor(context, l10n, encounter);
          },
        ),
      ),
    );
  }

  Widget _buildEditor(
    BuildContext context,
    AppLocalizations l10n,
    Encounter encounter,
  ) {
    final repository = ref.read(encounterRepositoryProvider);
    final adversariesAsync = ref.watch(
      encounterAdversariesProvider(widget.encounterId),
    );

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          title: TextField(
            key: const Key('encounterNameField'),
            controller: _nameController,
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: l10n.newEncounterTitle,
            ),
            onChanged: (_) => _scheduleSave(),
          ),
          pinned: true,
          actions: [
            IconButton(
              key: const Key('encounterOpenBoard'),
              icon: const Icon(Icons.dashboard_outlined),
              tooltip: l10n.encounterBoardTitle,
              onPressed: () async {
                try {
                  await _save();
                  if (context.mounted) {
                    context.push(
                      '/campaigns/${widget.campaignId}/encounters/${widget.encounterId}/board',
                    );
                  }
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.encounterBoardActionFailed)),
                    );
                  }
                }
              },
            ),
            _StatusButton(encounter: encounter, repository: repository),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: l10n.delete,
              onPressed: () => _confirmDelete(context, repository),
            ),
            const SizedBox(width: 8),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList.list(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _descriptionController,
                      decoration: InputDecoration(
                        labelText: l10n.descriptionLabel,
                      ),
                      maxLines: 3,
                      minLines: 2,
                      onChanged: (_) => _scheduleSave(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _tierController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: l10n.tierLabel),
                      onChanged: (_) => _scheduleSave(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _EnvironmentCard(
                campaignId: widget.campaignId,
                encounter: encounter,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.adversariesTabLabel,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add),
                    tooltip: l10n.newAdversaryTooltip,
                    onPressed: () => showAdversaryPickerDialog(
                      context,
                      campaignId: widget.campaignId,
                      encounterId: widget.encounterId,
                    ),
                  ),
                ],
              ),
              adversariesAsync.when(
                loading: () => AppLoadingState(label: l10n.loadingEllipsis),
                error: (error, stackTrace) => Text('$error'),
                data: (adversaryList) {
                  if (adversaryList.isEmpty) {
                    return Text(
                      l10n.noAdversariesFound,
                      style: Theme.of(context).textTheme.bodySmall,
                    );
                  }
                  // A reorderable section embedded in a longer scrollable
                  // page — the drag handle reorders turn order, which
                  // matters more than scroll position here (initiative
                  // order in a live fight).
                  return ReorderableListView(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    onReorderItem: (oldIndex, newIndex) {
                      final ids = [for (final a in adversaryList) a.id];
                      final moved = ids.removeAt(oldIndex);
                      ids.insert(newIndex, moved);
                      repository.reorderAdversaries(widget.encounterId, ids);
                    },
                    children: [
                      for (final adversary in adversaryList)
                        EncounterAdversaryCard(
                          key: ValueKey(adversary.id),
                          campaignId: widget.campaignId,
                          adversary: adversary,
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _objectivesController,
                decoration: InputDecoration(labelText: l10n.objectivesLabel),
                maxLines: 3,
                minLines: 2,
                onChanged: (_) => _scheduleSave(),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _notesController,
                decoration: InputDecoration(labelText: l10n.notesLabel),
                maxLines: 3,
                minLines: 2,
                onChanged: (_) => _scheduleSave(),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _rewardsController,
                decoration: InputDecoration(labelText: l10n.rewardsLabel),
                maxLines: 3,
                minLines: 2,
                onChanged: (_) => _scheduleSave(),
              ),
              const SizedBox(height: 16),
              EntityLinksSection(
                campaignId: widget.campaignId,
                entityType: EntityTypes.encounter,
                entityId: widget.encounterId,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    EncounterRepository repository,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteEncounterTitle),
        content: Text(l10n.deleteEncounterContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      _debounce?.cancel();
      await repository.delete(widget.encounterId);
      if (context.mounted) context.pop();
    }
  }
}

class _StatusButton extends StatelessWidget {
  const _StatusButton({required this.encounter, required this.repository});

  final Encounter encounter;
  final EncounterRepository repository;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (MediaQuery.sizeOf(context).width < 600) {
      final (label, icon, next) = switch (encounter.status) {
        EncounterStatus.prepared => (
          l10n.startEncounterAction,
          Icons.play_arrow_outlined,
          EncounterStatus.active,
        ),
        EncounterStatus.active => (
          l10n.completeEncounterAction,
          Icons.check_circle_outline,
          EncounterStatus.completed,
        ),
        EncounterStatus.completed => (
          l10n.reopenAction,
          Icons.replay,
          EncounterStatus.active,
        ),
      };
      return IconButton(
        tooltip: label,
        icon: Icon(icon),
        onPressed: () => repository.setStatus(encounter.id, next),
      );
    }
    return switch (encounter.status) {
      EncounterStatus.prepared => TextButton(
        onPressed: () =>
            repository.setStatus(encounter.id, EncounterStatus.active),
        child: Text(l10n.startEncounterAction),
      ),
      EncounterStatus.active => TextButton(
        onPressed: () =>
            repository.setStatus(encounter.id, EncounterStatus.completed),
        child: Text(l10n.completeEncounterAction),
      ),
      EncounterStatus.completed => TextButton(
        onPressed: () =>
            repository.setStatus(encounter.id, EncounterStatus.active),
        child: Text(l10n.reopenAction),
      ),
    };
  }
}

class _EnvironmentCard extends ConsumerWidget {
  const _EnvironmentCard({required this.campaignId, required this.encounter});

  final String campaignId;
  final Encounter encounter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final environmentId = encounter.environmentId;
    final environmentAsync = environmentId == null
        ? null
        : ref.watch(environmentByIdProvider(environmentId));

    final environment = environmentAsync?.value;

    return AppCard(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.terrain_outlined),
            title: Text(l10n.environmentLabel),
            subtitle: Text(environment?.name ?? l10n.noEnvironmentSelected),
            trailing: TextButton(
              onPressed: () => showEnvironmentPickerDialog(
                context,
                campaignId: campaignId,
                encounterId: encounter.id,
              ),
              child: Text(l10n.selectAction),
            ),
          ),
          if (environment != null && environment.feats.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: FeatsList(feats: environment.feats),
            ),
        ],
      ),
    );
  }
}
