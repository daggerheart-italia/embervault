import 'dart:typed_data';
import 'dart:ui' show ImageFilter, PointMode;
import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_theme.dart';

/// Keeps reading widths comfortable on wide monitors without changing routes
/// or the scrollable owned by each screen. Spatial workspaces opt out.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    this.appBar,
    this.body,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.fullBleed = false,
  });
  final PreferredSizeWidget? appBar;
  final Widget? body, floatingActionButton, bottomNavigationBar;
  final bool fullBleed;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: appBar,
    floatingActionButton: floatingActionButton,
    bottomNavigationBar: bottomNavigationBar,
    body: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppPalette.of(context).background,
            Color.alphaBlend(
              Theme.of(context).colorScheme.primary.withValues(alpha: 0.025),
              AppPalette.of(context).background,
            ),
          ],
        ),
      ),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: fullBleed ? double.infinity : 1440,
          ),
          child: body,
        ),
      ),
    ),
  );
}

class AppListTile extends StatelessWidget {
  const AppListTile({
    super.key,
    this.leading,
    this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });
  final Widget? leading, title, subtitle, trailing;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => AppCard(
    child: ListTile(
      leading: leading == null
          ? null
          : ExcludeSemantics(
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(AppRadii.control),
                ),
                child: IconTheme(
                  data: IconThemeData(
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                    size: 22,
                  ),
                  child: leading!,
                ),
              ),
            ),
      title: title,
      subtitle: subtitle,
      trailing: trailing,
      onTap: onTap,
    ),
  );
}

/// A single switch shared by every glass surface. Mobile defaults to opaque.
class AppVisualEffects extends InheritedWidget {
  const AppVisualEffects({
    super.key,
    required this.reduceTransparency,
    required super.child,
  });
  final bool reduceTransparency;
  static bool allowBlurOf(BuildContext context) =>
      !(context
              .dependOnInheritedWidgetOfExactType<AppVisualEffects>()
              ?.reduceTransparency ??
          false) &&
      !MediaQuery.highContrastOf(context) &&
      !MediaQuery.disableAnimationsOf(context) &&
      MediaQuery.sizeOf(context).width >= 1024;
  @override
  bool updateShouldNotify(AppVisualEffects oldWidget) =>
      reduceTransparency != oldWidget.reduceTransparency;
}

class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.xl),
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final blur = AppVisualEffects.allowBlurOf(context);
    final panel = DecoratedBox(
      decoration: BoxDecoration(
        color: palette.panel.withValues(alpha: blur ? 0.94 : 1),
        border: Border.all(color: palette.divider),
        borderRadius: BorderRadius.circular(AppRadii.panel),
      ),
      child: Padding(padding: padding, child: child),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.panel),
      child: blur
          ? BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: panel,
            )
          : panel,
    );
  }
}

/// Hover changes paint only, never layout or hit targets. Existing InkWells
/// retain keyboard focus and pressed feedback inside the card.
class AppCard extends StatefulWidget {
  const AppCard({
    super.key,
    this.child,
    this.color,
    this.shape,
    this.margin,
    this.elevation,
    this.clipBehavior,
  });
  final Widget? child;
  final Color? color;
  final ShapeBorder? shape;
  final EdgeInsetsGeometry? margin;
  final double? elevation;
  final Clip? clipBehavior;
  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> {
  bool _hovered = false;
  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final shape = widget.shape ?? Theme.of(context).cardTheme.shape;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Card(
        color: widget.color,
        shape: _hovered && shape is OutlinedBorder
            ? shape.copyWith(side: BorderSide(color: palette.ember))
            : shape,
        margin: widget.margin,
        elevation: widget.elevation,
        clipBehavior: widget.clipBehavior,
        child: widget.child,
      ),
    );
  }
}

class AppSearchField extends StatelessWidget {
  const AppSearchField({
    super.key,
    required this.label,
    this.controller,
    this.onChanged,
    this.autofocus = false,
  });
  final String label;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final bool autofocus;
  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    onChanged: onChanged,
    autofocus: autofocus,
    decoration: InputDecoration(
      labelText: label,
      prefixIcon: const Icon(Icons.search),
    ),
  );
}

class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });
  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: AppSpacing.page,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 40,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                title,
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              if (message != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  message!,
                  style: theme.textTheme.bodyMedium!.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              if (action != null) ...[
                const SizedBox(height: AppSpacing.xl),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Static skeletons avoid an infinite ticker and respect reduced motion.
class AppLoadingState extends StatelessWidget {
  const AppLoadingState({super.key, required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    liveRegion: true,
    child: ExcludeSemantics(
      child: SingleChildScrollView(
        padding: AppSpacing.page,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Container(
                  height: 76,
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppRadii.panel),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// Shared canvas grid lives behind the viewer, with no animation or blur.
class CanvasBackdrop extends StatelessWidget {
  const CanvasBackdrop({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Positioned.fill(
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _GridPainter(AppPalette.of(context).grid),
            isComplex: true,
          ),
        ),
      ),
      child,
    ],
  );
}

class _GridPainter extends CustomPainter {
  const _GridPainter(this.color);
  final Color color;
  static Size? _lastSize;
  static Float32List? _points;
  @override
  void paint(Canvas canvas, Size size) {
    if (_lastSize != size || _points == null) {
      final columns = ((size.width - 16) / 24).ceil();
      final rows = ((size.height - 16) / 24).ceil();
      if (columns <= 0 || rows <= 0) return;
      final points = Float32List(columns * rows * 2);
      var index = 0;
      for (var x = 0; x < columns; x++) {
        for (var y = 0; y < rows; y++) {
          points[index++] = 16.0 + x * 24;
          points[index++] = 16.0 + y * 24;
        }
      }
      _lastSize = size;
      _points = points;
    }
    canvas.drawRawPoints(
      PointMode.points,
      _points!,
      Paint()
        ..color = color
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_GridPainter oldDelegate) => oldDelegate.color != color;
}
