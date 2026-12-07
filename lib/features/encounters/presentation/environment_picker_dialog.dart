import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/design_system.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../environments/data/environment_providers.dart';
import '../data/encounter_providers.dart';

/// Single-select: picking an environment (or "None") sets it immediately
/// and closes, unlike the adversary picker which stays open for adding
/// several.
Future<void> showEnvironmentPickerDialog(
  BuildContext context, {
  required String campaignId,
  required String encounterId,
}) {
  return showDialog(
    context: context,
    builder: (context) => _EnvironmentPickerDialog(
      campaignId: campaignId,
      encounterId: encounterId,
    ),
  );
}

class _EnvironmentPickerDialog extends ConsumerStatefulWidget {
  const _EnvironmentPickerDialog({
    required this.campaignId,
    required this.encounterId,
  });

  final String campaignId;
  final String encounterId;

  @override
  ConsumerState<_EnvironmentPickerDialog> createState() =>
      _EnvironmentPickerDialogState();
}

class _EnvironmentPickerDialogState
    extends ConsumerState<_EnvironmentPickerDialog> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final libraryAsync = ref.watch(
      environmentLibraryProvider(widget.campaignId),
    );

    return AlertDialog(
      title: Text(l10n.selectEnvironmentTitle),
      content: SizedBox(
        width: 420,
        height: 420,
        child: Column(
          children: [
            TextField(
              autofocus: true,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.searchEnvironmentsHint,
                isDense: true,
              ),
              onChanged: (value) =>
                  setState(() => _query = value.trim().toLowerCase()),
            ),
            const SizedBox(height: 12),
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
                    return Center(child: Text(l10n.noEnvironmentsFound));
                  }
                  return ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final environment = filtered[index];
                      return ListTile(
                        dense: true,
                        title: Text(environment.name),
                        subtitle: environment.type.isEmpty
                            ? Text(l10n.tierLine(environment.tier))
                            : Text(
                                l10n.tierAndTypeLine(
                                  environment.tier,
                                  environment.type,
                                ),
                              ),
                        onTap: () {
                          ref
                              .read(encounterRepositoryProvider)
                              .setEnvironment(
                                widget.encounterId,
                                environment.id,
                              );
                          Navigator.of(context).pop();
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            ref
                .read(encounterRepositoryProvider)
                .setEnvironment(widget.encounterId, null);
            Navigator.of(context).pop();
          },
          child: Text(l10n.clearSelectionAction),
        ),
      ],
    );
  }
}
