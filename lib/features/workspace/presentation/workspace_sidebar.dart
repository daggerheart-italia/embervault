import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/design_system.dart';
import '../../../shared/widgets/owned_dialog.dart';
import '../domain/workspace_layout.dart';
import '../data/workspace_catalog.dart';
import 'workspace_controller.dart';
import 'workspace_labels.dart';

class WorkspaceSidebar extends ConsumerStatefulWidget {
  const WorkspaceSidebar({
    super.key,
    required this.campaignId,
    required this.onOpen,
  });
  final String campaignId;
  final void Function(WorkspaceItem, bool) onOpen;
  @override
  ConsumerState<WorkspaceSidebar> createState() => _WorkspaceSidebarState();
}

class _WorkspaceSidebarState extends ConsumerState<WorkspaceSidebar> {
  String _query = '', _type = '';
  bool _recent = false;
  final Set<String> _selected = {};
  WorkspaceController get controller =>
      ref.read(workspaceControllerProvider(widget.campaignId).notifier);
  Future<void> _folder({WorkspaceFolder? folder}) async {
    final l10n = AppLocalizations.of(context)!;
    final layout = ref.read(workspaceControllerProvider(widget.campaignId));
    final name = TextEditingController(text: folder?.name);
    String parent = folder?.parentId ?? '';
    final form = GlobalKey<FormState>();
    bool descendant(WorkspaceFolder candidate) {
      var id = candidate.id;
      final seen = <String>{};
      while (seen.add(id)) {
        if (id == folder?.id) return true;
        final next = layout.folders
            .where((f) => f.id == id)
            .firstOrNull
            ?.parentId;
        if (next == null) return false;
        id = next;
      }
      return true;
    }

    final accepted = await showOwnedDialog<bool>(
      context,
      controllers: [name],
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: Text(folder == null ? l10n.workspaceNewFolder : l10n.edit),
          content: SizedBox(
            width: 360,
            child: SingleChildScrollView(
              child: Form(
                key: form,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: name,
                      autofocus: true,
                      maxLength: 80,
                      decoration: InputDecoration(
                        labelText: l10n.workspaceFolderName,
                      ),
                      validator: (v) => v == null || v.trim().isEmpty
                          ? l10n.nameRequired
                          : null,
                    ),
                    DropdownButtonFormField<String>(
                      initialValue: parent,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: l10n.workspaceParentFolder,
                      ),
                      items: [
                        DropdownMenuItem(
                          value: '',
                          child: Text(l10n.workspaceRootFolder),
                        ),
                        for (final item in layout.folders.where(
                          (f) => !descendant(f),
                        ))
                          DropdownMenuItem(
                            value: item.id,
                            child: Text(
                              item.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (value) => update(() => parent = value ?? ''),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () {
                if (form.currentState!.validate()) Navigator.pop(context, true);
              },
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
    final title = name.text.trim();
    if (accepted == true && mounted) {
      await controller.putFolder(
        WorkspaceFolder(
          id: folder?.id ?? const Uuid().v4(),
          name: title,
          parentId: parent.isEmpty ? null : parent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final layout = ref.watch(
      workspaceControllerProvider(widget.campaignId).select(
        (s) => (folders: s.folders, filing: s.filing, collapsed: s.collapsed),
      ),
    );
    final catalog = ref.watch(workspaceCatalogProvider(widget.campaignId));
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.workspaceSidebar,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                IconButton(
                  key: const Key('workspaceNewFolder'),
                  tooltip: l10n.workspaceNewFolder,
                  onPressed: () => _folder(),
                  icon: const Icon(Icons.create_new_folder_outlined),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: AppSearchField(
              label: l10n.workspaceSearchHint,
              onChanged: (value) =>
                  setState(() => _query = value.trim().toLowerCase()),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButton<String>(
                    value: _type,
                    isExpanded: true,
                    underline: const SizedBox.shrink(),
                    items: [
                      DropdownMenuItem(
                        value: '',
                        child: Text(l10n.workspaceAllTypes),
                      ),
                      for (final kind in [
                        'note',
                        'character',
                        'encounter',
                        'npc',
                        'location',
                        'faction',
                        'graph',
                        'canvas',
                        'session',
                      ])
                        DropdownMenuItem(
                          value: kind,
                          child: Text(
                            workspaceKindLabel(l10n, kind),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (value) => setState(() => _type = value ?? ''),
                  ),
                ),
                PopupMenuButton<bool>(
                  icon: const Icon(Icons.sort),
                  onSelected: (value) => setState(() => _recent = value),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: false,
                      child: Text(l10n.workspaceSortName),
                    ),
                    PopupMenuItem(
                      value: true,
                      child: Text(l10n.workspaceSortRecent),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_selected.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  Text(l10n.workspaceSelectedCount(_selected.length)),
                  Wrap(
                    children: [
                      PopupMenuButton<String>(
                        tooltip: l10n.workspaceMoveSelection,
                        icon: const Icon(Icons.drive_file_move_outlined),
                        onSelected: (value) async {
                          await controller.fileItems(
                            _selected,
                            value.isEmpty ? null : value,
                          );
                          if (mounted) setState(_selected.clear);
                        },
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            value: '',
                            child: Text(l10n.workspaceRootFolder),
                          ),
                          for (final folder in layout.folders)
                            PopupMenuItem(
                              value: folder.id,
                              child: Text(folder.name),
                            ),
                        ],
                      ),
                      IconButton(
                        tooltip: l10n.workspaceOpenSelection,
                        icon: const Icon(Icons.view_column_outlined),
                        onPressed: () {
                          for (final item
                              in catalog.value ?? <WorkspaceItem>[]) {
                            if (_selected.contains(item.key)) {
                              widget.onOpen(item, true);
                            }
                          }
                          setState(_selected.clear);
                        },
                      ),
                      IconButton(
                        tooltip: l10n.workspaceClearSelection,
                        icon: const Icon(Icons.deselect),
                        onPressed: () => setState(_selected.clear),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          Expanded(
            child: catalog.when(
              loading: () => AppLoadingState(label: l10n.loadingEllipsis),
              error: (_, _) => Center(child: Text(l10n.workspaceNotFound)),
              data: (items) {
                final overview = items
                    .where((i) => i.type == 'campaign')
                    .firstOrNull;
                final filtered =
                    items
                        .where(
                          (i) =>
                              i.type != 'campaign' &&
                              (_type.isEmpty || i.type == _type) &&
                              (_query.isEmpty ||
                                  workspaceItemTitle(
                                    l10n,
                                    i,
                                  ).toLowerCase().contains(_query)),
                        )
                        .toList()
                      ..sort(
                        (a, b) => _recent
                            ? b.updatedAt.compareTo(a.updatedAt)
                            : workspaceItemTitle(
                                l10n,
                                a,
                              ).toLowerCase().compareTo(
                                workspaceItemTitle(l10n, b).toLowerCase(),
                              ),
                      );
                bool containsMatches(String folderId, Set<String> seen) {
                  if (!seen.add(folderId)) return false;
                  return filtered.any(
                        (i) => layout.filing[i.key] == folderId,
                      ) ||
                      layout.folders
                          .where((f) => f.parentId == folderId)
                          .any((f) => containsMatches(f.id, seen));
                }

                final nodes = <Widget Function()>[];
                void branch(String? parentId, int depth) {
                  final folders =
                      layout.folders
                          .where((f) => f.parentId == parentId)
                          .toList()
                        ..sort((a, b) => a.name.compareTo(b.name));
                  for (final folder in folders) {
                    if (_query.isNotEmpty &&
                        !folder.name.toLowerCase().contains(_query) &&
                        !containsMatches(folder.id, {})) {
                      continue;
                    }
                    final expanded =
                        _query.isNotEmpty ||
                        !layout.collapsed.contains(folder.id);
                    nodes.add(
                      () => Padding(
                        padding: EdgeInsets.only(
                          left: (depth * 12.0).clamp(0, 36),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: () =>
                                  controller.toggleFolder(folder.id),
                              tooltip: folder.name,
                              icon: Icon(
                                expanded
                                    ? Icons.folder_open_outlined
                                    : Icons.folder_outlined,
                              ),
                            ),
                            Expanded(
                              child: InkWell(
                                onTap: () => controller.toggleFolder(folder.id),
                                child: Text(
                                  folder.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                            PopupMenuButton<String>(
                              onSelected: (action) {
                                if (action == 'edit') {
                                  _folder(folder: folder);
                                } else {
                                  controller.deleteFolder(folder.id);
                                }
                              },
                              itemBuilder: (_) => [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text(l10n.edit),
                                ),
                                PopupMenuItem(
                                  value: 'remove',
                                  child: Text(l10n.workspaceDeleteFolder),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                    if (expanded) branch(folder.id, depth + 1);
                  }
                  for (final item in filtered.where(
                    (i) => layout.filing[i.key] == parentId,
                  )) {
                    nodes.add(
                      () => Padding(
                        key: ValueKey('workspaceItem-${item.key}'),
                        padding: EdgeInsets.only(
                          left: (depth * 12.0).clamp(0, 36),
                        ),
                        child: Row(
                          children: [
                            Checkbox(
                              value: _selected.contains(item.key),
                              onChanged: (selected) => setState(() {
                                if (selected == true) {
                                  _selected.add(item.key);
                                } else {
                                  _selected.remove(item.key);
                                }
                              }),
                            ),
                            Expanded(
                              child: Tooltip(
                                message: workspaceItemTitle(l10n, item),
                                child: InkWell(
                                  onTap: () => widget.onOpen(item, false),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    child: Text(
                                      workspaceItemTitle(l10n, item),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: l10n.workspaceOpenBeside,
                              onPressed: () => widget.onOpen(item, true),
                              icon: const Icon(
                                Icons.vertical_split_outlined,
                                size: 18,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                }

                if (overview != null) {
                  nodes.add(
                    () => ListTile(
                      leading: const Icon(Icons.home_outlined),
                      title: Text(l10n.overviewTitle),
                      onTap: () => widget.onOpen(overview, false),
                    ),
                  );
                }
                branch(null, 0);
                if (filtered.isEmpty) {
                  nodes.add(
                    () => Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(l10n.workspaceNoResults),
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: nodes.length,
                  itemBuilder: (_, index) => nodes[index](),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
