import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/entity_types.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../attachments/presentation/attachment_picker.dart';
import '../data/campaign_providers.dart';
import '../domain/campaign.dart';

/// Shows the create/edit campaign dialog. Pass [campaign] to edit, omit it
/// to create a new one.
Future<void> showCampaignFormDialog(
  BuildContext context, {
  Campaign? campaign,
}) {
  return showDialog(
    context: context,
    builder: (context) => _CampaignFormDialog(campaign: campaign),
  );
}

class _CampaignFormDialog extends ConsumerStatefulWidget {
  const _CampaignFormDialog({this.campaign});

  final Campaign? campaign;

  @override
  ConsumerState<_CampaignFormDialog> createState() =>
      _CampaignFormDialogState();
}

class _CampaignFormDialogState extends ConsumerState<_CampaignFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(
    text: widget.campaign?.name,
  );
  late final _descriptionController = TextEditingController(
    text: widget.campaign?.description,
  );
  bool _isSaving = false;

  bool get _isEditing => widget.campaign != null;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final repository = ref.read(campaignRepositoryProvider);
    final name = _nameController.text.trim();
    final description = _descriptionController.text.trim();

    if (_isEditing) {
      await repository.update(
        widget.campaign!.id,
        name: name,
        description: description,
      );
    } else {
      await repository.create(name: name, description: description);
    }

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(_isEditing ? l10n.editCampaignTitle : l10n.newCampaignTitle),
      content: Form(
        key: _formKey,
        child: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_isEditing) ...[
                AttachmentPicker(
                  campaignId: widget.campaign!.id,
                  ownerType: EntityTypes.campaign,
                  ownerId: widget.campaign!.id,
                  role: 'banner',
                  aspectRatio: 16 / 9,
                ),
                const SizedBox(height: 12),
              ],
              TextFormField(
                controller: _nameController,
                autofocus: true,
                decoration: InputDecoration(labelText: l10n.nameLabel),
                textInputAction: TextInputAction.next,
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? l10n.nameRequired
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(labelText: l10n.descriptionLabel),
                maxLines: 4,
                minLines: 2,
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
          child: Text(_isEditing ? l10n.save : l10n.create),
        ),
      ],
    );
  }
}
