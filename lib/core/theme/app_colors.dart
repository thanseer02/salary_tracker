import 'package:material_ui/material_ui.dart';

/// Selectable accent themes. Neutral surfaces, semantic colors, and graph
/// colors remain consistent across all accents.
enum AppAccent { emerald, ocean, violet, rose }

@immutable
class AppAccentPalette {
  const AppAccentPalette({
    required this.primaryLight,
    required this.onPrimaryLight,
    required this.primaryContainerLight,
    required this.onPrimaryContainerLight,
    required this.primaryDark,
    required this.onPrimaryDark,
    required this.primaryContainerDark,
    required this.onPrimaryContainerDark,
    required this.gradientEnd,
  });

  final Color primaryLight;
  final Color onPrimaryLight;
  final Color primaryContainerLight;
  final Color onPrimaryContainerLight;

  final Color primaryDark;
  final Color onPrimaryDark;
  final Color primaryContainerDark;
  final Color onPrimaryContainerDark;

  final Color gradientEnd;

  LinearGradient get heroGradient => LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [primaryLight, gradientEnd],
      );

  static const Map<AppAccent, AppAccentPalette> all = {
    AppAccent.emerald: AppAccentPalette(
      primaryLight: Color(0xFF047857),
      onPrimaryLight: Color(0xFFFFFFFF),
      primaryContainerLight: Color(0xFFD1FAE5),
      onPrimaryContainerLight: Color(0xFF022C22),
      primaryDark: Color(0xFF34D399),
      onPrimaryDark: Color(0xFF022C22),
      primaryContainerDark: Color(0xFF064E3B),
      onPrimaryContainerDark: Color(0xFFECF3EF),
      gradientEnd: Color(0xFF10B981),
    ),
    AppAccent.ocean: AppAccentPalette(
      primaryLight: Color(0xFF1D4ED8),
      onPrimaryLight: Color(0xFFFFFFFF),
      primaryContainerLight: Color(0xFFDBEAFE),
      onPrimaryContainerLight: Color(0xFF172554),
      primaryDark: Color(0xFF60A5FA),
      onPrimaryDark: Color(0xFF0F172A),
      primaryContainerDark: Color(0xFF1E3A8A),
      onPrimaryContainerDark: Color(0xFFEFF6FF),
      gradientEnd: Color(0xFF3B82F6),
    ),
    AppAccent.violet: AppAccentPalette(
      primaryLight: Color(0xFF6D28D9),
      onPrimaryLight: Color(0xFFFFFFFF),
      primaryContainerLight: Color(0xFFEDE9FE),
      onPrimaryContainerLight: Color(0xFF2E1065),
      primaryDark: Color(0xFFA78BFA),
      onPrimaryDark: Color(0xFF1E1B4B),
      primaryContainerDark: Color(0xFF4C1D95),
      onPrimaryContainerDark: Color(0xFFF5F3FF),
      gradientEnd: Color(0xFF8B5CF6),
    ),
    AppAccent.rose: AppAccentPalette(
      primaryLight: Color(0xFFBE123C),
      onPrimaryLight: Color(0xFFFFFFFF),
      primaryContainerLight: Color(0xFFFFE4E6),
      onPrimaryContainerLight: Color(0xFF4C0519),
      primaryDark: Color(0xFFFB7185),
      onPrimaryDark: Color(0xFF2D0A14),
      primaryContainerDark: Color(0xFF881337),
      onPrimaryContainerDark: Color(0xFFFFF1F2),
      gradientEnd: Color(0xFFF43F5E),
    ),
  };

  static AppAccentPalette of(AppAccent accent) =>
      all[accent] ?? all[AppAccent.emerald]!;
}

/// "Emerald Calm" base color tokens for Salary Planner.
class AppColors {
  const AppColors._();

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

  // Semantic (consistent across all accents)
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

  // Graph / bucket colors (consistent across all accents)
  static const Color essentialsLight = Color(0xFF4F46E5);
  static const Color savingsLight = Color(0xFF059669);
  static const Color flexibleLight = Color(0xFFD97706);

