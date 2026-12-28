import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/design_tokens.dart';
import '../theme/app_colors.dart';

/// Unified liquid glass surface system driven by Emerald Calm theme tokens.
/// Automatically falls back to a crisp solid surface in high-contrast mode
/// or when [useBlur] is false (use [useBlur]: false inside long scrolling lists
/// and never nest one blur inside another).
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.borderRadius,
    this.padding,
    this.sigma,
    this.useBlur = true,
    this.showShadow = true,
  });

  final Widget child;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final double? sigma;
  final bool useBlur;
  final bool showShadow;

  // ~1.4x saturation boost matrix matching GlassNavBar.
  static const _saturationMatrix = <double>[
    1.28, -0.24, -0.04, 0, 0,
    -0.08, 1.16, -0.08, 0, 0,
    -0.04, -0.24, 1.28, 0, 0,
    0, 0, 0, 1, 0,
  ];

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final tokens = context.tokens;
    final radius = borderRadius ?? BorderRadius.circular(AppRadius.pill.spMin);
    final highContrast = MediaQuery.highContrastOf(context);
    final blurEnabled = useBlur && !highContrast;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tintTop = blurEnabled
        ? tokens.glassTintTop
        : tokens.glassSolidFallback.withValues(alpha: isDark ? 0.78 : 0.86);
    final tintBottom = blurEnabled
        ? tokens.glassTintBottom
        : tokens.glassSolidFallback.withValues(alpha: isDark ? 0.64 : 0.72);
    final specularAlpha = isDark ? 0.14 : 0.48;

    final inner = CustomPaint(
      foregroundPainter: WaterDropOverlayPainter(
        topLeftColor:
            highContrast ? tokens.cardBorder : tokens.glassRimTopLeft,
        bottomRightColor:
            highContrast ? tokens.cardBorder : tokens.glassRimBottomRight,
        highlightColor: cs.onPrimary.withValues(alpha: highContrast ? 0 : specularAlpha),
        refractColor: cs.primary.withValues(alpha: highContrast ? 0 : (isDark ? 0.10 : 0.06)),
        radius: radius,
        strokeWidth: 1.15.spMin,
      ),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: radius,
          color: highContrast ? tokens.glassSolidFallback : null,
          gradient: highContrast
              ? null
              : LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [tintTop, tintBottom],
                ),
        ),
        child: child,
      ),
    );

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: showShadow && !highContrast
            ? [
                BoxShadow(
                  color: cs.shadow.withValues(alpha: isDark ? 0.24 : 0.08),
                  blurRadius: 22.spMin,
                  offset: Offset(0, 8.spMin),
                ),
                BoxShadow(
                  color: cs.primary.withValues(alpha: isDark ? 0.08 : 0.05),
                  blurRadius: 12.spMin,
                  offset: Offset(0, 2.spMin),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: blurEnabled
            ? BackdropFilter(
                filter: ImageFilter.compose(
                  outer: ImageFilter.blur(
                    sigmaX: sigma ?? tokens.glassBlurSigma,
                    sigmaY: sigma ?? tokens.glassBlurSigma,
                  ),
                  inner: const ColorFilter.matrix(_saturationMatrix),
                ),
                child: inner,
              )
            : inner,
      ),
    );
  }
}

class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.useBlur = true,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final bool useBlur;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.lg.spMin);
    final card = RepaintBoundary(
      child: GlassSurface(
        borderRadius: radius,
        padding: padding ?? EdgeInsets.all(AppSpacing.md.spMin),
        useBlur: useBlur,
        showShadow: false,
        child: child,
      ),
    );

    if (onTap == null) return card;
    return InkWell(
      onTap: onTap,
      borderRadius: radius,
      child: card,
    );
  }
}

