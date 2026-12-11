import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/db/app_database.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/design_system.dart';
import '../../entity_links/data/entity_link_providers.dart';
import '../data/revision_providers.dart';
import '../domain/line_diff.dart';

/// Saved versions of a note or world entry, with a line diff of the chosen
/// version against the current text and a restore action (ADR-015).
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({
    super.key,
    required this.ownerType,
    required this.ownerId,
  });
  final String ownerType, ownerId;

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  String? _selectedId;

  Future<void> _restore(RevisionRow revision) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    await restoreRevision(ref, revision);
    messenger.showSnackBar(SnackBar(content: Text(l10n.historyRestored)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final key = (type: widget.ownerType, id: widget.ownerId);
    final revisions = ref.watch(revisionsProvider(key));
    final current = ref
        .watch(_currentProvider((type: widget.ownerType, id: widget.ownerId)))
        .value;
    return AppScaffold(
      appBar: AppBar(title: Text(l10n.historyTitle)),
      body: revisions.when(
        loading: () => AppLoadingState(label: l10n.loadingEllipsis),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) {
          if (list.isEmpty) {
            return AppEmptyState(icon: Icons.history, title: l10n.historyEmpty);
          }
          final selected =
              list.where((r) => r.id == _selectedId).firstOrNull ?? list.first;
          final format = DateFormat.yMMMd(l10n.localeName).add_Hm();
          final list0 = ListView(
            children: [
              for (final r in list)
                ListTile(
                  selected: r.id == selected.id,
                  leading: const Icon(Icons.history),
                  title: Text(
                    r.title.isEmpty ? l10n.untitledNote : r.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(format.format(r.createdAt)),
                  onTap: () => setState(() => _selectedId = r.id),
                ),
            ],
          );
          final diff = _DiffView(
            revision: selected,
            currentTitle: current?.name,
            currentContent: current?.description,
            onRestore: () => _restore(selected),
          );
          return LayoutBuilder(
            builder: (context, c) => c.maxWidth >= 700
                ? Row(
                    children: [
                      SizedBox(width: 280, child: list0),
                      const VerticalDivider(width: 1),
                      Expanded(child: diff),
                    ],
                  )
                : Column(
                    children: [
                      SizedBox(height: 160, child: list0),
                      const Divider(height: 1),
                      Expanded(child: diff),
                    ],
                  ),
          );
        },
      ),
    );
  }
}

final _currentProvider = FutureProvider.autoDispose
    .family<({String name, String description})?, ({String type, String id})>((
      ref,
      k,
    ) async {
      final found = await ref
          .watch(entityLookupRepositoryProvider)
          .lookup(k.type, k.id);
      return found == null
          ? null
          : (name: found.name, description: found.description);
    });

class _DiffView extends StatelessWidget {
  const _DiffView({
    required this.revision,
    required this.currentTitle,
    required this.currentContent,
    required this.onRestore,
  });

  final RevisionRow revision;
  final String? currentTitle, currentContent;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    // Diff from the current text to the chosen version: '+' lines (green)
    // are what restoring brings back, '-' lines (red) what it removes.
    final lines = diffLines(currentContent ?? '', revision.contentMarkdown);
    final unchanged =
        currentContent == revision.contentMarkdown &&
        currentTitle == revision.title;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  unchanged ? l10n.historyIdentical : l10n.revisionDiffHint,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              FilledButton.icon(
                icon: const Icon(Icons.restore),
                label: Text(l10n.historyRestore),
                onPressed: unchanged ? null : onRestore,
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              if (currentTitle != null && currentTitle != revision.title)
                Text(
                  '${revision.title}  ←  $currentTitle',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              for (final line in lines)
                Container(
                  color: switch (line.op) {
                    DiffOp.same => null,
                    DiffOp.added => scheme.primaryContainer,
                    DiffOp.removed => scheme.errorContainer,
                  },
                  padding: const EdgeInsets.symmetric(
                    vertical: 2,
                    horizontal: 4,
                  ),
                  child: Text(
                    '${switch (line.op) {
                      DiffOp.same => '  ',
                      DiffOp.added => '+ ',
                      DiffOp.removed => '- ',
                    }}${line.text}',
                    style: const TextStyle(fontFamily: 'monospace'),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
