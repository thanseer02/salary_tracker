import 'package:material_ui/material_ui.dart';

class AppColors {
  const AppColors._();

  // Primary: deep emerald / teal
  static const Color primaryLight = Color(0xFF10B981);
  static const Color primaryDark = Color(0xFF10B981);
  static const Color teal = Color(0xFF14B8A6);

  // Secondary: indigo
  static const Color secondaryLight = Color(0xFF4F46E5);
  static const Color secondaryDark = Color(0xFF818CF8);

  // Surfaces
  static const Color bgLight = Color(0xFFECFDF5);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color bgDark = Color(0xFF063B2C);
  static const Color cardDark = Color(0xFF0B4F3C);
  static const Color cardHighDark = Color(0xFF1A2440);

  // Text & Borders
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF475569);
  static const Color borderLight = Color(0xFFE2E8F0);

  static const Color textPrimaryDark = Color(0xFFF1F5F9);
  static const Color textSecondaryDark = Color(0xFF8B97AD);
  static const Color borderDark = Color(0x14FFFFFF);

  // Bucket colors
  static const Color essentials = Color(0xFF6366F1);
  static const Color savings = Color(0xFF10B981);
  static const Color flexible = Color(0xFFF59E0B);

  // Semantic
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
}

@immutable
class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  const AppThemeExtension({
    required this.essentials,
    required this.savings,
    required this.flexible,
    required this.success,
    required this.warning,
    required this.error,
    required this.cardBorder,
    required this.surfaceSubtle,
  });

  final Color essentials;
  final Color savings;
  final Color flexible;
  final Color success;
  final Color warning;
  final Color error;
  final Color cardBorder;
  final Color surfaceSubtle;

  static const light = AppThemeExtension(
    essentials: AppColors.essentials,
    savings: AppColors.savings,
    flexible: AppColors.flexible,
    success: AppColors.success,
    warning: AppColors.warning,
    error: AppColors.error,
    cardBorder: AppColors.borderLight,
    surfaceSubtle: Color(0xFFF1F5F9),
  );

  static const dark = AppThemeExtension(
    essentials: AppColors.essentials,
    savings: AppColors.savings,
    flexible: Color(0xFFFBBF24),
    success: Color(0xFF22C55E),
    warning: Color(0xFFFBBF24),
    error: Color(0xFFF87171),
    cardBorder: AppColors.borderDark,
    surfaceSubtle: AppColors.cardHighDark,
  );

  @override
  AppThemeExtension copyWith({
    Color? essentials,
    Color? savings,
    Color? flexible,
    Color? success,
    Color? warning,
    Color? error,
    Color? cardBorder,
    Color? surfaceSubtle,
  }) {
    return AppThemeExtension(
      essentials: essentials ?? this.essentials,
      savings: savings ?? this.savings,
      flexible: flexible ?? this.flexible,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      cardBorder: cardBorder ?? this.cardBorder,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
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
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
    );
  }
}

extension AppThemeContext on BuildContext {
  AppThemeExtension get tokens =>
      Theme.of(this).extension<AppThemeExtension>() ?? AppThemeExtension.light;
}
