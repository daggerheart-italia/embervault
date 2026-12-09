import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/design_system.dart';
import '../../../shared/widgets/owned_dialog.dart';
import '../../notes/data/note_providers.dart';
import '../../characters/data/character_providers.dart';
import '../../encounters/data/encounter_providers.dart';
import '../../world/domain/world_entry.dart';
import '../../world/presentation/world_card_screen.dart';
import '../data/workspace_catalog.dart';
import 'workspace_labels.dart';
import 'workspace_controller.dart';

Future<void> showWorkspaceLauncher(BuildContext context, String campaignId) {
  if (MediaQuery.sizeOf(context).width < 700) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.82,
          child: _Launcher(campaignId: campaignId),
        ),
      ),
    );
  }
  return showDialog<void>(
    context: context,
    builder: (_) => Dialog(
      child: SizedBox(
        width: 480,
        height: 560,
        child: _Launcher(campaignId: campaignId),
      ),
    ),
  );
}

class _Launcher extends ConsumerStatefulWidget {
  const _Launcher({required this.campaignId});
  final String campaignId;
  @override
  ConsumerState<_Launcher> createState() => _LauncherState();
}

class _LauncherState extends ConsumerState<_Launcher> {
  String _query = '';
  bool _creating = false;
  bool _working = false;
  static const kinds = [
    'note',
    'character',
    'encounter',
    'npc',
    'location',
    'faction',
  ];
  Future<String?> _name(String label) async {
    final l10n = AppLocalizations.of(context)!;
    final form = GlobalKey<FormState>();
    final text = TextEditingController();
    final result = await showOwnedDialog<String>(
      context,
      controllers: [text],
      builder: (context) => AlertDialog(
        title: Text(label),
        content: Form(
          key: form,
          child: TextFormField(
            controller: text,
            autofocus: true,
            maxLength: 200,
            decoration: InputDecoration(labelText: l10n.nameLabel),
            validator: (value) => value == null || value.trim().isEmpty
                ? l10n.nameRequired
                : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              if (form.currentState!.validate()) {
                Navigator.pop(context, text.text.trim());
              }
            },
            child: Text(l10n.create),
          ),
        ],
      ),
    );
    return result;
  }

  Future<void> _create(String kind) async {
    if (_creating) return;
    setState(() => _creating = true);
    final l10n = AppLocalizations.of(context)!;
    try {
      final String id, title;
      if (['npc', 'location', 'faction'].contains(kind)) {
        final entry = await showWorldCardForm(
          context,
          widget.campaignId,
          switch (kind) {
            'npc' => WorldEntryKind.npc,
            'location' => WorldEntryKind.place,
            _ => WorldEntryKind.faction,
          },
        );
        if (entry == null) return;
        id = entry.id;
        title = entry.name;
      } else {
        final name = await _name(workspaceKindLabel(l10n, kind));
        if (name == null || !mounted) return;
        setState(() => _working = true);
        title = name;
        id = switch (kind) {
          'note' =>
            (await ref
                    .read(noteRepositoryProvider)
                    .create(campaignId: widget.campaignId, title: name))
                .id,
          'character' =>
            (await ref
                    .read(characterRepositoryProvider)
                    .create(
                      campaignId: widget.campaignId,
                      name: name,
                      hpMax: 6,
                      stressMax: 6,
                    ))
                .id,
          _ =>
            (await ref
                    .read(encounterRepositoryProvider)
                    .create(campaignId: widget.campaignId, name: name))
                .id,
        };
      }
      if (!mounted) return;
      final controller = ref.read(
        workspaceControllerProvider(widget.campaignId).notifier,
      );
      await controller.rememberCreation(kind);
      await controller.open(
        workspaceLocation(widget.campaignId, kind, id),
        title,
      );
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.workspaceCreateError)));
      }
    } finally {
      if (mounted) {
        setState(() {
          _creating = false;
          _working = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final recent = ref
        .watch(workspaceControllerProvider(widget.campaignId))
        .recentKinds
        .where(kinds.contains)
        .toList();
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.workspaceNewCard,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.cancel,
                      onPressed: _creating
                          ? null
                          : () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                AppSearchField(
                  label: l10n.workspaceSearchHint,
                  onChanged: (value) =>
                      setState(() => _query = value.trim().toLowerCase()),
                ),
                if (_query.isEmpty && recent.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(l10n.workspaceRecent),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final kind in recent)
                        ActionChip(
                          label: Text(workspaceKindLabel(l10n, kind)),
                          onPressed: _creating ? null : () => _create(kind),
                        ),
                    ],
                  ),
                ],
                if (_working) const LinearProgressIndicator(),
              ],
            ),
          ),
        ),
        SliverList.list(
          children: [
            for (final kind in kinds.where(
              (kind) =>
                  workspaceKindLabel(l10n, kind).toLowerCase().contains(_query),
            ))
              ListTile(
                key: ValueKey('workspaceCreate-$kind'),
                leading: Icon(workspaceIcon(kind)),
                title: Text(workspaceKindLabel(l10n, kind)),
                trailing: const Icon(Icons.add),
                enabled: !_creating,
                onTap: () => _create(kind),
              ),
          ],
        ),
      ],
    );
  }
}
