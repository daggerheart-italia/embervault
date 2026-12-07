import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../data/countdown_providers.dart';
import '../domain/countdown.dart';

Future<void> showCountdownFormDialog(
  BuildContext context, {
  required String campaignId,
  String? sessionId,
}) {
  return showDialog(
    context: context,
    builder: (context) =>
        _CountdownFormDialog(campaignId: campaignId, sessionId: sessionId),
  );
}

class _CountdownFormDialog extends ConsumerStatefulWidget {
  const _CountdownFormDialog({required this.campaignId, this.sessionId});

  final String campaignId;
  final String? sessionId;

  @override
  ConsumerState<_CountdownFormDialog> createState() =>
      _CountdownFormDialogState();
}

class _CountdownFormDialogState extends ConsumerState<_CountdownFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _maxController = TextEditingController(text: '6');
  CountdownType _type = CountdownType.numeric;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _maxController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    await ref
        .read(countdownRepositoryProvider)
        .create(
          campaignId: widget.campaignId,
          sessionId: widget.sessionId,
          name: _nameController.text.trim(),
          type: _type,
          maxValue: int.tryParse(_maxController.text.trim()) ?? 1,
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.newCountdownTitle),
      content: Form(
        key: _formKey,
        child: SizedBox(
          width: 380,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                autofocus: true,
                decoration: InputDecoration(labelText: l10n.nameLabel),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? l10n.nameRequired
                    : null,
              ),
              const SizedBox(height: 12),
              // Stacked rather than a two-column Row: the dropdown item text
              // is translated (e.g. Italian "A segmenti" is longer than
              // "Segmented") and a narrow half-width Row overflowed with it.
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<CountdownType>(
                    initialValue: _type,
                    decoration: InputDecoration(
                      labelText: l10n.countdownTypeLabel,
                    ),
                    items: [
                      DropdownMenuItem(
                        value: CountdownType.numeric,
                        child: Text(l10n.countdownTypeNumeric),
                      ),
                      DropdownMenuItem(
                        value: CountdownType.segmented,
                        child: Text(l10n.countdownTypeSegmented),
                      ),
                    ],
                    onChanged: (value) => setState(() => _type = value!),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _maxController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.countdownMaxLabel,
                    ),
                    validator: (value) =>
                        (int.tryParse(value?.trim() ?? '') ?? 0) < 1
                        ? l10n.countdownMaxInvalid
                        : null,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _submit,
          child: Text(l10n.create),
        ),
      ],
    );
  }
}