  static const Color essentialsDark = Color(0xFF818CF8);
  static const Color savingsDark = Color(0xFF34D399);
  static const Color flexibleDark = Color(0xFFFBBF24);

  static const Color onHeroGradient = Color(0xFFFFFFFF);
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
    required this.heroGradient,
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
  final LinearGradient heroGradient;
  final double glassBlurSigma;
  final Color glassTintTop;
  final Color glassTintBottom;
  final Color glassRimTopLeft;
  final Color glassRimBottomRight;
  final Color glassSolidFallback;

  factory AppThemeExtension.lightFor(AppAccent accent) {
    final p = AppAccentPalette.of(accent);
    return AppThemeExtension(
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
      heroGradient: p.heroGradient,
      glassBlurSigma: 20.0,
      glassTintTop: Color.alphaBlend(
        p.primaryLight.withValues(alpha: 0.04),
        const Color(0xB3FFFFFF),
      ),
      glassTintBottom: const Color(0x80FFFFFF),
      glassRimTopLeft: const Color(0x99FFFFFF),
      glassRimBottomRight: const Color(0x1AE2E8E5),
      glassSolidFallback: const Color(0xFFFFFFFF),
    );
  }

  factory AppThemeExtension.darkFor(AppAccent accent) {
    final p = AppAccentPalette.of(accent);
    return AppThemeExtension(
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
      heroGradient: p.heroGradient,
      glassBlurSigma: 20.0,
      glassTintTop: Color.alphaBlend(
        p.primaryDark.withValues(alpha: 0.05),
        const Color(0xAD161E1B),
      ),
      glassTintBottom: const Color(0x7A161E1B),
      glassRimTopLeft: const Color(0x47ECF3EF),
      glassRimBottomRight: const Color(0x0DECF3EF),
      glassSolidFallback: const Color(0xFF161E1B),
    );
  }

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
    LinearGradient? heroGradient,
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
      heroGradient: heroGradient ?? this.heroGradient,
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
      essentials: Color.lerp(essentials, other.essentials, t) ?? essentials,
      savings: Color.lerp(savings, other.savings, t) ?? savings,
      flexible: Color.lerp(flexible, other.flexible, t) ?? flexible,
      success: Color.lerp(success, other.success, t) ?? success,
      successBg: Color.lerp(successBg, other.successBg, t) ?? successBg,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
      warningBg: Color.lerp(warningBg, other.warningBg, t) ?? warningBg,
      error: Color.lerp(error, other.error, t) ?? error,
      errorBg: Color.lerp(errorBg, other.errorBg, t) ?? errorBg,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t) ?? cardBorder,
      surfaceSubtle:
          Color.lerp(surfaceSubtle, other.surfaceSubtle, t) ?? surfaceSubtle,
      textMuted: Color.lerp(textMuted, other.textMuted, t) ?? textMuted,
      heroGradient:
          LinearGradient.lerp(heroGradient, other.heroGradient, t) ??
              heroGradient,
      glassBlurSigma:
          glassBlurSigma + (other.glassBlurSigma - glassBlurSigma) * t,
      glassTintTop:
          Color.lerp(glassTintTop, other.glassTintTop, t) ?? glassTintTop,
      glassTintBottom: Color.lerp(glassTintBottom, other.glassTintBottom, t) ??
          glassTintBottom,
      glassRimTopLeft: Color.lerp(glassRimTopLeft, other.glassRimTopLeft, t) ??
          glassRimTopLeft,
      glassRimBottomRight:
          Color.lerp(glassRimBottomRight, other.glassRimBottomRight, t) ??
              glassRimBottomRight,
      glassSolidFallback:
          Color.lerp(glassSolidFallback, other.glassSolidFallback, t) ??
              glassSolidFallback,
    );
  }
}

extension AppThemeContext on BuildContext {
  AppThemeExtension get tokens =>
      Theme.of(this).extension<AppThemeExtension>() ??
      AppThemeExtension.lightFor(AppAccent.emerald);

  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
}
