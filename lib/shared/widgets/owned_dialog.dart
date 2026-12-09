import 'dart:async';
import 'package:material_ui/material_ui.dart';

/// A popped dialog remains mounted during its exit transition. Release text
/// controllers only when the route has actually removed its overlay entries.
Future<T?> showOwnedDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  required List<TextEditingController> controllers,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final route = DialogRoute<T>(
    context: context,
    builder: builder,
    themes: InheritedTheme.capture(from: context, to: navigator.context),
  );
  unawaited(
    route.completed.then((_) {
      for (final controller in controllers) {
        controller.dispose();
      }
    }),
  );
  return navigator.push(route);
}
