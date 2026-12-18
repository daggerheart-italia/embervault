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
  String? _role, _source;
  int? _tier;
  final _adding = <String>{};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final libraryAsync = ref.watch(adversaryLibraryProvider(widget.campaignId));

    return AlertDialog(
      title: Text(l10n.addAdversaryTitle),
      content: SizedBox(
        width: 600,
        height: (MediaQuery.sizeOf(context).height * 0.62).clamp(300, 600),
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
            if (libraryAsync.value case final library?) Wrap(spacing: 8, runSpacing: 8, children: [
              SizedBox(width: 160, child: DropdownButtonFormField<String>(
                initialValue: library.any((a) => a.role == _role) ? _role : null,
                isExpanded: true, decoration: InputDecoration(labelText: l10n.roleLabel),
                items: [DropdownMenuItem(value: null, child: Text(l10n.encounterBoardAllRoles)),
                  for (final role in (library.map((a) => a.role).where((role) => role.isNotEmpty).toSet().toList()..sort()))
                    DropdownMenuItem(value: role, child: Text(role, overflow: TextOverflow.ellipsis))],
                onChanged: (value) => setState(() => _role = value))),
              SizedBox(width: 140, child: DropdownButtonFormField<int>(initialValue: _tier,
                isExpanded: true, decoration: InputDecoration(labelText: l10n.tierLabel),
                items: [DropdownMenuItem(value: null, child: Text(l10n.encounterBoardAllTiers)),
                  for (final tier in [1,2,3,4]) DropdownMenuItem(value: tier, child: Text('$tier'))],
                onChanged: (value) => setState(() => _tier = value))),
              SizedBox(width: 160, child: DropdownButtonFormField<String>(
                initialValue: library.any((a) => a.sourceBook == _source) ? _source : null,
                isExpanded: true, decoration: InputDecoration(labelText: l10n.fieldSource),
                items: [DropdownMenuItem(value: null, child: Text(l10n.encounterBoardAllSources)),
                  for (final source in (library.map((a) => a.sourceBook).toSet().toList()..sort()))
                    DropdownMenuItem(value: source, child: Text(source, overflow: TextOverflow.ellipsis))],
                onChanged: (value) => setState(() => _source = value))),
            ]),
            const SizedBox(height: 8),
            Expanded(
              child: libraryAsync.when(
                loading: () => AppLoadingState(label: l10n.loadingEllipsis),
                error: (error, stackTrace) => Center(child: Text('$error')),
                data: (adversaries) {
                  final role = adversaries.any((a) => a.role == _role) ? _role : null;
                  final source = adversaries.any((a) => a.sourceBook == _source) ? _source : null;
                  final filtered = adversaries.where((a) => !a.isArchived &&
                    (role == null || a.role == role) && (_tier == null || a.tier == _tier) &&
                    (source == null || a.sourceBook == source) &&
                    (_query.isEmpty || a.name.toLowerCase().contains(_query) || a.originalName.toLowerCase().contains(_query))).toList();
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
                        enabled: !_adding.contains(adversary.id),
                        onTap: () async {
                          setState(() => _adding.add(adversary.id));
                          final repository = ref.read(encounterRepositoryProvider);
                          try { await repository.addAdversary(widget.encounterId, adversary.id); }
                          catch (_) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.encounterBoardActionFailed))); }
                          finally { if (mounted) setState(() => _adding.remove(adversary.id)); }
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
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.doneAction),
        ),
      ],
    );
  }
}
