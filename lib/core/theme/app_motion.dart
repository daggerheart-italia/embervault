import 'package:material_ui/material_ui.dart';

abstract final class AppMotion {
  static const fast = Duration(milliseconds: 150);
  static const medium = Duration(milliseconds: 240);
  static const entrance = Duration(milliseconds: 300);
  static const curve = Curves.easeOutCubic;
  static Duration durationOf(BuildContext context, [Duration value = medium]) =>
      (MediaQuery.maybeDisableAnimationsOf(context) ??
          WidgetsBinding
              .instance
              .platformDispatcher
              .accessibilityFeatures
              .disableAnimations)
      ? Duration.zero
      : value;
}

/// Finite, repaint-isolated entrance; no animation runs under reduced motion.
class FadeSlideIn extends StatelessWidget {
  const FadeSlideIn({super.key, required this.child, this.index = 0});
  final Widget child;
  final int index;
  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.entrance,
      curve: Interval(index.clamp(0, 6) * 0.04, 1, curve: AppMotion.curve),
      builder: (_, t, child) => Opacity(
        opacity: t,
        child: child,
      ),
      child: RepaintBoundary(child: child),
    );
  }
}

class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();
  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return FadeTransition(
      opacity: animation.drive(CurveTween(curve: AppMotion.curve)),
      child: RepaintBoundary(child: ClipRect(child: child)),
    );
  }
}
