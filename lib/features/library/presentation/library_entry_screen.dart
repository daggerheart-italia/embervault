import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/design_system.dart';
import '../../adversaries/data/adversary_providers.dart';
import '../../adversaries/presentation/adversary_tab.dart';
import '../../environments/data/environment_providers.dart';
import '../../environments/presentation/environment_tab.dart';
import '../../srd_reference/data/srd_reference_providers.dart';
import '../../srd_reference/presentation/srd_reference_detail.dart';

class LibraryEntryScreen extends ConsumerWidget {
  const LibraryEntryScreen({
    super.key,
    required this.type,
    required this.entryId,
  });
  final String type, entryId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    Widget frame(String title, Widget child) => AppScaffold(
      appBar: AppBar(title: Text(title)),
      body: child,
    );
    Widget missing() => AppEmptyState(
      icon: Icons.menu_book_outlined,
      title: l10n.workspaceNotFound,
    );
    Widget loading() =>
        frame(l10n.libraryTitle, AppLoadingState(label: l10n.loadingEllipsis));
    if (type == 'adversary') {
      return ref
          .watch(adversaryByIdProvider(entryId))
          .when(
            loading: loading,
            error: (_, _) => frame(l10n.libraryTitle, missing()),
            data: (entry) => entry == null
                ? frame(l10n.libraryTitle, missing())
                : frame(
                    entry.name,
                    ListView(
                      children: [
                        AdversaryLibraryCard(
                          adversary: entry,
                          initiallyExpanded: true,
                        ),
                      ],
                    ),
                  ),
          );
    }
    if (type == 'environment') {
      return ref
          .watch(environmentByIdProvider(entryId))
          .when(
            loading: loading,
            error: (_, _) => frame(l10n.libraryTitle, missing()),
            data: (entry) => entry == null
                ? frame(l10n.libraryTitle, missing())
                : frame(
                    entry.name,
                    ListView(
                      children: [
                        EnvironmentLibraryCard(
                          environment: entry,
                          initiallyExpanded: true,
                        ),
                      ],
                    ),
                  ),
          );
    }
    return ref
        .watch(srdReferenceByIdProvider(entryId))
        .when(
          loading: loading,
          error: (_, _) => frame(l10n.libraryTitle, missing()),
          data: (entry) => entry == null
              ? frame(l10n.libraryTitle, missing())
              : frame(
                  entry.name,
                  SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: SrdReferenceDetail(data: entry.data),
                  ),
                ),
        );
  }
}
