import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/design_system.dart';
import '../../../core/constants/entity_types.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../entity_links/data/entity_link_providers.dart';
import '../../entity_links/presentation/entity_links_section.dart';
import '../../entity_links/presentation/entity_wikilink.dart';
import '../data/note_link_sync.dart';
import '../data/note_providers.dart';
import 'note_hierarchy_bar.dart';
import '../domain/note.dart';
import '../domain/note_repository.dart';
import '../domain/wikilink.dart';
import 'entity_tags_editor.dart';
import 'note_preview.dart';

enum _NoteAction { pin, favorite, subpage, move, history, delete }

class NoteEditorScreen extends ConsumerStatefulWidget {
  const NoteEditorScreen({
    super.key,
    required this.campaignId,
    required this.noteId,
  });

  final String campaignId;
  final String noteId;

  @override
  ConsumerState<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends ConsumerState<NoteEditorScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _contentFocusNode = FocusNode();

  Timer? _debounce;
  bool _loadedInitial = false;
  bool _isPreview = false;
  String? _wikilinkQuery;

  // Cached from the last build so `_save` (which can run after a pop, when
  // `context` may no longer be safe to use) never needs to touch
  // AppLocalizations directly.
  String _untitledNoteFallback = 'Untitled note';

  @override
  void dispose() {
    _debounce?.cancel();
    _titleController.dispose();
    _contentController.dispose();
    _contentFocusNode.dispose();
    super.dispose();
  }

