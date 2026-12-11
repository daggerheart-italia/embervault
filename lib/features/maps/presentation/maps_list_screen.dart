import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../../core/constants/entity_types.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/design_system.dart';
import '../../attachments/data/attachment_providers.dart';
import '../../attachments/data/attachment_service.dart';
import '../data/map_providers.dart';

class MapsListScreen extends ConsumerWidget {
  const MapsListScreen({super.key, required this.campaignId});
  final String campaignId;

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final repo = ref.read(mapRepositoryProvider);
    final service = await ref.read(attachmentServiceProvider.future);
    final picked = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: attachmentExtensions.toList(),
    );
    final path = picked.isEmpty ? null : picked.first.path;
    if (path == null || !context.mounted) return;
    final name = await _askName(context, p.basenameWithoutExtension(path));
    if (name == null) return;
    final map = await repo.createMap(campaignId, name);
    try {
      await service.put(
        campaignId: campaignId,
        ownerType: EntityTypes.map,
        ownerId: map.id,
        role: 'base',
        extension: p.extension(path),
        bytes: await File(path).readAsBytes(),
      );
    } on InvalidAttachmentException {
      await repo.deleteMap(map.id, service);
      messenger.showSnackBar(SnackBar(content: Text(l10n.attachmentInvalid)));
    }
  }

  Future<String?> _askName(BuildContext context, String initial) {
    final l10n = AppLocalizations.of(context)!;
    final c = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.mapNameTitle),
        content: TextField(
          controller: c,
          autofocus: true,
          decoration: InputDecoration(labelText: l10n.nameLabel),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              final v = c.text.trim();
              if (v.isNotEmpty) Navigator.pop(context, v);
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final maps = ref.watch(mapsProvider(campaignId));
    return AppScaffold(
      appBar: AppBar(
        title: Text(l10n.mapsTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: l10n.newMapTooltip,
            onPressed: () => _create(context, ref),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: maps.when(
        loading: () => AppLoadingState(label: l10n.loadingEllipsis),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) => list.isEmpty
            ? AppEmptyState(icon: Icons.map_outlined, title: l10n.noMapsYet)
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, i) => AppListTile(
                  leading: const Icon(Icons.map_outlined),
                  title: Text(list[i].name),
                  onTap: () =>
                      context.push('/campaigns/$campaignId/maps/${list[i].id}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: l10n.delete,
                    onPressed: () async => ref
                        .read(mapRepositoryProvider)
                        .deleteMap(
                          list[i].id,
                          await ref.read(attachmentServiceProvider.future),
                        ),
                  ),
                ),
              ),
      ),
    );
  }
}
