import 'package:material_ui/material_ui.dart';

abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const page = EdgeInsets.all(xl);
}

abstract final class AppRadii {
  static const control = 12.0;
  static const panel = 20.0;
  static const hero = 28.0;
}

/// Role-based colors. Raw color values live here, never in feature widgets.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.panel,
    required this.raised,
    required this.text,
    required this.muted,
    required this.border,
    required this.divider,
    required this.ember,
    required this.onEmber,
    required this.emberContainer,
    required this.onEmberContainer,
    required this.arcane,
    required this.arcaneContainer,
    required this.fear,
    required this.onFear,
    required this.fearContainer,
    required this.hope,
    required this.hopeContainer,
  });
  final Color background, panel, raised, text, muted, border, divider;
  final Color ember, onEmber, emberContainer, onEmberContainer;
  final Color arcane, arcaneContainer, fear, onFear, fearContainer;
  final Color hope, hopeContainer;
  Color get transparent => panel.withValues(alpha: 0);
  Color get scrim => const Color(0xFF080D16).withValues(alpha: 0.72);
  Color get grid => border.withValues(alpha: 0.35);

  static AppPalette of(BuildContext context) =>
      Theme.of(context).extension<AppPalette>() ??
      (Theme.of(context).brightness == Brightness.dark ? dark : light);

  static const dark = AppPalette(
    background: Color(0xFF10151F),
    panel: Color(0xFF18202D),
    raised: Color(0xFF222D3D),
    text: Color(0xFFF6F0E5),
    muted: Color(0xFFB8BBC5),
    border: Color(0xFF7F8999),
    divider: Color(0xFF3D495B),
    ember: Color(0xFFF5BC68),
    onEmber: Color(0xFF302009),
    emberContainer: Color(0xFF45341D),
    onEmberContainer: Color(0xFFFFE0AA),
    arcane: Color(0xFFC1B6F3),
    arcaneContainer: Color(0xFF38314F),
    fear: Color(0xFFFFB4AB),
    onFear: Color(0xFF501A1B),
    fearContainer: Color(0xFF522E32),
    hope: Color(0xFF8FD9B6),
    hopeContainer: Color(0xFF1E4035),
  );
  static const light = AppPalette(
    background: Color(0xFFF5F0E6),
    panel: Color(0xFFFFFCF5),
    raised: Color(0xFFEEE7DA),
    text: Color(0xFF292722),
    muted: Color(0xFF645F56),
    border: Color(0xFF83796D),
    divider: Color(0xFFD4CABB),
    ember: Color(0xFF865209),
    onEmber: Color(0xFFFFFFFF),
    emberContainer: Color(0xFFF4DFBC),
    onEmberContainer: Color(0xFF352307),
    arcane: Color(0xFF625185),
    arcaneContainer: Color(0xFFE9E0F5),
    fear: Color(0xFFAF383C),
    onFear: Color(0xFFFFFFFF),
    fearContainer: Color(0xFFF8DEDD),
    hope: Color(0xFF146B51),
    hopeContainer: Color(0xFFD3EDDF),
  );
  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(covariant AppPalette? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      background: mix(background, other.background),
      panel: mix(panel, other.panel),
      raised: mix(raised, other.raised),
      text: mix(text, other.text),
      muted: mix(muted, other.muted),
      border: mix(border, other.border),
      divider: mix(divider, other.divider),
      ember: mix(ember, other.ember),
      onEmber: mix(onEmber, other.onEmber),
      emberContainer: mix(emberContainer, other.emberContainer),
      onEmberContainer: mix(onEmberContainer, other.onEmberContainer),
      arcane: mix(arcane, other.arcane),
      arcaneContainer: mix(arcaneContainer, other.arcaneContainer),
      fear: mix(fear, other.fear),
      onFear: mix(onFear, other.onFear),
      fearContainer: mix(fearContainer, other.fearContainer),
      hope: mix(hope, other.hope),
      hopeContainer: mix(hopeContainer, other.hopeContainer),
    );
  }
}
