import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/design_system.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/context_menu_region.dart';
import '../data/adversary_providers.dart';
import '../domain/adversary.dart';
import 'adversary_form_dialog.dart';

class AdversaryTab extends ConsumerStatefulWidget {
  const AdversaryTab({super.key, required this.campaignId});

  /// Active campaign id, or `''` if none — see `LibraryScreen` for why an
  /// empty string is a safe "global only" sentinel here.
  final String campaignId;

  @override
  ConsumerState<AdversaryTab> createState() => _AdversaryTabState();
}

class _AdversaryTabState extends ConsumerState<AdversaryTab> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final libraryAsync = ref.watch(adversaryLibraryProvider(widget.campaignId));

    return AppScaffold(
      floatingActionButton: widget.campaignId.isEmpty
          ? null
          : FloatingActionButton(
              tooltip: l10n.newAdversaryTooltip,
              onPressed: () => showAdversaryFormDialog(
                context,
                campaignId: widget.campaignId,
              ),
              child: const Icon(Icons.add),
            ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: AppSearchField(
              label: l10n.searchAdversariesHint,
              onChanged: (value) =>
                  setState(() => _query = value.trim().toLowerCase()),
            ),
          ),
          Expanded(
            child: libraryAsync.when(
              loading: () => AppLoadingState(label: l10n.loadingEllipsis),
              error: (error, stackTrace) => Center(child: Text('$error')),
              data: (adversaries) {
                final filtered = _query.isEmpty
                    ? adversaries
                    : adversaries
                          .where(
                            (a) =>
                                a.name.toLowerCase().contains(_query) ||
                                a.originalName.toLowerCase().contains(_query),
                          )
                          .toList();
                if (filtered.isEmpty) {
                  return AppEmptyState(
                    icon: Icons.shield_outlined,
                    title: l10n.noAdversariesFound,
                  );
                }
                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) =>
                      AdversaryLibraryCard(adversary: filtered[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class AdversaryLibraryCard extends ConsumerWidget {
  const AdversaryLibraryCard({
    super.key,
    required this.adversary,
    this.initiallyExpanded = false,
  });

  final Adversary adversary;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return ContextMenuRegion(
      actions: adversary.source != AdversarySource.homebrew
          ? const []
          : [
              ContextMenuAction(
                label: l10n.edit,
                icon: Icons.edit_outlined,
                onSelected: () =>
                    showAdversaryFormDialog(context, adversary: adversary),
              ),
              ContextMenuAction(
                label: l10n.delete,
                icon: Icons.delete_outline,
                isDestructive: true,
                onSelected: () =>
                    ref.read(adversaryRepositoryProvider).delete(adversary.id),
              ),
            ],
      child: AppCard(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          // ExpansionTile centers its expanded children by default — without
          // these two, every line below (stats, motives, feats) renders
          // centered instead of left-aligned like a real stat block.
          expandedAlignment: Alignment.centerLeft,
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          title: Text(adversary.name),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                adversary.role.isEmpty
                    ? l10n.tierLine(adversary.tier)
                    : l10n.tierAndRoleLine(adversary.tier, adversary.role),
              ),
              if (adversary.originalName.isNotEmpty &&
                  adversary.originalName != adversary.name)
                Text(
                  'ing. ${adversary.originalName}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.hintColor,
                  ),
                ),
            ],
          ),
          trailing: adversary.source == AdversarySource.homebrew
              ? IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: l10n.edit,
                  onPressed: () =>
                      showAdversaryFormDialog(context, adversary: adversary),
                )
              : const Icon(Icons.menu_book_outlined),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            if (adversary.description.isNotEmpty) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  adversary.description,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              const SizedBox(height: 8),
            ],
            Wrap(
              spacing: 16,
              runSpacing: 4,
              children: [
                _stat(l10n.difficultyLabel, '${adversary.difficulty}'),
                if (adversary.thresholds.isNotEmpty)
                  _stat(l10n.thresholdsLabel, adversary.thresholds),
                _stat(l10n.hpMaxLabel, '${adversary.hpMax}'),
                _stat(l10n.stressMaxLabel, '${adversary.stressMax}'),
                if (adversary.attackName.isNotEmpty)
                  _stat(
                    l10n.attackLabel,
                    '${adversary.attackName} (${adversary.attackModifier}) — ${adversary.attackRange} — ${adversary.damage}',
                  ),
              ],
            ),
            if (adversary.motivesAndTactics.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                '${l10n.motivesAndTacticsLabel}: ${adversary.motivesAndTactics}',
                style: theme.textTheme.bodySmall,
              ),
            ],
            for (final feat in adversary.feats)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(feat.name, style: theme.textTheme.labelLarge),
                    Text(feat.text, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, String value) {
    return Builder(
      builder: (context) {
        final theme = Theme.of(context);
        return Text.rich(
          TextSpan(
            children: [
              TextSpan(text: '$label: ', style: theme.textTheme.labelMedium),
              TextSpan(text: value, style: theme.textTheme.bodySmall),
            ],
          ),
        );
      },
    );
  }
}
