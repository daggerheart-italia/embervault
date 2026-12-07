import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/design_system.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/context_menu_region.dart';
import '../data/character_providers.dart';
import '../domain/character.dart';
import 'character_form_dialog.dart';

class CharactersListScreen extends ConsumerWidget {
  const CharactersListScreen({super.key, required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final charactersAsync = ref.watch(
      charactersForCampaignProvider(campaignId),
    );

    return AppScaffold(
      appBar: AppBar(
        title: Text(l10n.charactersTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: l10n.newCharacterTooltip,
            onPressed: () =>
                showCharacterFormDialog(context, campaignId: campaignId),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: charactersAsync.when(
        loading: () => AppLoadingState(label: l10n.loadingEllipsis),
        error: (error, stackTrace) =>
            Center(child: Text(l10n.failedToLoadCharacters(error.toString()))),
        data: (characters) {
          if (characters.isEmpty) {
            return Center(child: Text(l10n.noCharactersYet));
          }
          return ListView.separated(
            itemCount: characters.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final character = characters[index];
              return ContextMenuRegion(
                actions: [
                  ContextMenuAction(
                    label: l10n.edit,
                    icon: Icons.edit_outlined,
                    onSelected: () =>
                        showCharacterFormDialog(context, character: character),
                  ),
                  ContextMenuAction(
                    label: l10n.delete,
                    icon: Icons.delete_outline,
                    isDestructive: true,
                    onSelected: () => _confirmDelete(context, ref, character),
                  ),
                ],
                child: ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: Text(character.name),
                  subtitle: Text(
                    character.className.isEmpty
                        ? l10n.levelLine(character.level)
                        : l10n.classAndLevelLine(
                            character.className,
                            character.level,
                          ),
                  ),
                  trailing: PopupMenuButton<_Action>(
                    onSelected: (action) => switch (action) {
                      _Action.edit => showCharacterFormDialog(
                        context,
                        character: character,
                      ),
                      _Action.delete => _confirmDelete(context, ref, character),
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: _Action.edit,
                        child: Text(l10n.edit),
                      ),
                      PopupMenuItem(
                        value: _Action.delete,
                        child: Text(l10n.delete),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Character character,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteCharacterTitle),
        content: Text(l10n.deleteCharacterContent(character.name)),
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
      await ref.read(characterRepositoryProvider).delete(character.id);
    }
  }
}

enum _Action { edit, delete }
