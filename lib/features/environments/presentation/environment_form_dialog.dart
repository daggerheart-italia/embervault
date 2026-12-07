import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../data/environment_providers.dart';
import '../domain/environment.dart';

Future<void> showEnvironmentFormDialog(
  BuildContext context, {
  String? campaignId,
  Environment? environment,
}) {
  assert(environment != null || campaignId != null);
  return showDialog(
    context: context,
    builder: (context) => _EnvironmentFormDialog(
      campaignId: campaignId,
      environment: environment,
    ),
  );
}

class _EnvironmentFormDialog extends ConsumerStatefulWidget {
  const _EnvironmentFormDialog({this.campaignId, this.environment});

  final String? campaignId;
  final Environment? environment;

  @override
  ConsumerState<_EnvironmentFormDialog> createState() =>
      _EnvironmentFormDialogState();
}

class _EnvironmentFormDialogState
    extends ConsumerState<_EnvironmentFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(
    text: widget.environment?.name,
  );
  late final _typeController = TextEditingController(
    text: widget.environment?.type,
  );
  late final _tierController = TextEditingController(
    text: '${widget.environment?.tier ?? 1}',
  );
  late final _difficultyController = TextEditingController(
    text: widget.environment?.difficulty,
  );
  late final _descriptionController = TextEditingController(
    text: widget.environment?.description,
  );
  bool _isSaving = false;

  bool get _isEditing => widget.environment != null;

  @override
  void dispose() {
    _nameController.dispose();
    _typeController.dispose();
    _tierController.dispose();
    _difficultyController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final repository = ref.read(environmentRepositoryProvider);
    final tier = int.tryParse(_tierController.text.trim()) ?? 1;

    if (_isEditing) {
      await repository.update(
        widget.environment!.id,
        name: _nameController.text.trim(),
        type: _typeController.text.trim(),
        tier: tier,
        difficulty: _difficultyController.text.trim(),
        description: _descriptionController.text.trim(),
      );
    } else {
      await repository.createHomebrew(
        campaignId: widget.campaignId!,
        name: _nameController.text.trim(),
        type: _typeController.text.trim(),
        tier: tier,
        description: _descriptionController.text.trim(),
      );
    }

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(
        _isEditing ? l10n.editEnvironmentTitle : l10n.newEnvironmentTitle,
      ),
      content: Form(
        key: _formKey,
        child: SizedBox(
          width: 420,
          child: SingleChildScrollView(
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
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _typeController,
                        decoration: InputDecoration(labelText: l10n.typeLabel),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _tierController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: l10n.tierLabel),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _difficultyController,
                  decoration: InputDecoration(labelText: l10n.difficultyLabel),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descriptionController,
                  decoration: InputDecoration(labelText: l10n.descriptionLabel),
                  maxLines: 3,
                  minLines: 2,
                ),
              ],
            ),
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
          child: Text(_isEditing ? l10n.save : l10n.create),
        ),
      ],
    );
  }
}
