import 'package:flutter/material.dart';

/// Dark-fantasy-but-sober design tokens: dark surfaces, sharp typographic
/// hierarchy, thin borders, small fantasy accents. No parchment textures,
/// no ornamental chrome — this is meant to read as a professional tool.
abstract final class AppColors {
  static const background = Color(0xFF121014);
  static const surface = Color(0xFF1B1820);
  static const surfaceRaised = Color(0xFF242030);
  static const border = Color(0xFF35303F);

  static const accentEmber = Color(0xFFD9862B);
  static const accentArcane = Color(0xFF6E7BD9);

  static const fear = Color(0xFF8C3A3A);
  static const hope = Color(0xFF3A8C6E);

  static const textPrimary = Color(0xFFECE8F0);
  static const textMuted = Color(0xFF9C96AC);
}

abstract final class AppTheme {
  static ThemeData dark() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.accentEmber,
      brightness: Brightness.dark,
      surface: AppColors.surface,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      visualDensity: VisualDensity.standard,
      splashFactory: InkSparkle.splashFactory,
      textTheme: _textTheme,
      cardTheme: CardThemeData(
        color: AppColors.surfaceRaised,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: AppColors.surface,
        indicatorColor: colorScheme.primary.withValues(alpha: 0.16),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceRaised,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: AppColors.border),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
    );
  }

  static const _textTheme = TextTheme(
    titleLarge: TextStyle(
      fontWeight: FontWeight.w700,
      letterSpacing: -0.2,
      color: AppColors.textPrimary,
    ),
    titleMedium: TextStyle(
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    ),
    bodyLarge: TextStyle(color: AppColors.textPrimary),
    bodyMedium: TextStyle(color: AppColors.textPrimary),
    bodySmall: TextStyle(color: AppColors.textMuted),
    labelLarge: TextStyle(fontWeight: FontWeight.w600),
  );
}
