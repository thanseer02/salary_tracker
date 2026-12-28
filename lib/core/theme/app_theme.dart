import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/design_tokens.dart';
import 'app_colors.dart';

/// Material 3 ThemeData (light & dark) parameterized by [AppAccent].
class AppTheme {
  const AppTheme._();

  static const String _fontFamily = 'Plus Jakarta Sans';
  static const List<String> _fontFallback = ['Noto Sans', 'Roboto', 'sans-serif'];

  static ThemeData light([AppAccent accent = AppAccent.emerald]) {
    final p = AppAccentPalette.of(accent);
    final tokens = AppThemeExtension.lightFor(accent);
    final colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: p.primaryLight,
      onPrimary: p.onPrimaryLight,
      primaryContainer: p.primaryContainerLight,
      onPrimaryContainer: p.onPrimaryContainerLight,
      secondary: p.primaryLight,
      onSecondary: p.onPrimaryLight,
      secondaryContainer: AppColors.surfaceSubtleLight,
      onSecondaryContainer: AppColors.textPrimaryLight,
      error: AppColors.errorLight,
      onError: const Color(0xFFFFFFFF),
      errorContainer: AppColors.errorBgLight,
      onErrorContainer: AppColors.errorLight,
      surface: AppColors.surfaceLight,
      onSurface: AppColors.textPrimaryLight,
      onSurfaceVariant: AppColors.textSecondaryLight,
      outline: AppColors.borderLight,
      outlineVariant: AppColors.borderLight,
      shadow: const Color(0xFF111A16),
    );

    return _buildTheme(
      colorScheme: colorScheme,
      tokens: tokens,
      scaffoldBg: AppColors.bgLight,
      textPrimary: AppColors.textPrimaryLight,
      textSecondary: AppColors.textSecondaryLight,
    );
  }

  static ThemeData dark([AppAccent accent = AppAccent.emerald]) {
    final p = AppAccentPalette.of(accent);
    final tokens = AppThemeExtension.darkFor(accent);
    final colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: p.primaryDark,
      onPrimary: p.onPrimaryDark,
      primaryContainer: p.primaryContainerDark,
      onPrimaryContainer: p.onPrimaryContainerDark,
      secondary: p.primaryDark,
      onSecondary: p.onPrimaryDark,
      secondaryContainer: AppColors.surfaceSubtleDark,
      onSecondaryContainer: AppColors.textPrimaryDark,
      error: AppColors.errorDark,
      onError: AppColors.errorBgDark,
      errorContainer: AppColors.errorBgDark,
      onErrorContainer: AppColors.errorDark,
      surface: AppColors.surfaceDark,
      onSurface: AppColors.textPrimaryDark,
      onSurfaceVariant: AppColors.textSecondaryDark,
      outline: AppColors.borderDark,
      outlineVariant: AppColors.borderDark,
      shadow: const Color(0xFF000000),
    );

    return _buildTheme(
      colorScheme: colorScheme,
      tokens: tokens,
      scaffoldBg: AppColors.bgDark,
      textPrimary: AppColors.textPrimaryDark,
      textSecondary: AppColors.textSecondaryDark,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required AppThemeExtension tokens,
    required Color scaffoldBg,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    final textTheme = _buildTextTheme(textPrimary, textSecondary);
    final controlRadius = BorderRadius.circular(AppRadius.md.spMin);
    final cardRadius = BorderRadius.circular(AppRadius.lg.spMin);

    return ThemeData(
      useMaterial3: true,
      brightness: colorScheme.brightness,
      fontFamily: _fontFamily,
      fontFamilyFallback: _fontFallback,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBg,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: cardRadius,
          side: BorderSide(color: tokens.cardBorder, width: 1),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: tokens.cardBorder,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.surfaceSubtle,
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md.spMin,
          vertical: AppSpacing.sm.spMin,
        ),
        border: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: tokens.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: tokens.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: colorScheme.error),
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(color: textSecondary),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: Size.fromHeight(AppSpacing.buttonHeight.spMin),
          shape: RoundedRectangleBorder(borderRadius: controlRadius),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: Size.fromHeight(AppSpacing.buttonHeight.spMin),
          side: BorderSide(color: tokens.cardBorder),
          shape: RoundedRectangleBorder(borderRadius: controlRadius),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: Size(
            AppSpacing.minTouchTarget.spMin,
            AppSpacing.minTouchTarget.spMin,
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surface,
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl.spMin),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: controlRadius),
      ),
      extensions: <ThemeExtension<dynamic>>[tokens],
    );
  }

  static TextTheme _buildTextTheme(Color primary, Color secondary) {
    TextStyle base(double size, FontWeight weight, Color color,
            {double letterSpacing = 0, List<FontFeature>? features}) =>
        TextStyle(
          fontFamily: _fontFamily,
          fontFamilyFallback: _fontFallback,
          fontSize: size.spMin,
          fontWeight: weight,
          letterSpacing: letterSpacing,
          color: color,
          fontFeatures: features,
        );

    return TextTheme(
      displaySmall: base(
        34,
        FontWeight.w700,
        primary,
        letterSpacing: -0.5,
        features: const [FontFeature.tabularFigures()],
      ),
      headlineMedium: base(
        26,
        FontWeight.w700,
        primary,
        letterSpacing: -0.3,
        features: const [FontFeature.tabularFigures()],
      ),
      titleLarge: base(22, FontWeight.w700, primary, letterSpacing: -0.2),
      titleMedium: base(16, FontWeight.w600, primary),
      titleSmall: base(14, FontWeight.w600, primary),
      bodyLarge: base(16, FontWeight.w400, primary),
      bodyMedium: base(14, FontWeight.w400, primary),
      bodySmall: base(12, FontWeight.w400, secondary),
      labelLarge: base(14, FontWeight.w600, primary),
      labelMedium: base(12, FontWeight.w500, secondary, letterSpacing: 0.2),
      labelSmall: base(11, FontWeight.w500, secondary, letterSpacing: 0.2),
    );
  }
}
