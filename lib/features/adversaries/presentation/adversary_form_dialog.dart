import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../data/adversary_providers.dart';
import '../domain/adversary.dart';

/// Homebrew create/edit dialog. Covers the fields a GM needs to prep a
/// custom adversary quickly; feats/experience stay editable only via the
/// detail view's raw fields for now (see ARCHITECTURE.md).
Future<void> showAdversaryFormDialog(
  BuildContext context, {
  String? campaignId,
  Adversary? adversary,
}) {
  assert(adversary != null || campaignId != null);
  return showDialog(
    context: context,
    builder: (context) =>
        _AdversaryFormDialog(campaignId: campaignId, adversary: adversary),
  );
}

class _AdversaryFormDialog extends ConsumerStatefulWidget {
  const _AdversaryFormDialog({this.campaignId, this.adversary});

  final String? campaignId;
  final Adversary? adversary;

  @override
  ConsumerState<_AdversaryFormDialog> createState() =>
      _AdversaryFormDialogState();
}

class _AdversaryFormDialogState extends ConsumerState<_AdversaryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(
    text: widget.adversary?.name,
  );
  late final _roleController = TextEditingController(
    text: widget.adversary?.role,
  );
  late final _tierController = TextEditingController(
    text: '${widget.adversary?.tier ?? 1}',
  );
  late final _difficultyController = TextEditingController(
    text: '${widget.adversary?.difficulty ?? 0}',
  );
  late final _hpMaxController = TextEditingController(
    text: '${widget.adversary?.hpMax ?? 0}',
  );
  late final _stressMaxController = TextEditingController(
    text: '${widget.adversary?.stressMax ?? 0}',
  );
  late final _descriptionController = TextEditingController(
    text: widget.adversary?.description,
  );
  bool _isSaving = false;

  bool get _isEditing => widget.adversary != null;

  @override
  void dispose() {
    _nameController.dispose();
    _roleController.dispose();
    _tierController.dispose();
    _difficultyController.dispose();
    _hpMaxController.dispose();
    _stressMaxController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  int _intOr(TextEditingController controller, int fallback) =>
      int.tryParse(controller.text.trim()) ?? fallback;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final repository = ref.read(adversaryRepositoryProvider);

    if (_isEditing) {
      await repository.update(
        widget.adversary!.id,
        name: _nameController.text.trim(),
        role: _roleController.text.trim(),
        tier: _intOr(_tierController, 1),
        difficulty: _intOr(_difficultyController, 0),
        hpMax: _intOr(_hpMaxController, 0),
        stressMax: _intOr(_stressMaxController, 0),
        description: _descriptionController.text.trim(),
      );
    } else {
      await repository.createHomebrew(
        campaignId: widget.campaignId!,
        name: _nameController.text.trim(),
        role: _roleController.text.trim(),
        tier: _intOr(_tierController, 1),
        difficulty: _intOr(_difficultyController, 0),
        hpMax: _intOr(_hpMaxController, 0),
        stressMax: _intOr(_stressMaxController, 0),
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
        _isEditing ? l10n.editAdversaryTitle : l10n.newAdversaryTitle,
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
                        controller: _roleController,
                        decoration: InputDecoration(labelText: l10n.roleLabel),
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
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _difficultyController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: l10n.difficultyLabel,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _hpMaxController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: l10n.hpMaxLabel),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _stressMaxController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: l10n.stressMaxLabel,
                        ),
                      ),
                    ),
                  ],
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
