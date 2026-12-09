import 'package:flutter/widgets.dart';

/// Navigation affordances supplied by a workspace pane, without coupling
/// reusable entity widgets to its state or storage implementation.
class WorkspacePaneScope extends InheritedWidget {
  const WorkspacePaneScope({
    super.key,
    required super.child,
    required this.openBeside,
  });
  final void Function(String location, String label) openBeside;
  static WorkspacePaneScope? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<WorkspacePaneScope>();
  @override
  bool updateShouldNotify(WorkspacePaneScope oldWidget) => false;
}
