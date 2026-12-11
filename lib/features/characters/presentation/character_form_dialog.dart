import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/entity_types.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../attachments/presentation/attachment_picker.dart';
import '../data/character_providers.dart';
import '../domain/character.dart';

/// Shows the create/edit character dialog. Pass [character] to edit, omit
/// it (and [campaignId]) to create a new one.
Future<void> showCharacterFormDialog(
  BuildContext context, {
  String? campaignId,
  Character? character,
}) {
  assert(character != null || campaignId != null);
  return showDialog(
    context: context,
    builder: (context) =>
        _CharacterFormDialog(campaignId: campaignId, character: character),
  );
}

class _CharacterFormDialog extends ConsumerStatefulWidget {
  const _CharacterFormDialog({this.campaignId, this.character});

  final String? campaignId;
  final Character? character;

  @override
  ConsumerState<_CharacterFormDialog> createState() =>
      _CharacterFormDialogState();
}

class _CharacterFormDialogState extends ConsumerState<_CharacterFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(
    text: widget.character?.name,
  );
  late final _classController = TextEditingController(
    text: widget.character?.className,
  );
  late final _levelController = TextEditingController(
    text: '${widget.character?.level ?? 1}',
  );
  late final _hpMaxController = TextEditingController(
    text: '${widget.character?.hpMax ?? 0}',
  );
  late final _stressMaxController = TextEditingController(
    text: '${widget.character?.stressMax ?? 0}',
  );
  late final _armorMaxController = TextEditingController(
    text: '${widget.character?.armorMax ?? 0}',
  );
  late final _hopeController = TextEditingController(
    text: '${widget.character?.hope ?? 0}',
  );
  bool _isSaving = false;

  bool get _isEditing => widget.character != null;

  @override
  void dispose() {
    _nameController.dispose();
    _classController.dispose();
    _levelController.dispose();
    _hpMaxController.dispose();
    _stressMaxController.dispose();
    _armorMaxController.dispose();
    _hopeController.dispose();
    super.dispose();
  }

  int _intOr(TextEditingController controller, int fallback) =>
      int.tryParse(controller.text.trim()) ?? fallback;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final repository = ref.read(characterRepositoryProvider);

    if (_isEditing) {
      await repository.update(
        widget.character!.id,
        name: _nameController.text.trim(),
        className: _classController.text.trim(),
        level: _intOr(_levelController, 1),
        hpMax: _intOr(_hpMaxController, 0),
        stressMax: _intOr(_stressMaxController, 0),
        armorMax: _intOr(_armorMaxController, 0),
      );
    } else {
      await repository.create(
        campaignId: widget.campaignId!,
        name: _nameController.text.trim(),
        className: _classController.text.trim(),
        level: _intOr(_levelController, 1),
        hpMax: _intOr(_hpMaxController, 0),
        stressMax: _intOr(_stressMaxController, 0),
        armorMax: _intOr(_armorMaxController, 0),
        hope: _intOr(_hopeController, 0),
      );
    }

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(
        _isEditing ? l10n.editCharacterTitle : l10n.newCharacterTitle,
      ),
      content: Form(
        key: _formKey,
        child: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_isEditing) ...[
                  AttachmentPicker(
                    campaignId: widget.character!.campaignId,
                    ownerType: EntityTypes.character,
                    ownerId: widget.character!.id,
                    role: 'portrait',
                    aspectRatio: 1,
                    width: 120,
                  ),
                  const SizedBox(height: 12),
                ],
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
                        controller: _classController,
                        decoration: InputDecoration(labelText: l10n.classLabel),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _levelController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: l10n.levelLabel),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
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
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _armorMaxController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: l10n.armorMaxLabel,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _hopeController,
                        keyboardType: TextInputType.number,
                        enabled: !_isEditing,
                        decoration: InputDecoration(labelText: l10n.hopeLabel),
                      ),
                    ),
                  ],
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
