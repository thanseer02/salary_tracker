import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/design_tokens.dart';
import 'app_colors.dart';

/// Single source of truth for Material 3 light & dark themes.
class AppTheme {
  const AppTheme._();

  static ThemeData light() {
    const tokens = AppThemeExtension.light;
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primaryLight,
      onPrimary: Color(0xFFFFFFFF),
      primaryContainer: AppColors.primaryContainerLight,
      onPrimaryContainer: AppColors.onPrimaryContainerLight,
      secondary: AppColors.primaryLight,
      onSecondary: Color(0xFFFFFFFF),
      secondaryContainer: AppColors.surfaceSubtleLight,
      onSecondaryContainer: AppColors.textPrimaryLight,
      error: AppColors.errorLight,
      onError: Color(0xFFFFFFFF),
      errorContainer: AppColors.errorBgLight,
      onErrorContainer: AppColors.errorLight,
      surface: AppColors.surfaceLight,
      onSurface: AppColors.textPrimaryLight,
      onSurfaceVariant: AppColors.textSecondaryLight,
      outline: AppColors.borderLight,
      outlineVariant: AppColors.borderLight,
      shadow: Color(0xFF0F172A),
    );

    return _buildTheme(
      colorScheme: colorScheme,
      tokens: tokens,
      scaffoldBg: AppColors.bgLight,
      textPrimary: AppColors.textPrimaryLight,
      textMuted: AppColors.textMutedLight,
    );
  }

  static ThemeData dark() {
    const tokens = AppThemeExtension.dark;
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.primaryDark,
      onPrimary: AppColors.onPrimaryDark,
      primaryContainer: AppColors.primaryContainerDark,
      onPrimaryContainer: AppColors.onPrimaryContainerDark,
      secondary: AppColors.primaryDark,
      onSecondary: AppColors.onPrimaryDark,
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
      shadow: Color(0xFF000000),
    );

    return _buildTheme(
      colorScheme: colorScheme,
      tokens: tokens,
      scaffoldBg: AppColors.bgDark,
      textPrimary: AppColors.textPrimaryDark,
      textMuted: AppColors.textMutedDark,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required AppThemeExtension tokens,
    required Color scaffoldBg,
    required Color textPrimary,
    required Color textMuted,
  }) {
    final textTheme = _buildTextTheme(textPrimary, textMuted);
    final radiusMd = BorderRadius.circular(AppRadius.md.spMin);
    final radiusLg = BorderRadius.circular(AppRadius.lg.spMin);

    return ThemeData(
      useMaterial3: true,
      brightness: colorScheme.brightness,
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
          borderRadius: radiusLg,
          side: BorderSide(color: tokens.cardBorder),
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
          borderRadius: radiusMd,
          borderSide: BorderSide(color: tokens.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radiusMd,
          borderSide: BorderSide(color: tokens.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radiusMd,
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: radiusMd,
          borderSide: BorderSide(color: colorScheme.error),
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(color: textMuted),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: Size.fromHeight(AppSpacing.minTouchTarget.spMin),
          shape: RoundedRectangleBorder(borderRadius: radiusMd),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: Size.fromHeight(AppSpacing.minTouchTarget.spMin),
          side: BorderSide(color: tokens.cardBorder),
          shape: RoundedRectangleBorder(borderRadius: radiusMd),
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
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        height: 68.spMin,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        indicatorColor: colorScheme.primaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22.spMin,
            color: selected ? colorScheme.primary : textMuted,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? colorScheme.primary : textMuted,
          );
        }),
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
        shape: RoundedRectangleBorder(borderRadius: radiusMd),
      ),
      extensions: <ThemeExtension<dynamic>>[tokens],
    );
  }

  /// Large, bold money figures paired with quiet labels.
  static TextTheme _buildTextTheme(Color primary, Color muted) {
    return TextTheme(
      displaySmall: TextStyle(
        fontSize: 32.spMin,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        color: primary,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      headlineMedium: TextStyle(
        fontSize: 24.spMin,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: primary,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      titleLarge: TextStyle(
        fontSize: 20.spMin,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: primary,
      ),
      titleMedium: TextStyle(
        fontSize: 16.spMin,
        fontWeight: FontWeight.w600,
        color: primary,
      ),
      titleSmall: TextStyle(
        fontSize: 14.spMin,
        fontWeight: FontWeight.w600,
        color: primary,
      ),
      bodyLarge: TextStyle(
        fontSize: 16.spMin,
        fontWeight: FontWeight.w400,
        color: primary,
      ),
      bodyMedium: TextStyle(
        fontSize: 14.spMin,
        fontWeight: FontWeight.w400,
        color: primary,
      ),
      bodySmall: TextStyle(
        fontSize: 12.spMin,
        fontWeight: FontWeight.w400,
        color: muted,
      ),
      labelLarge: TextStyle(
        fontSize: 14.spMin,
        fontWeight: FontWeight.w600,
        color: primary,
      ),
      labelMedium: TextStyle(
        fontSize: 12.spMin,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
        color: muted,
      ),
      labelSmall: TextStyle(
        fontSize: 11.spMin,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.2,
        color: muted,
      ),
    );
  }
}
