import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/design_system.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../adversaries/data/adversary_providers.dart';
import '../data/encounter_providers.dart';

/// Search the campaign's adversary library (SRD + homebrew) and add
/// instances to the encounter. Stays open after each add so a GM can drop
/// in several adversaries — e.g. "2x Raider, 1x Hexer" — without reopening
/// the dialog each time.
Future<void> showAdversaryPickerDialog(
  BuildContext context, {
  required String campaignId,
  required String encounterId,
}) {
  return showDialog(
    context: context,
    builder: (context) => _AdversaryPickerDialog(
      campaignId: campaignId,
      encounterId: encounterId,
    ),
  );
}

class _AdversaryPickerDialog extends ConsumerStatefulWidget {
  const _AdversaryPickerDialog({
    required this.campaignId,
    required this.encounterId,
  });

  final String campaignId;
  final String encounterId;

  @override
  ConsumerState<_AdversaryPickerDialog> createState() =>
      _AdversaryPickerDialogState();
}

class _AdversaryPickerDialogState
    extends ConsumerState<_AdversaryPickerDialog> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final libraryAsync = ref.watch(adversaryLibraryProvider(widget.campaignId));

    return AlertDialog(
      title: Text(l10n.addAdversaryTitle),
      content: SizedBox(
        width: 420,
        height: 420,
        child: Column(
          children: [
            TextField(
              autofocus: true,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.searchAdversariesHint,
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
                    return Center(child: Text(l10n.noAdversariesFound));
                  }
                  return ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final adversary = filtered[index];
                      return ListTile(
                        dense: true,
                        title: Text(adversary.name),
                        subtitle: Text(
                          adversary.role.isEmpty
                              ? l10n.tierLine(adversary.tier)
                              : l10n.tierAndRoleLine(
                                  adversary.tier,
                                  adversary.role,
                                ),
                        ),
                        trailing: const Icon(Icons.add_circle_outline),
                        onTap: () => ref
                            .read(encounterRepositoryProvider)
                            .addAdversary(widget.encounterId, adversary.id),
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
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.doneAction),
        ),
      ],
    );
  }
}
