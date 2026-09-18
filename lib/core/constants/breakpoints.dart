import 'package:flutter/widgets.dart';

/// Centralized responsive breakpoints, following Material 3 window size classes.
///
/// Kept as a single source of truth so the adaptive shell, dialogs and any
/// future layout code branch on the same thresholds.
enum FormFactor { phone, tablet, desktop }

class Breakpoints {
  const Breakpoints._();

  static const double tablet = 600;
  static const double desktop = 1024;

  static FormFactor formFactorOf(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return formFactorForWidth(width);
  }

  static FormFactor formFactorForWidth(double width) {
    if (width >= desktop) return FormFactor.desktop;
    if (width >= tablet) return FormFactor.tablet;
    return FormFactor.phone;
  }
}
