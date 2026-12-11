import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../data/note_providers.dart';
import '../domain/note.dart';

/// Breadcrumb (ancestors) and subpages of a note, shown above its editor.
/// Renders nothing for a top-level note without children.
class NoteHierarchyBar extends ConsumerWidget {
  const NoteHierarchyBar({
    super.key,
    required this.campaignId,
    required this.note,
  });
  final String campaignId;
  final Note note;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final all =
        ref.watch(notesForCampaignProvider(campaignId)).value ?? const [];
    final byId = {for (final n in all) n.id: n};
    final ancestors = <Note>[];
    var parent = byId[note.parentId];
    // The repository forbids cycles; the length cap only guards bad data.
    while (parent != null && ancestors.length < 10) {
      ancestors.insert(0, parent);
      parent = byId[parent.parentId];
    }
    final children = all.where((n) => n.parentId == note.id).toList();
    if (ancestors.isEmpty && children.isEmpty) return const SizedBox.shrink();

    String name(Note n) => n.title.isEmpty ? l10n.untitledNote : n.title;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (ancestors.isNotEmpty)
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final a in ancestors) ...[
                  TextButton(
                    onPressed: () =>
                        context.go('/campaigns/$campaignId/notes/${a.id}'),
                    child: Text(name(a)),
                  ),
                  const Icon(Icons.chevron_right, size: 16),
                ],
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(name(note)),
                ),
              ],
            ),
          if (children.isNotEmpty)
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(l10n.subpagesTitle),
                for (final c in children)
                  ActionChip(
                    label: Text(name(c)),
                    onPressed: () =>
                        context.go('/campaigns/$campaignId/notes/${c.id}'),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
