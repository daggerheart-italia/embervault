import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/design_system.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/context_menu_region.dart';
import '../data/environment_providers.dart';
import '../domain/environment.dart';
import 'environment_form_dialog.dart';

class EnvironmentTab extends ConsumerStatefulWidget {
  const EnvironmentTab({super.key, required this.campaignId});

  /// Active campaign id, or `''` if none — see `LibraryScreen`.
  final String campaignId;

  @override
  ConsumerState<EnvironmentTab> createState() => _EnvironmentTabState();
}

class _EnvironmentTabState extends ConsumerState<EnvironmentTab> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final libraryAsync = ref.watch(
      environmentLibraryProvider(widget.campaignId),
    );

    return AppScaffold(
      floatingActionButton: widget.campaignId.isEmpty
          ? null
          : FloatingActionButton(
              tooltip: l10n.newEnvironmentTooltip,
              onPressed: () => showEnvironmentFormDialog(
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
              label: l10n.searchEnvironmentsHint,
              onChanged: (value) =>
                  setState(() => _query = value.trim().toLowerCase()),
            ),
          ),
          Expanded(
            child: libraryAsync.when(
              loading: () => AppLoadingState(label: l10n.loadingEllipsis),
              error: (error, stackTrace) => Center(child: Text('$error')),
              data: (environments) {
                final filtered = _query.isEmpty
                    ? environments
                    : environments
                          .where(
                            (e) =>
                                e.name.toLowerCase().contains(_query) ||
                                e.originalName.toLowerCase().contains(_query),
                          )
                          .toList();
                if (filtered.isEmpty) {
                  return AppEmptyState(
                    icon: Icons.terrain_outlined,
                    title: l10n.noEnvironmentsFound,
                  );
                }
                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) =>
                      EnvironmentLibraryCard(environment: filtered[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class EnvironmentLibraryCard extends ConsumerWidget {
  const EnvironmentLibraryCard({
    super.key,
    required this.environment,
    this.initiallyExpanded = false,
  });

  final Environment environment;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return ContextMenuRegion(
      actions: environment.source != EnvironmentSource.homebrew
          ? const []
          : [
              ContextMenuAction(
                label: l10n.edit,
                icon: Icons.edit_outlined,
                onSelected: () => showEnvironmentFormDialog(
                  context,
                  environment: environment,
                ),
              ),
              ContextMenuAction(
                label: l10n.delete,
                icon: Icons.delete_outline,
                isDestructive: true,
                onSelected: () => ref
                    .read(environmentRepositoryProvider)
                    .delete(environment.id),
              ),
            ],
      child: AppCard(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          expandedAlignment: Alignment.centerLeft,
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          title: Text(environment.name),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                environment.type.isEmpty
                    ? l10n.tierLine(environment.tier)
                    : l10n.tierAndTypeLine(environment.tier, environment.type),
              ),
              if (environment.originalName.isNotEmpty &&
                  environment.originalName != environment.name)
                Text(
                  'ing. ${environment.originalName}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.hintColor,
                  ),
                ),
            ],
          ),
          trailing: environment.source == EnvironmentSource.homebrew
              ? IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: l10n.edit,
                  onPressed: () => showEnvironmentFormDialog(
                    context,
                    environment: environment,
                  ),
                )
              : const Icon(Icons.menu_book_outlined),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            if (environment.description.isNotEmpty) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  environment.description,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              const SizedBox(height: 8),
            ],
            if (environment.impulses.isNotEmpty)
              Text(
                '${l10n.impulsesLabel}: ${environment.impulses}',
                style: theme.textTheme.bodySmall,
              ),
            if (environment.difficulty.isNotEmpty)
              Text(
                '${l10n.difficultyLabel}: ${environment.difficulty}',
                style: theme.textTheme.bodySmall,
              ),
            if (environment.potentialAdversaries.isNotEmpty)
              Text(
                '${l10n.potentialAdversariesLabel}: ${environment.potentialAdversaries}',
                style: theme.textTheme.bodySmall,
              ),
            for (final feat in environment.feats)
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
}
