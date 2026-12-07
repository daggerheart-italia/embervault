import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/context_menu_region.dart';
import '../data/note_providers.dart';
import '../domain/note.dart';

class NotesListScreen extends ConsumerStatefulWidget {
  const NotesListScreen({super.key, required this.campaignId});

  final String campaignId;

  @override
  ConsumerState<NotesListScreen> createState() => _NotesListScreenState();
}

class _NotesListScreenState extends ConsumerState<NotesListScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _createNote() async {
    final repository = ref.read(noteRepositoryProvider);
    final note = await repository.create(
      campaignId: widget.campaignId,
      title: AppLocalizations.of(context)!.untitledNote,
    );
    if (mounted) {
      context.push('/campaigns/${widget.campaignId}/notes/${note.id}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final notesAsync = _query.isEmpty
        ? ref.watch(notesForCampaignProvider(widget.campaignId))
        : ref.watch(noteSearchProvider((widget.campaignId, _query)));

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notesTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: l10n.newNoteTooltip,
            onPressed: _createNote,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.searchNotesHint,
                isDense: true,
              ),
              onChanged: (value) => setState(() => _query = value.trim()),
            ),
          ),
          Expanded(
            child: notesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) =>
                  Center(child: Text(l10n.failedToLoadNotes(error.toString()))),
              data: (notes) {
                if (notes.isEmpty) {
                  return Center(
                    child: Text(
                      _query.isEmpty
                          ? l10n.noNotesYet
                          : l10n.noNotesMatch(_query),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  );
                }
                return ListView.separated(
                  itemCount: notes.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1),
                  itemBuilder: (context, index) => _NoteTile(
                    note: notes[index],
                    onOpen: () => context.push(
                      '/campaigns/${widget.campaignId}/notes/${notes[index].id}',
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _NoteTile extends ConsumerWidget {
  const _NoteTile({required this.note, required this.onOpen});

  final Note note;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final repository = ref.read(noteRepositoryProvider);
    final snippet = note.contentMarkdown.trim();
    return ContextMenuRegion(
      actions: [
        ContextMenuAction(
          label: note.isPinned ? l10n.unpinTooltip : l10n.pinTooltip,
          icon: note.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
          onSelected: () =>
              repository.update(note.id, isPinned: !note.isPinned),
        ),
        ContextMenuAction(
          label: note.isFavorite
              ? l10n.unfavoriteTooltip
              : l10n.favoriteTooltip,
          icon: note.isFavorite ? Icons.star : Icons.star_outline,
          onSelected: () =>
              repository.update(note.id, isFavorite: !note.isFavorite),
        ),
        ContextMenuAction(
          label: l10n.delete,
          icon: Icons.delete_outline,
          isDestructive: true,
          onSelected: () => repository.delete(note.id),
        ),
      ],
      child: ListTile(
        onTap: onOpen,
        leading: Icon(
          note.isPinned ? Icons.push_pin : Icons.description_outlined,
          color: note.isPinned ? Theme.of(context).colorScheme.primary : null,
        ),
        title: Text(
          note.title.isEmpty ? l10n.untitledNote : note.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: snippet.isEmpty
            ? null
            : Text(snippet, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (note.isFavorite)
              Icon(
                Icons.star,
                size: 16,
                color: Theme.of(context).colorScheme.primary,
              ),
            Text(
              DateFormat.MMMd().format(note.updatedAt),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
