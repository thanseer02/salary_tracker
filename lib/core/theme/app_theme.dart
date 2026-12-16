import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/design_tokens.dart';
import 'app_colors.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData light() {
    const tokens = AppThemeExtension.light;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primaryLight,
      brightness: Brightness.light,
      primary: AppColors.primaryLight,
      secondary: AppColors.secondaryLight,
      surface: AppColors.cardLight,
      error: AppColors.error,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.bgLight,
      textTheme: _buildTextTheme(AppColors.textPrimaryLight),
      cardTheme: CardThemeData(
        color: AppColors.cardLight,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl.spMin),
          side: const BorderSide(color: AppColors.borderLight),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.cardLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md.spMin),
          borderSide: const BorderSide(color: AppColors.borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md.spMin),
          borderSide: const BorderSide(color: AppColors.borderLight),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md.spMin,
          vertical: AppSpacing.md.spMin,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: Size.fromHeight(48.spMin),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md.spMin),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 1,
        indicatorColor: colorScheme.secondaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        surfaceTintColor: colorScheme.surfaceTint,
      ),
      extensions: const <ThemeExtension<dynamic>>[tokens],
    );
  }

  static ThemeData dark() {
    const tokens = AppThemeExtension.dark;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primaryDark,
      brightness: Brightness.dark,
      primary: AppColors.primaryDark,
      secondary: AppColors.secondaryDark,
      surface: AppColors.cardDark,
      error: tokens.error,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.bgDark,
      textTheme: _buildTextTheme(AppColors.textPrimaryDark),
      cardTheme: CardThemeData(
        color: AppColors.cardDark,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl.spMin),
          side: const BorderSide(color: AppColors.borderDark),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.cardDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md.spMin),
          borderSide: const BorderSide(color: AppColors.borderDark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md.spMin),
          borderSide: const BorderSide(color: AppColors.borderDark),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md.spMin,
          vertical: AppSpacing.md.spMin,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: Size.fromHeight(48.spMin),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md.spMin),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 1,
        indicatorColor: colorScheme.secondaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        surfaceTintColor: colorScheme.surfaceTint,
      ),
      extensions: const <ThemeExtension<dynamic>>[tokens],
    );
  }

  static TextTheme _buildTextTheme(Color baseColor) {
    return TextTheme(
      headlineSmall: TextStyle(
        fontSize: 22.spMin,
        fontWeight: FontWeight.w700,
        color: baseColor,
      ),
      titleMedium: TextStyle(
        fontSize: 16.spMin,
        fontWeight: FontWeight.w600,
        color: baseColor,
      ),
      bodyMedium: TextStyle(
        fontSize: 14.spMin,
        fontWeight: FontWeight.w400,
        color: baseColor,
      ),
      bodySmall: TextStyle(
        fontSize: 12.spMin,
        fontWeight: FontWeight.w400,
        color: baseColor,
      ),
    );
  }
}
