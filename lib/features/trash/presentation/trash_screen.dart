import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/db/trash.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/design_system.dart';
import '../../notes/data/note_providers.dart';
import '../../world/data/world_providers.dart';
import '../../world/domain/world_entry.dart';

/// Everything in this campaign's trash (notes and world entries), restorable
/// or deletable for good. Items vanish on their own after 30 days (ADR-015).
class TrashScreen extends ConsumerWidget {
  const TrashScreen({super.key, required this.campaignId});
  final String campaignId;

  Future<void> _purge(
    BuildContext context,
    String title,
    Future<void> Function() purge,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteForeverTitle),
        content: Text(l10n.deleteForeverContent(title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok == true) await purge();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final notes = ref.watch(trashedNotesProvider(campaignId)).value ?? const [];
    final entries =
        ref.watch(trashedWorldEntriesProvider(campaignId)).value ?? const [];
    final noteRepo = ref.read(noteRepositoryProvider);
    final worldRepo = ref.read(worldEntryRepositoryProvider);
    final format = DateFormat.yMMMd(l10n.localeName);

    Widget tile(
      IconData icon,
      String title,
      DateTime? deletedAt,
      Future<void> Function() restore,
      Future<void> Function() purge,
    ) {
      final left = deletedAt == null
          ? Trash.retention.inDays
          : (Trash.retention - DateTime.now().difference(deletedAt)).inDays
                .clamp(0, Trash.retention.inDays);
      return ListTile(
        leading: Icon(icon),
        title: Text(title.isEmpty ? l10n.untitledNote : title),
        subtitle: Text(
          '${deletedAt == null ? '' : '${format.format(deletedAt)} · '}'
          '${l10n.trashDaysLeft(left)}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.restore_from_trash),
              tooltip: l10n.restoreFromTrash,
              onPressed: restore,
            ),
            IconButton(
              icon: const Icon(Icons.delete_forever_outlined),
              tooltip: l10n.deleteForever,
              onPressed: () => _purge(context, title, purge),
            ),
          ],
        ),
      );
    }

    final tiles = <Widget>[
      for (final n in notes)
        tile(
          Icons.description_outlined,
          n.title,
          n.deletedAt,
          () => noteRepo.restore(n.id),
          () => noteRepo.purge(n.id),
        ),
      for (final e in entries)
        tile(
          switch (e.kind) {
            WorldEntryKind.npc => Icons.person_outline,
            WorldEntryKind.place => Icons.place_outlined,
            WorldEntryKind.faction => Icons.groups_outlined,
          },
          e.name,
          e.deletedAt,
          () => worldRepo.restore(e.id),
          () => worldRepo.purge(e.id),
        ),
    ];
    return AppScaffold(
      appBar: AppBar(title: Text(l10n.trashTitle)),
      body: tiles.isEmpty
          ? AppEmptyState(icon: Icons.delete_outline, title: l10n.trashEmpty)
          : ListView(children: tiles),
    );
  }
}
