import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/design_system.dart';
import '../../notes/presentation/entity_tags_editor.dart';
import '../../notes/presentation/note_preview.dart';
import '../../entity_links/presentation/entity_links_section.dart';
import '../../entity_links/presentation/entity_wikilink.dart';
import '../../attachments/presentation/attachment_picker.dart';
import '../domain/world_entry.dart';
import '../data/world_providers.dart';
import 'world_metadata_dialogs.dart';

class WorldCardBody extends ConsumerWidget {
  const WorldCardBody({super.key, required this.entry});
  final WorldEntry entry;
  Future<void> _property(
    BuildContext context,
    WidgetRef ref, [
    WorldProperty? property,
  ]) async {
    final repository = ref.read(worldEntryRepositoryProvider);
    final result = await editWorldProperty(context, property: property);
    if (result != null) await repository.putProperty(entry.id, result);
  }

  Future<void> _block(
    BuildContext context,
    WidgetRef ref, [
    WorldBlock? block,
  ]) async {
    final repository = ref.read(worldEntryRepositoryProvider);
    final result = await editWorldBlock(context, block: block);
    if (result != null) await repository.putBlock(entry.id, result);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final repository = ref.read(worldEntryRepositoryProvider);
    Widget heading(String label, String key, VoidCallback add) => Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(label, style: Theme.of(context).textTheme.titleMedium),
          ),
        ),
        IconButton(
          key: ValueKey(key),
          tooltip: label == l.worldPropertiesTitle
              ? l.worldAddProperty
              : l.worldAddBlock,
          onPressed: add,
          icon: const Icon(Icons.add),
        ),
      ],
    );
    String valueText(WorldProperty property) => switch (property.type) {
      WorldPropertyType.flag =>
        property.value == true ? l.worldValueYes : l.worldValueNo,
      WorldPropertyType.date => DateFormat.yMMMd(
        l.localeName,
      ).format(DateTime.parse(property.value as String)),
      WorldPropertyType.number => NumberFormat.decimalPattern(
        l.localeName,
      ).format(property.value),
      _ => property.value.toString(),
    };
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AttachmentPicker(
          campaignId: entry.campaignId,
          ownerType: entry.kind.entityType,
          ownerId: entry.id,
          role: 'portrait',
          aspectRatio: 1,
          width: 160,
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: NotePreview(
              content: entry.description.isEmpty
                  ? l.noDescription
                  : entry.description,
              scrollable: false,
              campaignId: entry.campaignId,
              onWikilinkTap: (title) =>
                  openCampaignWikilink(context, ref, entry.campaignId, title),
            ),
          ),
        ),
        const SizedBox(height: 16),
        EntityTagsEditor(
          campaignId: entry.campaignId,
          entityType: entry.entityType,
          entityId: entry.id,
        ),
        heading(
          l.worldPropertiesTitle,
          'worldAddProperty',
          () => _property(context, ref),
        ),
        for (final property in entry.properties)
          AppCard(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text(property.name),
              subtitle: Text(valueText(property)),
              trailing: PopupMenuButton<String>(
                onSelected: (action) async {
                  if (action == 'edit') {
                    await _property(context, ref, property);
                  } else if (await confirmWorldFieldDelete(
                    context,
                    property.name,
                  )) {
                    await repository.removeProperty(entry.id, property.id);
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'edit', child: Text(l.edit)),
                  PopupMenuItem(value: 'delete', child: Text(l.delete)),
                ],
              ),
            ),
          ),
        heading(
          l.worldBlocksTitle,
          'worldAddBlock',
          () => _block(context, ref),
        ),
        for (var index = 0; index < entry.blocks.length; index++)
          AppCard(
            key: ValueKey(entry.blocks[index].id),
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          entry.blocks[index].title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      PopupMenuButton<String>(
                        onSelected: (action) async {
                          final block = entry.blocks[index];
                          if (action == 'edit') {
                            await _block(context, ref, block);
                          } else if (action == 'delete') {
                            if (await confirmWorldFieldDelete(
                              context,
                              block.title,
                            )) {
                              await repository.removeBlock(entry.id, block.id);
                            }
                          } else {
                            final ids = entry.blocks.map((b) => b.id).toList();
                            final other = action == 'up'
                                ? index - 1
                                : index + 1;
                            if (other >= 0 && other < ids.length) {
                              final old = ids[index];
                              ids[index] = ids[other];
                              ids[other] = old;
                              await repository.reorderBlocks(entry.id, ids);
                            }
                          }
                        },
                        itemBuilder: (_) => [
                          PopupMenuItem(value: 'edit', child: Text(l.edit)),
                          if (index > 0)
                            PopupMenuItem(
                              value: 'up',
                              child: Text(l.worldMoveUp),
                            ),
                          if (index < entry.blocks.length - 1)
                            PopupMenuItem(
                              value: 'down',
                              child: Text(l.worldMoveDown),
                            ),
                          PopupMenuItem(value: 'delete', child: Text(l.delete)),
                        ],
                      ),
                    ],
                  ),
                  NotePreview(
                    content: entry.blocks[index].content,
                    scrollable: false,
                    campaignId: entry.campaignId,
                    onWikilinkTap: (title) => openCampaignWikilink(
                      context,
                      ref,
                      entry.campaignId,
                      title,
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 16),
        EntityLinksSection(
          campaignId: entry.campaignId,
          entityType: entry.entityType,
          entityId: entry.id,
        ),
      ],
    );
  }
}
