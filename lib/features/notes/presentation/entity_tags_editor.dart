import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../tags/data/tag_providers.dart';

/// Chip-based tag editor for a single (entityType, entityId). Reusable
/// beyond Notes — NPCs, Locations etc. will use the same widget once they
/// exist.
class EntityTagsEditor extends ConsumerStatefulWidget {
  const EntityTagsEditor({
    super.key,
    required this.campaignId,
    required this.entityType,
    required this.entityId,
  });

  final String campaignId;
  final String entityType;
  final String entityId;

  @override
  ConsumerState<EntityTagsEditor> createState() => _EntityTagsEditorState();
}

class _EntityTagsEditorState extends ConsumerState<EntityTagsEditor> {
  final _inputController = TextEditingController();
  bool _isAdding = false;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  Future<void> _addTag(List<String> current, String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _inputController.clear();
    setState(() => _isAdding = false);
    await ref
        .read(tagRepositoryProvider)
        .setTagsForEntity(
          campaignId: widget.campaignId,
          entityType: widget.entityType,
          entityId: widget.entityId,
          tagNames: [...current, trimmed],
        );
  }

  Future<void> _removeTag(List<String> current, String name) async {
    await ref
        .read(tagRepositoryProvider)
        .setTagsForEntity(
          campaignId: widget.campaignId,
          entityType: widget.entityType,
          entityId: widget.entityId,
          tagNames: current.where((tag) => tag != name).toList(),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final entityTagsAsync = ref.watch(
      entityTagsProvider((widget.entityType, widget.entityId)),
    );
    final campaignTagsAsync = ref.watch(
      campaignTagsProvider(widget.campaignId),
    );

    final currentNames =
        entityTagsAsync.value?.map((tag) => tag.name).toList() ?? const [];

    final suggestions = (campaignTagsAsync.value ?? const [])
        .map((tag) => tag.name)
        .where((name) => !currentNames.contains(name))
        .where(
          (name) =>
              _inputController.text.isEmpty ||
              name.toLowerCase().contains(_inputController.text.toLowerCase()),
        )
        .take(5)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final name in currentNames)
              Chip(
                label: Text(name),
                onDeleted: () => _removeTag(currentNames, name),
              ),
            ActionChip(
              avatar: const Icon(Icons.add, size: 16),
              label: Text(_isAdding ? '' : l10n.addTagAction),
              onPressed: () => setState(() => _isAdding = true),
            ),
          ],
        ),
        if (_isAdding) ...[
          const SizedBox(height: 8),
          TextField(
            key: const Key('tagInputField'),
            controller: _inputController,
            autofocus: true,
            decoration: InputDecoration(
              isDense: true,
              hintText: l10n.tagNameHint,
            ),
            onChanged: (_) => setState(() {}),
            onSubmitted: (value) => _addTag(currentNames, value),
          ),
          if (suggestions.isNotEmpty)
            Wrap(
              spacing: 6,
              children: [
                for (final suggestion in suggestions)
                  ActionChip(
                    label: Text(suggestion),
                    onPressed: () => _addTag(currentNames, suggestion),
                  ),
              ],
            ),
        ],
      ],
    );
  }
}
