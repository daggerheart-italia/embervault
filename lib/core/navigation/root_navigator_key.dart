import 'package:flutter/widgets.dart';

/// The app's single root [Navigator] key, assigned to `GoRouter` in
/// `app_router.dart`. Exists so code that isn't inside the routed widget
/// tree — a global keyboard shortcut handler, in particular — can still
/// obtain a [BuildContext] to open a dialog (e.g. the command palette) via
/// `rootNavigatorKey.currentContext`.
final rootNavigatorKey = GlobalKey<NavigatorState>();
