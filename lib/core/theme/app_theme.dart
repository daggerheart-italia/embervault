import 'package:material_ui/material_ui.dart';

export 'app_motion.dart';
export 'app_tokens.dart';

import 'app_motion.dart';
import 'app_tokens.dart';

/// Both modes share component specifications; only semantic colors change.
abstract final class AppTheme {
  static final _light = _build(Brightness.light);
  static final _dark = _build(Brightness.dark);
  static ThemeData light() => _light;
  static ThemeData dark() => _dark;

  static ThemeData _build(Brightness brightness) {
    final palette = brightness == Brightness.dark
        ? AppPalette.dark
        : AppPalette.light;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: palette.ember,
          brightness: brightness,
        ).copyWith(
          primary: palette.ember,
          onPrimary: palette.onEmber,
          primaryContainer: palette.emberContainer,
          onPrimaryContainer: palette.onEmberContainer,
          secondary: palette.arcane,
          secondaryContainer: palette.arcaneContainer,
          onSecondaryContainer: palette.text,
          tertiary: palette.hope,
          tertiaryContainer: palette.hopeContainer,
          onTertiaryContainer: palette.text,
          error: palette.fear,
          onError: palette.onFear,
          errorContainer: palette.fearContainer,
          onErrorContainer: palette.text,
          surface: palette.panel,
          onSurface: palette.text,
          onSurfaceVariant: palette.muted,
          surfaceContainerLowest: palette.background,
          surfaceContainerLow: palette.panel,
          surfaceContainer: palette.panel,
          surfaceContainerHigh: palette.raised,
          surfaceContainerHighest: palette.raised,
          outline: palette.border,
          outlineVariant: palette.divider,
        );
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: 'Segoe UI',
      fontFamilyFallback: const ['Roboto', 'Noto Sans', 'sans-serif'],
    );
    final text = base.textTheme.apply(
      bodyColor: palette.text,
      displayColor: palette.text,
    );
    TextStyle heading(TextStyle? style) => style!.copyWith(
      fontFamily: 'Georgia',
      fontFamilyFallback: const ['Noto Serif', 'Times New Roman', 'serif'],
      fontWeight: FontWeight.w600,
      letterSpacing: -0.3,
    );
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.control),
      borderSide: BorderSide(color: palette.border),
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadii.panel),
      side: BorderSide(color: palette.divider),
    );
    return base.copyWith(
      extensions: [palette],
      scaffoldBackgroundColor: palette.background,
      dividerColor: palette.divider,
      disabledColor: palette.muted,
      visualDensity: VisualDensity.standard,
      splashFactory: InkRipple.splashFactory,
      textTheme: text.copyWith(
        displaySmall: heading(text.displaySmall),
        headlineLarge: heading(text.headlineLarge),
        headlineMedium: heading(text.headlineMedium),
        headlineSmall: heading(text.headlineSmall),
        titleLarge: heading(text.titleLarge),
        titleMedium: text.titleMedium!.copyWith(fontWeight: FontWeight.w600),
        bodySmall: text.bodySmall!.copyWith(color: palette.muted),
      ),
      cardTheme: CardThemeData(
        color: palette.panel,
        surfaceTintColor: palette.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: shape,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: palette.background,
        foregroundColor: palette.text,
        surfaceTintColor: palette.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: heading(text.titleLarge),
      ),
      dividerTheme: DividerThemeData(color: palette.divider, thickness: 1),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: palette.panel,
        indicatorColor: palette.emberContainer,
        selectedIconTheme: IconThemeData(color: palette.onEmberContainer),
        selectedLabelTextStyle: text.labelLarge!.copyWith(color: palette.ember),
        unselectedLabelTextStyle: text.labelLarge!.copyWith(
          color: palette.muted,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.panel,
        surfaceTintColor: palette.transparent,
        indicatorColor: palette.emberContainer,
        height: 72,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.control),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: palette.text,
          side: BorderSide(color: palette.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.control),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      chipTheme: ChipThemeData(
        shape: StadiumBorder(side: BorderSide(color: palette.border)),
        backgroundColor: palette.panel,
        selectedColor: palette.emberContainer,
        labelStyle: text.labelLarge,
        side: BorderSide(color: palette.border),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.panel,
        surfaceTintColor: palette.transparent,
        shape: shape,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.panel,
        surfaceTintColor: palette.transparent,
        showDragHandle: true,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: palette.raised,
        surfaceTintColor: palette.transparent,
        shape: shape,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.control),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: palette.ember,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.control),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: palette.ember,
        unselectedLabelColor: palette.muted,
        indicatorColor: palette.ember,
        dividerColor: palette.divider,
        labelStyle: text.labelLarge,
        indicatorSize: TabBarIndicatorSize.label,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.raised,
        hintStyle: text.bodyMedium!.copyWith(color: palette.muted),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: palette.ember, width: 2),
        ),
      ),
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          for (final platform in TargetPlatform.values)
            platform: const AppPageTransitionsBuilder(),
        },
      ),
    );
  }
}