class GlassButton extends StatelessWidget {
  const GlassButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.useBlur = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool useBlur;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.md.spMin);
    final text = context.text;
    final colors = context.colors;

    return GlassSurface(
      borderRadius: radius,
      useBlur: useBlur,
      showShadow: false,
      child: InkWell(
        onTap: onPressed == null
            ? null
            : () {
                HapticFeedback.lightImpact();
                onPressed?.call();
              },
        borderRadius: radius,
        child: Container(
          height: AppSpacing.buttonHeight.spMin,
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.md.spMin),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18.spMin, color: colors.primary),
                SizedBox(width: AppSpacing.xs.spMin),
              ],
              Text(
                label,
                style: text.labelLarge?.copyWith(color: colors.primary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GlassChip extends StatelessWidget {
  const GlassChip({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.useBlur = true,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool useBlur;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.pill.spMin);
    final colors = context.colors;
    final text = context.text;

    final chip = GlassSurface(
      borderRadius: radius,
      useBlur: useBlur,
      showShadow: false,
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm.spMin,
        vertical: AppSpacing.xs.spMin,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16.spMin, color: colors.primary),
            SizedBox(width: AppSpacing.xxs.spMin),
          ],
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.labelMedium?.copyWith(color: colors.onSurface),
          ),
        ],
      ),
    );

    if (onTap == null) return chip;
    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap?.call();
      },
      borderRadius: radius,
      child: chip,
    );
  }
}

class GlassBottomSheet extends StatelessWidget {
  const GlassBottomSheet({
    super.key,
    required this.child,
    this.padding,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.vertical(
      top: Radius.circular(AppRadius.xl.spMin),
    );
    return GlassSurface(
      borderRadius: radius,
      padding: padding ?? EdgeInsets.all(AppSpacing.md.spMin),
      showShadow: false,
      child: child,
    );
  }
}

class GlassDialog extends StatelessWidget {
  const GlassDialog({
    super.key,
    required this.child,
    this.padding,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.lg.spMin);
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: GlassSurface(
        borderRadius: radius,
        padding: padding ?? EdgeInsets.all(AppSpacing.lg.spMin),
        child: child,
      ),
    );
  }
}

class GlassAppBar extends StatelessWidget implements PreferredSizeWidget {
  const GlassAppBar({
    super.key,
    required this.title,
    this.actions,
  });

  final String title;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final topInset = MediaQuery.paddingOf(context).top;

    return GlassSurface(
      borderRadius: BorderRadius.zero,
      showShadow: false,
      padding: EdgeInsets.only(
        top: topInset,
        left: AppSpacing.md.spMin,
        right: AppSpacing.xs.spMin,
      ),
      child: SizedBox(
        height: kToolbarHeight,
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.titleLarge,
              ),
            ),
            if (actions != null) ...actions!,
          ],
        ),
      ),
    );
  }
}

class WaterDropOverlayPainter extends CustomPainter {
  const WaterDropOverlayPainter({
    required this.topLeftColor,
    required this.bottomRightColor,
    required this.highlightColor,
    required this.refractColor,
    required this.radius,
    required this.strokeWidth,
  });

  final Color topLeftColor;
  final Color bottomRightColor;
  final Color highlightColor;
  final Color refractColor;
  final BorderRadius radius;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = radius.toRRect(rect).deflate(strokeWidth / 2);

    // Subtle curved top-left water-drop specular sheen.
    if (highlightColor.a > 0) {
      final sheenPaint = Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.75, -1.05),
          radius: 1.15,
          colors: [
            highlightColor,
            refractColor,
            Colors.transparent,
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(rect);
      canvas.drawRRect(rrect, sheenPaint);
    }

    // Crisp luminous liquid rim border (bright top-left → soft bottom-right).
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          topLeftColor,
          bottomRightColor,
          topLeftColor.withValues(alpha: topLeftColor.a * 0.45),
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(rect);
    canvas.drawRRect(rrect, rimPaint);
  }

  @override
  bool shouldRepaint(WaterDropOverlayPainter old) =>
      old.topLeftColor != topLeftColor ||
      old.bottomRightColor != bottomRightColor ||
      old.highlightColor != highlightColor ||
      old.refractColor != refractColor ||
      old.strokeWidth != strokeWidth;
}
