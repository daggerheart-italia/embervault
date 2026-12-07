import 'package:material_ui/material_ui.dart';

/// One entry in a [ContextMenuRegion]'s menu — mirrors an action already
/// reachable some other way (a trailing button, a screen inside the item),
/// so this widget never introduces new business logic, only a faster path
/// to it.
class ContextMenuAction {
  const ContextMenuAction({
    required this.label,
    required this.icon,
    required this.onSelected,
    this.isDestructive = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onSelected;
  final bool isDestructive;
}

/// Wraps [child] with a right-click menu (desktop) and a long-press menu
/// (touch) offering the same [actions] — the desktop-oriented "context
/// menu" from the roadmap's Productivity milestone. Deliberately a thin
/// wrapper around [showMenu] rather than a new interaction model: every
/// action here already exists as an explicit button somewhere, this is
/// just a second, faster way to reach it.
class ContextMenuRegion extends StatelessWidget {
  const ContextMenuRegion({
    super.key,
    required this.actions,
    required this.child,
  });

  final List<ContextMenuAction> actions;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) return child;
    return GestureDetector(
      onSecondaryTapDown: (details) => _show(context, details.globalPosition),
      onLongPress: () => _showAtCenter(context),
      child: child,
    );
  }

  void _showAtCenter(BuildContext context) {
    final box = context.findRenderObject() as RenderBox;
    final center = box.localToGlobal(box.size.center(Offset.zero));
    _show(context, center);
  }

  Future<void> _show(BuildContext context, Offset position) async {
    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    final theme = Theme.of(context);
    final selected = await showMenu<VoidCallback>(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx,
        position.dy,
        overlay.size.width - position.dx,
        overlay.size.height - position.dy,
      ),
      items: [
        for (final action in actions)
          PopupMenuItem<VoidCallback>(
            value: action.onSelected,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  action.icon,
                  size: 18,
                  color: action.isDestructive ? theme.colorScheme.error : null,
                ),
                const SizedBox(width: 8),
                Text(
                  action.label,
                  style: action.isDestructive
                      ? TextStyle(color: theme.colorScheme.error)
                      : null,
                ),
              ],
            ),
          ),
      ],
    );
    selected?.call();
  }
}
