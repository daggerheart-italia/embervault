import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/design_system.dart';
import '../domain/workspace_layout.dart';
import '../data/workspace_catalog.dart';
import 'workspace_controller.dart';
import 'workspace_labels.dart';
import 'workspace_launcher.dart';
import 'workspace_pane.dart';
import 'workspace_sidebar.dart';

class WorkspaceScreen extends ConsumerStatefulWidget {
  const WorkspaceScreen({super.key, required this.campaignId});
  final String campaignId;
  @override
  ConsumerState<WorkspaceScreen> createState() => _WorkspaceScreenState();
}

class _WorkspaceScreenState extends ConsumerState<WorkspaceScreen> {
  late final Widget _sidebar = WorkspaceSidebar(
    campaignId: widget.campaignId,
    onOpen: _open,
  );
  late final Widget _tabs = _WorkspaceTabs(campaignId: widget.campaignId);
  Future<void> _open(WorkspaceItem item, bool beside) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      await ref
          .read(workspaceControllerProvider(widget.campaignId).notifier)
          .open(item.location, workspaceItemTitle(l10n, item), beside: beside);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.workspaceLimit)));
      }
    }
  }

  void _browse() {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.85,
        child: WorkspaceSidebar(
          campaignId: widget.campaignId,
          onOpen: (item, beside) {
            _open(item, beside);
            Navigator.pop(context);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, constraints) {
        final sidebar = constraints.maxWidth >= 900;
        return AppScaffold(
          fullBleed: true,
          appBar: AppBar(
            title: Text(l10n.workspaceTitle),
            actions: [
              if (!sidebar)
                IconButton(
                  key: const Key('workspaceBrowse'),
                  tooltip: l10n.workspaceSidebar,
                  onPressed: _browse,
                  icon: const Icon(Icons.account_tree_outlined),
                ),
              IconButton(
                key: const Key('workspaceLauncher'),
                tooltip: l10n.workspaceNewCard,
                onPressed: () =>
                    showWorkspaceLauncher(context, widget.campaignId),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          body: Column(
            children: [
              _tabs,
              Expanded(
                child: Row(
                  children: [
                    if (sidebar) ...[
                      SizedBox(width: 232, child: _sidebar),
                      const VerticalDivider(width: 1),
                    ],
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: _WorkspacePanels(campaignId: widget.campaignId),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WorkspaceTabs extends ConsumerWidget {
  const _WorkspaceTabs({required this.campaignId});
  final String campaignId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final value = ref.watch(
      workspaceControllerProvider(
        campaignId,
      ).select((s) => (tabs: s.tabs, active: s.activeTabId)),
    );
    final items = ref.watch(workspaceCatalogProvider(campaignId)).value ?? [];
    final controller = ref.read(
      workspaceControllerProvider(campaignId).notifier,
    );
    return SizedBox(
      height: 52 + MediaQuery.textScalerOf(context).scale(12),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        scrollDirection: Axis.horizontal,
        itemCount: value.tabs.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final tab = value.tabs[index];
          final title = workspaceLocationTitle(
            l10n,
            tab.location,
            items,
            tab.label,
          );
          return Center(
            child: Tooltip(
              message: title,
              child: InputChip(
                key: ValueKey('workspaceTab-${tab.id}'),
                label: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 168),
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                selected: tab.id == value.active,
                onSelected: (_) => controller.activate(tab.id),
                deleteButtonTooltipMessage: l10n.workspaceCloseTab,
                onDeleted: () => controller.close(tab.id),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _WorkspacePanels extends ConsumerStatefulWidget {
  const _WorkspacePanels({required this.campaignId});
  final String campaignId;
  @override
  ConsumerState<_WorkspacePanels> createState() => _WorkspacePanelsState();
}

class _WorkspacePanelsState extends ConsumerState<_WorkspacePanels> {
  final _mountedTabs = <String>{};
  final _rectangles = <String, Rect>{};
  @override
  Widget build(BuildContext context) {
    final layout = ref.watch(workspaceControllerProvider(widget.campaignId));
    final items =
        ref.watch(workspaceCatalogProvider(widget.campaignId)).value ?? [];
    final controller = ref.read(
      workspaceControllerProvider(widget.campaignId).notifier,
    );
    final l10n = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, constraints) {
        final minimum = MediaQuery.textScalerOf(
          context,
        ).scale(240).clamp(240, 420);
        final capacity = ((constraints.maxWidth + 8) / (minimum + 8))
            .floor()
            .clamp(1, 3);
        final visible = layout.maximized
            ? [layout.activeTabId]
            : layout.panels.take(capacity).toList();
        if (!visible.contains(layout.activeTabId)) {
          visible[visible.length - 1] = layout.activeTabId;
        }
        _mountedTabs.addAll(visible);
        _mountedTabs.removeWhere((id) => !layout.tabs.any((t) => t.id == id));
        _rectangles.removeWhere((id, _) => !_mountedTabs.contains(id));
        final contentWidth = constraints.maxWidth - 8 * (visible.length - 1);
        final sum = visible.fold<double>(
          0,
          (a, id) => a + layout.fractions[layout.panels.indexOf(id)],
        );
        var left = 0.0;
        final dividers = <Widget>[];
        for (var index = 0; index < visible.length; index++) {
          final id = visible[index];
          final width =
              contentWidth * layout.fractions[layout.panels.indexOf(id)] / sum;
          _rectangles[id] = Rect.fromLTWH(
            left,
            0,
            width,
            constraints.maxHeight,
          );
          left += width;
          if (index < visible.length - 1) {
            final dividerIndex = layout.panels.indexOf(id);
            final rightIndex = layout.panels.indexOf(visible[index + 1]);
            dividers.add(
              Positioned(
                left: left,
                top: 0,
                bottom: 0,
                width: 8,
                child: _PaneDivider(
                  key: ValueKey('workspaceDivider-$dividerIndex'),
                  label: l10n.workspaceResizePane,
                  onResize: (delta) => controller.resizePair(
                    dividerIndex,
                    rightIndex,
                    delta,
                    contentWidth,
                    sum,
                  ),
                  onEnd: () => unawaited(controller.save()),
                ),
              ),
            );
            left += 8;
          }
        }
        return Stack(
          children: [
            for (final tab in layout.tabs.where(
              (t) => _mountedTabs.contains(t.id),
            ))
              Positioned(
                key: ValueKey('workspacePosition-${tab.id}'),
                left: _rectangles[tab.id]?.left ?? 0,
                top: 0,
                width: _rectangles[tab.id]?.width ?? constraints.maxWidth,
                height: _rectangles[tab.id]?.height ?? constraints.maxHeight,
                child: Offstage(
                  offstage: !visible.contains(tab.id),
                  child: TickerMode(
                    enabled: visible.contains(tab.id),
                    child: WorkspacePane(
                      key: ValueKey('workspacePane-${tab.id}'),
                      campaignId: widget.campaignId,
                      tab: tab,
                      title: workspaceLocationTitle(
                        l10n,
                        tab.location,
                        items,
                        tab.label,
                      ),
                      active: tab.id == layout.activeTabId,
                      visible: visible.contains(tab.id),
                      maximized: layout.maximized,
                      onFocus: () =>
                          controller.focusPanel(layout.panels.indexOf(tab.id)),
                      onMaximize: () {
                        controller.focusPanel(layout.panels.indexOf(tab.id));
                        controller.toggleMaximized();
                      },
                      onClose: () => controller.close(tab.id),
                      onOpenBeside: (location, title) =>
                          controller.open(location, title, beside: true),
                      activateExisting: (location) {
                        final other = ref
                            .read(
                              workspaceControllerProvider(widget.campaignId),
                            )
                            .tabs
                            .where(
                              (t) => t.id != tab.id && t.location == location,
                            )
                            .firstOrNull;
                        if (other == null) return false;
                        unawaited(controller.activate(other.id));
                        return true;
                      },
                      onLocation: (location) => controller.navigate(
                        tab.id,
                        location,
                        workspaceLocationTitle(
                          l10n,
                          location,
                          items,
                          tab.label,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ...dividers,
          ],
        );
      },
    );
  }
}

class _PaneDivider extends StatefulWidget {
  const _PaneDivider({
    super.key,
    required this.label,
    required this.onResize,
    required this.onEnd,
  });
  final String label;
  final ValueChanged<double> onResize;
  final VoidCallback onEnd;
  @override
  State<_PaneDivider> createState() => _PaneDividerState();
}

class _PaneDividerState extends State<_PaneDivider> {
  bool _focused = false;
  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.label,
    onIncrease: () {
      widget.onResize(24);
      widget.onEnd();
    },
    onDecrease: () {
      widget.onResize(-24);
      widget.onEnd();
    },
    child: Focus(
      onFocusChange: (value) => setState(() => _focused = value),
      onKeyEvent: (_, event) {
        if (event is KeyDownEvent &&
            !HardwareKeyboard.instance.isAltPressed &&
            !HardwareKeyboard.instance.isControlPressed &&
            !HardwareKeyboard.instance.isMetaPressed &&
            [
              LogicalKeyboardKey.arrowLeft,
              LogicalKeyboardKey.arrowRight,
            ].contains(event.logicalKey)) {
          widget.onResize(
            event.logicalKey == LogicalKeyboardKey.arrowLeft ? -24 : 24,
          );
          widget.onEnd();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: MouseRegion(
        cursor: SystemMouseCursors.resizeLeftRight,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragUpdate: (details) =>
              widget.onResize(details.delta.dx),
          onHorizontalDragEnd: (_) => widget.onEnd(),
          onHorizontalDragCancel: widget.onEnd,
          child: Center(
            child: Container(
              width: _focused ? 3 : 1,
              color: _focused
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).dividerColor,
            ),
          ),
        ),
      ),
    ),
  );
}
