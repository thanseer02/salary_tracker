import 'package:material_ui/material_ui.dart';

/// Single source of truth for Salary Planner colors.
/// One primary emerald family, neutral surfaces, and semantic status colors.
class AppColors {
  const AppColors._();

  // Primary emerald
  static const Color primaryLight = Color(0xFF0F766E);
  static const Color primaryContainerLight = Color(0xFFCCFBF1);
  static const Color onPrimaryContainerLight = Color(0xFF042F2E);

  static const Color primaryDark = Color(0xFF2DD4BF);
  static const Color onPrimaryDark = Color(0xFF042F2E);
  static const Color primaryContainerDark = Color(0xFF115E59);
  static const Color onPrimaryContainerDark = Color(0xFFCCFBF1);

  // Neutral surfaces
  static const Color bgLight = Color(0xFFF8FAFC);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceSubtleLight = Color(0xFFF1F5F9);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF475569);
  static const Color textMutedLight = Color(0xFF64748B);

  static const Color bgDark = Color(0xFF0B1220);
  static const Color surfaceDark = Color(0xFF111A2E);
  static const Color surfaceSubtleDark = Color(0xFF1A253D);
  static const Color borderDark = Color(0xFF24324F);
  static const Color textPrimaryDark = Color(0xFFF1F5F9);
  static const Color textSecondaryDark = Color(0xFFCBD5E1);
  static const Color textMutedDark = Color(0xFF94A3B8);

  // Semantic
  static const Color successLight = Color(0xFF15803D);
  static const Color successBgLight = Color(0xFFDCFCE7);
  static const Color successDark = Color(0xFF4ADE80);
  static const Color successBgDark = Color(0xFF052E16);

  static const Color warningLight = Color(0xFFB45309);
  static const Color warningBgLight = Color(0xFFFEF3C7);
  static const Color warningDark = Color(0xFFFBBF24);
  static const Color warningBgDark = Color(0xFF451A03);

  static const Color errorLight = Color(0xFFDC2626);
  static const Color errorBgLight = Color(0xFFFEE2E2);
  static const Color errorDark = Color(0xFFF87171);
  static const Color errorBgDark = Color(0xFF450A0A);

  // Bucket accents (harmonized with emerald primary)
  static const Color essentialsLight = Color(0xFF475569);
  static const Color savingsLight = Color(0xFF0F766E);
  static const Color flexibleLight = Color(0xFFD97706);

  static const Color essentialsDark = Color(0xFF94A3B8);
  static const Color savingsDark = Color(0xFF2DD4BF);
  static const Color flexibleDark = Color(0xFFFBBF24);
}

@immutable
class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  const AppThemeExtension({
    required this.essentials,
    required this.savings,
    required this.flexible,
    required this.success,
    required this.successBg,
    required this.warning,
    required this.warningBg,
    required this.error,
    required this.errorBg,
    required this.cardBorder,
    required this.surfaceSubtle,
    required this.textMuted,
  });

  final Color essentials;
  final Color savings;
  final Color flexible;
  final Color success;
  final Color successBg;
  final Color warning;
  final Color warningBg;
  final Color error;
  final Color errorBg;
  final Color cardBorder;
  final Color surfaceSubtle;
  final Color textMuted;

  static const light = AppThemeExtension(
    essentials: AppColors.essentialsLight,
    savings: AppColors.savingsLight,
    flexible: AppColors.flexibleLight,
    success: AppColors.successLight,
    successBg: AppColors.successBgLight,
    warning: AppColors.warningLight,
    warningBg: AppColors.warningBgLight,
    error: AppColors.errorLight,
    errorBg: AppColors.errorBgLight,
    cardBorder: AppColors.borderLight,
    surfaceSubtle: AppColors.surfaceSubtleLight,
    textMuted: AppColors.textMutedLight,
  );

  static const dark = AppThemeExtension(
    essentials: AppColors.essentialsDark,
    savings: AppColors.savingsDark,
    flexible: AppColors.flexibleDark,
    success: AppColors.successDark,
    successBg: AppColors.successBgDark,
    warning: AppColors.warningDark,
    warningBg: AppColors.warningBgDark,
    error: AppColors.errorDark,
    errorBg: AppColors.errorBgDark,
    cardBorder: AppColors.borderDark,
    surfaceSubtle: AppColors.surfaceSubtleDark,
    textMuted: AppColors.textMutedDark,
  );

  @override
  AppThemeExtension copyWith({
    Color? essentials,
    Color? savings,
    Color? flexible,
    Color? success,
    Color? successBg,
    Color? warning,
    Color? warningBg,
    Color? error,
    Color? errorBg,
    Color? cardBorder,
    Color? surfaceSubtle,
    Color? textMuted,
  }) {
    return AppThemeExtension(
      essentials: essentials ?? this.essentials,
      savings: savings ?? this.savings,
      flexible: flexible ?? this.flexible,
      success: success ?? this.success,
      successBg: successBg ?? this.successBg,
      warning: warning ?? this.warning,
      warningBg: warningBg ?? this.warningBg,
      error: error ?? this.error,
      errorBg: errorBg ?? this.errorBg,
      cardBorder: cardBorder ?? this.cardBorder,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      textMuted: textMuted ?? this.textMuted,
    );
  }

  @override
  AppThemeExtension lerp(ThemeExtension<AppThemeExtension>? other, double t) {
    if (other is! AppThemeExtension) return this;
    return AppThemeExtension(
      essentials: Color.lerp(essentials, other.essentials, t)!,
      savings: Color.lerp(savings, other.savings, t)!,
      flexible: Color.lerp(flexible, other.flexible, t)!,
      success: Color.lerp(success, other.success, t)!,
      successBg: Color.lerp(successBg, other.successBg, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningBg: Color.lerp(warningBg, other.warningBg, t)!,
      error: Color.lerp(error, other.error, t)!,
      errorBg: Color.lerp(errorBg, other.errorBg, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
    );
  }
}

extension AppThemeContext on BuildContext {
  AppThemeExtension get tokens =>
      Theme.of(this).extension<AppThemeExtension>() ?? AppThemeExtension.light;

  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
}