  void _scheduleSave() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), _save);
  }

  Future<void> _save() async {
    _debounce?.cancel();
    final repository = ref.read(noteRepositoryProvider);
    final links = ref.read(entityLinkRepositoryProvider);
    final lookup = ref.read(entityLookupRepositoryProvider);
    final title = _titleController.text.trim();
    final content = _contentController.text;

    await repository.update(
      widget.noteId,
      title: title.isEmpty ? _untitledNoteFallback : title,
      contentMarkdown: content,
    );
    await syncNoteWikilinks(
      noteRepository: repository,
      entityLinkRepository: links,
      campaignId: widget.campaignId,
      noteId: widget.noteId,
      content: content,
      resolveTitle: (value) => lookup.findByTitle(widget.campaignId, value),
    );
  }

  void _onContentChanged(String text) {
    _scheduleSave();
    final cursor = _contentController.selection.baseOffset;
    setState(() {
      _wikilinkQuery = cursor >= 0
          ? openWikilinkQueryBefore(text, cursor)
          : null;
    });
  }

  void _insertWikilinkCompletion(String title) {
    final text = _contentController.text;
    final cursor = _contentController.selection.baseOffset;
    final upToCursor = text.substring(0, cursor);
    final openIndex = upToCursor.lastIndexOf('[[');
    if (openIndex == -1) return;

    final newText = text.replaceRange(openIndex + 2, cursor, '$title]]');
    final newCursor = openIndex + 2 + title.length + 2;
    _contentController.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newCursor),
    );
    setState(() => _wikilinkQuery = null);
    _contentFocusNode.requestFocus();
    _scheduleSave();
  }

  Future<void> _openWikilink(String title) async {
    await _save();
    if (!mounted) return;
    await openCampaignWikilink(
      context,
      ref,
      widget.campaignId,
      title,
      beforeOpen: () async {
        if (mounted) await _save();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    _untitledNoteFallback = l10n.untitledNote;
    final noteAsync = ref.watch(noteByIdProvider(widget.noteId));

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) _save();
      },
      child: AppScaffold(
        body: noteAsync.when(
          loading: () => AppLoadingState(label: l10n.loadingEllipsis),
          error: (error, stackTrace) =>
              Center(child: Text(l10n.failedToLoadNote(error.toString()))),
          data: (note) {
            if (note == null) {
              return Center(child: Text(l10n.noteNoLongerExists));
            }
            if (!_loadedInitial) {
              _titleController.text = note.title;
              _contentController.text = note.contentMarkdown;
              _loadedInitial = true;
            }
            return _buildEditor(context, l10n, note);
          },
        ),
      ),
    );
  }

  Widget _buildEditor(BuildContext context, AppLocalizations l10n, Note note) {
    final theme = Theme.of(context);
    final compact = MediaQuery.sizeOf(context).width < 600;

    return LayoutBuilder(
      builder: (context, constraints) => Column(
        children: [
          AppBar(
            title: TextField(
              key: const Key('noteTitleField'),
              controller: _titleController,
              style: theme.textTheme.titleMedium,
              decoration: InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: theme.colorScheme.primary),
                ),
                fillColor: theme.scaffoldBackgroundColor,
                isDense: true,
                hintText: l10n.untitledNote,
              ),
              onChanged: (_) => _scheduleSave(),
            ),
            actions: [
              if (!compact) ...[
                IconButton(
                  icon: Icon(
                    note.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                  ),
                  tooltip: note.isPinned ? l10n.unpinTooltip : l10n.pinTooltip,
                  onPressed: () => ref
                      .read(noteRepositoryProvider)
                      .update(widget.noteId, isPinned: !note.isPinned),
                ),
                IconButton(
                  icon: Icon(note.isFavorite ? Icons.star : Icons.star_border),
                  tooltip: note.isFavorite
                      ? l10n.unfavoriteTooltip
                      : l10n.favoriteTooltip,
                  onPressed: () => ref
                      .read(noteRepositoryProvider)
                      .update(widget.noteId, isFavorite: !note.isFavorite),
                ),
              ],
              IconButton(
                icon: Icon(
                  _isPreview ? Icons.edit_outlined : Icons.visibility_outlined,
                ),
                tooltip: _isPreview ? l10n.editTooltip : l10n.previewTooltip,
                onPressed: () => setState(() => _isPreview = !_isPreview),
              ),
              IconButton(
                key: const Key('gmOnlyToggle'),
                icon: Icon(note.gmOnly ? Icons.lock : Icons.lock_open_outlined),
                tooltip: note.gmOnly ? l10n.gmOnlyUnmark : l10n.gmOnlyMark,
                onPressed: () => ref
                    .read(noteRepositoryProvider)
                    .setGmOnly(widget.noteId, !note.gmOnly),
              ),
              if (compact)
                PopupMenuButton<_NoteAction>(
                  onSelected: (action) {
                    switch (action) {
                      case _NoteAction.pin:
                        ref
                            .read(noteRepositoryProvider)
                            .update(widget.noteId, isPinned: !note.isPinned);
                      case _NoteAction.favorite:
                        ref
                            .read(noteRepositoryProvider)
                            .update(
                              widget.noteId,
                              isFavorite: !note.isFavorite,
                            );
                      case _NoteAction.subpage:
                        _newSubpage(note);
                      case _NoteAction.move:
                        _move(note);
                      case _NoteAction.history:
                        context.push(
                          '/campaigns/${widget.campaignId}/history/note/${note.id}',
                        );
                      case _NoteAction.delete:
                        _confirmDelete();
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: _NoteAction.pin,
                      child: Text(
                        note.isPinned ? l10n.unpinTooltip : l10n.pinTooltip,
                      ),
                    ),
                    PopupMenuItem(
                      value: _NoteAction.favorite,
                      child: Text(
                        note.isFavorite
                            ? l10n.unfavoriteTooltip
                            : l10n.favoriteTooltip,
                      ),
                    ),
                    PopupMenuItem(
                      value: _NoteAction.subpage,
                      child: Text(l10n.subpageAdd),
                    ),
                    PopupMenuItem(
                      value: _NoteAction.move,
                      child: Text(l10n.noteMove),
                    ),
                    PopupMenuItem(
                      value: _NoteAction.history,
                      child: Text(l10n.historyTitle),
                    ),
                    PopupMenuItem(
                      value: _NoteAction.delete,
                      child: Text(l10n.deleteNoteTooltip),
                    ),
                  ],
                )
              else
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: l10n.deleteNoteTooltip,
                  onPressed: _confirmDelete,
                ),
              const SizedBox(width: 8),
            ],
          ),
          NoteHierarchyBar(campaignId: widget.campaignId, note: note),
          Expanded(
            child: _isPreview
                ? NotePreview(
                    campaignId: widget.campaignId,
                    content: _contentController.text,
                    onWikilinkTap: _openWikilink,
                  )
                : Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextField(
                      key: const Key('noteContentField'),
                      controller: _contentController,
                      focusNode: _contentFocusNode,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: l10n.writeMarkdownHint,
                      ),
                      maxLines: null,
                      expands: true,
                      textAlignVertical: TextAlignVertical.top,
                      onChanged: _onContentChanged,
                    ),
                  ),
          ),
          if (_wikilinkQuery != null)
            _WikilinkSuggestions(
              campaignId: widget.campaignId,
              query: _wikilinkQuery!,
              excludeNoteId: widget.noteId,
              onSelected: _insertWikilinkCompletion,
            ),
          const Divider(height: 1),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: constraints.maxHeight * 0.45,
            ),
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    EntityTagsEditor(
                      campaignId: widget.campaignId,
                      entityType: EntityTypes.note,
                      entityId: widget.noteId,
                    ),
                    const SizedBox(height: 16),
                    EntityLinksSection(
                      campaignId: widget.campaignId,
                      entityType: EntityTypes.note,
                      entityId: widget.noteId,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _newSubpage(Note parent) async {
    final created = await ref
        .read(noteRepositoryProvider)
        .create(campaignId: widget.campaignId, title: '', parentId: parent.id);
    if (mounted) {
      context.go('/campaigns/${widget.campaignId}/notes/${created.id}');
    }
  }

  Future<void> _move(Note note) async {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.read(noteRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final all =
        ref.read(notesForCampaignProvider(widget.campaignId)).value ?? const [];
    final picked = await showDialog<Object?>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(l10n.noteMove),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, ''),
            child: Text(l10n.noteMoveToTop),
          ),
          for (final n in all.where((n) => n.id != note.id))
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, n.id),
              child: Text(n.title.isEmpty ? l10n.untitledNote : n.title),
            ),
        ],
      ),
    );
    if (picked == null) return;
    try {
      await repo.setParent(note.id, (picked as String).isEmpty ? null : picked);
    } on InvalidNoteParentException {
      messenger.showSnackBar(SnackBar(content: Text(l10n.noteMoveInvalid)));
    }
  }

  Future<void> _confirmDelete() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteNoteTitle),
        content: Text(l10n.deleteNoteContent),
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
      await ref.read(noteRepositoryProvider).delete(widget.noteId);
      if (mounted) context.pop();
    }
  }
}

class _WikilinkSuggestions extends ConsumerWidget {
  const _WikilinkSuggestions({
    required this.campaignId,
    required this.query,
    required this.excludeNoteId,
    required this.onSelected,
  });

  final String campaignId;
  final String query;
  final String excludeNoteId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notesAsync = ref.watch(notesForCampaignProvider(campaignId));
    final matches = (notesAsync.value ?? const [])
        .where((note) => note.id != excludeNoteId)
        .where(
          (note) =>
              query.isEmpty ||
              note.title.toLowerCase().contains(query.toLowerCase()),
        )
        .take(6)
        .toList();

    if (matches.isEmpty) return const SizedBox.shrink();

    return Container(
      constraints: const BoxConstraints(maxHeight: 160),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
      ),
      child: ListView(
        shrinkWrap: true,
        children: [
          for (final note in matches)
            ListTile(
              dense: true,
              leading: const Icon(Icons.description_outlined, size: 18),
              title: Text(note.title),
              onTap: () => onSelected(note.title),
            ),
        ],
      ),
    );
  }
}
