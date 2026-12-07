import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/design_system.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../settings/presentation/locale_controller.dart';
import '../data/srd_reference_providers.dart';
import '../domain/srd_reference_entry.dart';
import 'srd_reference_detail.dart';

/// Search + list for a single SRD reference category (classes, weapons,
/// ...). One of these becomes its own top-level Library tab — see
/// `LibraryScreen`, which flattens every category into one menu instead of
/// nesting a category picker inside a "Reference" tab.
class SrdCategoryTab extends ConsumerStatefulWidget {
  const SrdCategoryTab({super.key, required this.category});

  final String category;

  @override
  ConsumerState<SrdCategoryTab> createState() => _SrdCategoryTabState();
}

class _SrdCategoryTabState extends ConsumerState<SrdCategoryTab> {
  String _query = '';

  /// Matches the translated name and the original English name (ADR-008 §2),
  /// so a GM can search either language.
  bool _matches(SrdReferenceEntry entry) {
    if (entry.name.toLowerCase().contains(_query)) return true;
    final original = entry.data['original'];
    return original is String && original.toLowerCase().contains(_query);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = ref.watch(localeControllerProvider)?.languageCode ?? 'en';
    final entriesAsync = ref.watch(
      srdReferenceByCategoryProvider((widget.category, locale)),
    );

    return AppScaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: AppSearchField(
              label: l10n.searchReferenceHint,
              onChanged: (value) =>
                  setState(() => _query = value.trim().toLowerCase()),
            ),
          ),
          Expanded(
            child: entriesAsync.when(
              loading: () => AppLoadingState(label: l10n.loadingEllipsis),
              error: (error, stackTrace) => Center(child: Text('$error')),
              data: (entries) {
                final filtered = _query.isEmpty
                    ? entries
                    : entries.where(_matches).toList();
                if (filtered.isEmpty) {
                  return AppEmptyState(
                    icon: Icons.menu_book_outlined,
                    title: l10n.noReferenceResults,
                  );
                }
                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) =>
                      _ReferenceCard(entry: filtered[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ReferenceCard extends StatelessWidget {
  const _ReferenceCard({required this.entry});

  final SrdReferenceEntry entry;

  @override
  Widget build(BuildContext context) {
    final original = entry.data['original'];
    final showOriginal =
        original is String && original.isNotEmpty && original != entry.name;

    return AppCard(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ExpansionTile(
        expandedAlignment: Alignment.centerLeft,
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        title: Text(entry.name),
        subtitle: showOriginal ? Text('ing. $original') : null,
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [SrdReferenceDetail(data: entry.data)],
      ),
    );
  }
}
