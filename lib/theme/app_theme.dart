import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color background = Color(0xFF0B1120);
  static const Color surface = Color(0xFF1E293B);
  static const Color surfaceDeep = Color(0xFF0F172A);
  static const Color primary = Color(0xFF38BDF8);

  static const Color spatial = Color(0xFF10B981);
  static const Color episodic = Color(0xFFF59E0B);
  static const Color verbal = Color(0xFF8B5CF6);
  static const Color numeric = Color(0xFF3B82F6);
  static const Color executive = Color(0xFFEC4899);
  static const Color audio = Color(0xFF06B6D4);

  static Color forCategory(String categoryId) {
    switch (categoryId) {
      case 'spatial':
        return spatial;
      case 'episodic':
        return episodic;
      case 'verbal':
        return verbal;
      case 'numeric':
        return numeric;
      case 'executive':
        return executive;
      case 'audio':
        return audio;
      default:
        return primary;
    }
  }
}

class AppTheme {
  AppTheme._();

  static ThemeData dark() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.dark,
        surface: AppColors.surface,
      ),
      scaffoldBackgroundColor: AppColors.background,
    );
  }
}
