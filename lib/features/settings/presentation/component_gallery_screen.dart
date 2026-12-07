import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/design_system.dart';

/// Kept in the app so every primitive can be inspected with real preferences,
/// keyboard navigation, text scaling and either theme, without mock data.
class ComponentGalleryScreen extends StatelessWidget {
  const ComponentGalleryScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    return AppScaffold(
      appBar: AppBar(title: Text(l10n.componentGalleryTitle)),
      body: ListView(
        padding: AppSpacing.page,
        children: [
          Text('Embervault', style: Theme.of(context).textTheme.headlineLarge),
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.componentGallerySubtitle),
          const SizedBox(height: AppSpacing.xl),
          GlassPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.appearanceTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.lg),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final color in [
                      scheme.primary,
                      scheme.secondary,
                      scheme.tertiary,
                      scheme.error,
                    ])
                      ExcludeSemantics(
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(
                              AppRadii.control,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    FilledButton(onPressed: () {}, child: Text(l10n.save)),
                    OutlinedButton(onPressed: () {}, child: Text(l10n.cancel)),
                    FilledButton(onPressed: null, child: Text(l10n.save)),
                    ActionChip(label: Text(l10n.activeBadge), onPressed: () {}),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                AppSearchField(label: l10n.searchNotesHint),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppCard(
            child: ListTile(
              leading: const Icon(Icons.auto_stories_outlined),
              title: Text(l10n.campaignsTitle),
              subtitle: Text(l10n.noDescription),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {},
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppEmptyState(
            icon: Icons.description_outlined,
            title: l10n.noNotesYet,
          ),
          SizedBox(
            height: 300,
            child: AppLoadingState(label: l10n.loadingEllipsis),
          ),
        ],
      ),
    );
  }
}
