import 'package:flutter/material.dart';

class AppColors {
  static const bg = Color(0xFF111316);
  static const surface = Color(0xFF1A1E24);
  static const surfaceHigh = Color(0xFF232932);
  static const copper = Color(0xFFC87D4B);
  static const sage = Color(0xFF7C9885);
  static const lavender = Color(0xFF9C89B8);
  static const sosRed = Color(0xFFD94F4F);
  static const amber = Color(0xFFE0A458);
  static const textPrimary = Color(0xFFECEFF4);
  static const textMuted = Color(0xFF9AA4B2);
}

class AppTheme {
  static ThemeData dark() {
    final colorScheme = ColorScheme.dark(
      primary: AppColors.copper,
      onPrimary: const Color(0xFF1A110A),
      secondary: AppColors.sage,
      onSecondary: const Color(0xFF0E1711),
      tertiary: AppColors.lavender,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      error: AppColors.sosRed,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.bg,
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.06)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceHigh,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.copper, width: 1.5),
        ),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        indicatorColor: Color(0x33C87D4B),
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: AppColors.surface,
        indicatorColor: Color(0x33C87D4B),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surfaceHigh,
        selectedColor: AppColors.copper.withValues(alpha: 0.25),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
