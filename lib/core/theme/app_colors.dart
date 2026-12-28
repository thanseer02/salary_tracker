import 'package:material_ui/material_ui.dart';

/// "Emerald Calm" color tokens for Salary Planner.
class AppColors {
  const AppColors._();

  // Primary emerald
  static const Color primaryLight = Color(0xFF047857);
  static const Color onPrimaryLight = Color(0xFFFFFFFF);
  static const Color primaryContainerLight = Color(0xFFD1FAE5);
  static const Color onPrimaryContainerLight = Color(0xFF022C22);

  static const Color primaryDark = Color(0xFF34D399);
  static const Color onPrimaryDark = Color(0xFF022C22);
  static const Color primaryContainerDark = Color(0xFF064E3B);
  static const Color onPrimaryContainerDark = Color(0xFFECF3EF);

  // Neutral surfaces
  static const Color bgLight = Color(0xFFF6F8F7);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceSubtleLight = Color(0xFFEDF2EF);
  static const Color borderLight = Color(0xFFE2E8E5);
  static const Color textPrimaryLight = Color(0xFF111A16);
  static const Color textSecondaryLight = Color(0xFF5B6B63);

  static const Color bgDark = Color(0xFF0D1311);
  static const Color surfaceDark = Color(0xFF161E1B);
  static const Color surfaceSubtleDark = Color(0xFF1E2925);
  static const Color borderDark = Color(0xFF27332E);
  static const Color textPrimaryDark = Color(0xFFECF3EF);
  static const Color textSecondaryDark = Color(0xFF9DB0A6);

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

  // Graph / bucket colors
  static const Color essentialsLight = Color(0xFF4F46E5);
  static const Color savingsLight = Color(0xFF059669);
  static const Color flexibleLight = Color(0xFFD97706);

  static const Color essentialsDark = Color(0xFF818CF8);
  static const Color savingsDark = Color(0xFF34D399);
  static const Color flexibleDark = Color(0xFFFBBF24);

  /// The single app gradient — reserved for Splash and the main Home card.
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF047857), Color(0xFF10B981)],
  );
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
    required this.glassBlurSigma,
    required this.glassTintTop,
    required this.glassTintBottom,
    required this.glassRimTopLeft,
    required this.glassRimBottomRight,
    required this.glassSolidFallback,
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
  final double glassBlurSigma;
  final Color glassTintTop;
  final Color glassTintBottom;
  final Color glassRimTopLeft;
  final Color glassRimBottomRight;
  final Color glassSolidFallback;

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
    textMuted: AppColors.textSecondaryLight,
    glassBlurSigma: 20.0,
    glassTintTop: Color(0xB3FFFFFF), // 70%
    glassTintBottom: Color(0x80FFFFFF), // 50%
    glassRimTopLeft: Color(0x99FFFFFF), // 60%
    glassRimBottomRight: Color(0x1AE2E8E5), // 10%
    glassSolidFallback: Color(0xFFFFFFFF),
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
    textMuted: AppColors.textSecondaryDark,
    glassBlurSigma: 20.0,
    glassTintTop: Color(0xAD161E1B), // 68%
    glassTintBottom: Color(0x7A161E1B), // 48%
    glassRimTopLeft: Color(0x47ECF3EF), // 28%
    glassRimBottomRight: Color(0x0DECF3EF), // 5%
    glassSolidFallback: Color(0xFF161E1B),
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
    double? glassBlurSigma,
    Color? glassTintTop,
    Color? glassTintBottom,
    Color? glassRimTopLeft,
    Color? glassRimBottomRight,
    Color? glassSolidFallback,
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
      glassBlurSigma: glassBlurSigma ?? this.glassBlurSigma,
      glassTintTop: glassTintTop ?? this.glassTintTop,
      glassTintBottom: glassTintBottom ?? this.glassTintBottom,
      glassRimTopLeft: glassRimTopLeft ?? this.glassRimTopLeft,
      glassRimBottomRight: glassRimBottomRight ?? this.glassRimBottomRight,
      glassSolidFallback: glassSolidFallback ?? this.glassSolidFallback,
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
      glassBlurSigma:
          glassBlurSigma + (other.glassBlurSigma - glassBlurSigma) * t,
      glassTintTop: Color.lerp(glassTintTop, other.glassTintTop, t)!,
      glassTintBottom: Color.lerp(glassTintBottom, other.glassTintBottom, t)!,
      glassRimTopLeft: Color.lerp(glassRimTopLeft, other.glassRimTopLeft, t)!,
      glassRimBottomRight:
          Color.lerp(glassRimBottomRight, other.glassRimBottomRight, t)!,
      glassSolidFallback:
          Color.lerp(glassSolidFallback, other.glassSolidFallback, t)!,
    );
  }
}

extension AppThemeContext on BuildContext {
  AppThemeExtension get tokens =>
      Theme.of(this).extension<AppThemeExtension>() ?? AppThemeExtension.light;

  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
}
