import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'brand_colors.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData light() {
    const brand = AppBrandColors.light;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.light(
        primary: brand.primary,
        onPrimary: brand.onPrimary,
        secondary: brand.secondary,
        surface: brand.surface,
        onSurface: brand.onSurface,
        error: brand.danger,
      ),
      scaffoldBackgroundColor: brand.background,
      cardTheme: CardThemeData(
        color: brand.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.spMin),
          side: BorderSide(color: brand.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: brand.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.spMin),
          borderSide: BorderSide(color: brand.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.spMin),
          borderSide: BorderSide(color: brand.outlineVariant),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 14.spMin,
          vertical: 12.spMin,
        ),
      ),
      extensions: const <ThemeExtension<dynamic>>[brand],
    );
  }

  static ThemeData dark() {
    const brand = AppBrandColors.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.dark(
        primary: brand.primary,
        onPrimary: brand.onPrimary,
        secondary: brand.secondary,
        surface: brand.surface,
        onSurface: brand.onSurface,
        error: brand.danger,
      ),
      scaffoldBackgroundColor: brand.background,
      cardTheme: CardThemeData(
        color: brand.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.spMin),
          side: BorderSide(color: brand.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: brand.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.spMin),
          borderSide: BorderSide(color: brand.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.spMin),
          borderSide: BorderSide(color: brand.outlineVariant),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 14.spMin,
          vertical: 12.spMin,
        ),
      ),
      extensions: const <ThemeExtension<dynamic>>[brand],
    );
  }
}
