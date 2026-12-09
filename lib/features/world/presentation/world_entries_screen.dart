import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/design_system.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/world_providers.dart';
import '../domain/world_entry.dart';

extension WorldEntryKindL10n on WorldEntryKind {
  String title(AppLocalizations l10n) => switch (this) {
    WorldEntryKind.npc => l10n.npcsTitle,
    WorldEntryKind.place => l10n.placesTitle,
    WorldEntryKind.faction => l10n.factionsTitle,
  };

  IconData get icon => switch (this) {
    WorldEntryKind.npc => Icons.person_pin_outlined,
    WorldEntryKind.place => Icons.place_outlined,
    WorldEntryKind.faction => Icons.flag_outlined,
  };
}

class WorldEntriesScreen extends ConsumerWidget {
  const WorldEntriesScreen({
    super.key,
    required this.campaignId,
    required this.kind,
  });

  final String campaignId;
  final WorldEntryKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final entries = ref.watch(
      worldEntriesProvider((campaignId: campaignId, kind: kind)),
    );

    return AppScaffold(
      appBar: AppBar(
        title: Text(kind.title(l10n)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: l10n.newWorldEntryTooltip,
            onPressed: () => _edit(context, ref),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: entries.when(
        loading: () => AppLoadingState(label: l10n.loadingEllipsis),
        error: (error, _) => Center(child: Text('$error')),
        data: (list) => list.isEmpty
            ? AppEmptyState(icon: kind.icon, title: l10n.noWorldEntriesYet)
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, i) => AppListTile(
                  leading: Icon(kind.icon),
                  title: Text(
                    list[i].name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: list[i].description.isEmpty
                      ? null
                      : Text(
                          list[i].description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                  onTap: () => context.push(
                    '/campaigns/$campaignId/world/${kind.name}/${Uri.encodeComponent(list[i].id)}',
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (action) {
                      if (action == 'edit') {
                        _edit(context, ref, list[i]);
                      } else {
                        _confirmDelete(context, ref, list[i]);
                      }
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(value: 'edit', child: Text(l10n.edit)),
                      PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref, [
    WorldEntry? entry,
  ]) async {
    final l10n = AppLocalizations.of(context)!;
    final name = TextEditingController(text: entry?.name);
    final description = TextEditingController(text: entry?.description);
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(kind.title(l10n)),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: name,
                autofocus: true,
                decoration: InputDecoration(labelText: l10n.nameLabel),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? l10n.nameRequired : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: description,
                minLines: 3,
                maxLines: 8,
                decoration: InputDecoration(labelText: l10n.descriptionLabel),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.of(context).pop(true);
              }
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    if (saved != true) return;
    final repo = ref.read(worldEntryRepositoryProvider);
    if (entry == null) {
      await repo.create(
        campaignId: campaignId,
        kind: kind,
        name: name.text,
        description: description.text,
      );
    } else {
      await repo.update(
        entry.id,
        name: name.text,
        description: description.text,
      );
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    WorldEntry entry,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteWorldEntryTitle),
        content: Text(l10n.deleteCharacterContent(entry.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(worldEntryRepositoryProvider).delete(entry.id);
    }
  }
}
