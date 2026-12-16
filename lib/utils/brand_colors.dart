import 'package:material_ui/material_ui.dart';

/// Semantic brand color tokens following the Lumora design system.
@immutable
class AppBrandColors extends ThemeExtension<AppBrandColors> {
  const AppBrandColors({
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.background,
    required this.surface,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.outlineVariant,
    required this.success,
    required this.onSuccess,
    required this.warning,
    required this.danger,
  });

  final Color primary;
  final Color onPrimary;
  final Color secondary;
  final Color background;
  final Color surface;
  final Color surfaceContainer;
  final Color surfaceContainerHigh;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color outlineVariant;
  final Color success;
  final Color onSuccess;
  final Color warning;
  final Color danger;

  static const light = AppBrandColors(
    primary: Color(0xFF49363C),
    onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFF7A5860),
    background: Color(0xFFFCF8F7),
    surface: Color(0xFFFFFFFF),
    surfaceContainer: Color(0xFFF2E1E4),
    surfaceContainerHigh: Color(0xFFEAD8D0),
    onSurface: Color(0xFF49363C),
    onSurfaceVariant: Color(0xFF746266),
    outlineVariant: Color(0xFFEDE2E2),
    success: Color(0xFF2E6F40),
    onSuccess: Color(0xFFFFFFFF),
    warning: Color(0xFFB26A00),
    danger: Color(0xFFBA1A1A),
  );

  static const dark = AppBrandColors(
    primary: Color(0xFFF7EBEC),
    onPrimary: Color(0xFF21191C),
    secondary: Color(0xFFD4A0AA),
    background: Color(0xFF171416),
    surface: Color(0xFF211B1E),
    surfaceContainer: Color(0xFF292126),
    surfaceContainerHigh: Color(0xFF3A2D32),
    onSurface: Color(0xFFF7EBEC),
    onSurfaceVariant: Color(0xFFCBB8BC),
    outlineVariant: Color(0xFF49383E),
    success: Color(0xFF8FAE91),
    onSuccess: Color(0xFF21191C),
    warning: Color(0xFFE5A93C),
    danger: Color(0xFFDF8989),
  );

  @override
  AppBrandColors copyWith({
    Color? primary,
    Color? onPrimary,
    Color? secondary,
    Color? background,
    Color? surface,
    Color? surfaceContainer,
    Color? surfaceContainerHigh,
    Color? onSurface,
    Color? onSurfaceVariant,
    Color? outlineVariant,
    Color? success,
    Color? onSuccess,
    Color? warning,
    Color? danger,
  }) {
    return AppBrandColors(
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      secondary: secondary ?? this.secondary,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceContainer: surfaceContainer ?? this.surfaceContainer,
      surfaceContainerHigh: surfaceContainerHigh ?? this.surfaceContainerHigh,
      onSurface: onSurface ?? this.onSurface,
      onSurfaceVariant: onSurfaceVariant ?? this.onSurfaceVariant,
      outlineVariant: outlineVariant ?? this.outlineVariant,
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
    );
  }

  @override
  AppBrandColors lerp(ThemeExtension<AppBrandColors>? other, double t) {
    if (other is! AppBrandColors) return this;
    return AppBrandColors(
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceContainer: Color.lerp(surfaceContainer, other.surfaceContainer, t)!,
      surfaceContainerHigh: Color.lerp(surfaceContainerHigh, other.surfaceContainerHigh, t)!,
      onSurface: Color.lerp(onSurface, other.onSurface, t)!,
      onSurfaceVariant: Color.lerp(onSurfaceVariant, other.onSurfaceVariant, t)!,
      outlineVariant: Color.lerp(outlineVariant, other.outlineVariant, t)!,
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
    );
  }
}

extension BrandColorsContext on BuildContext {
  AppBrandColors get brand =>
      Theme.of(this).extension<AppBrandColors>() ?? AppBrandColors.light;
}
