import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/design_tokens.dart';
import '../theme/app_colors.dart';
import 'glass_surface.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;

  void _handleTap() {
    HapticFeedback.lightImpact();
    onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final tokens = context.tokens;
    final text = context.text;
    final highContrast = MediaQuery.highContrastOf(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final enabled = onPressed != null && !isLoading;
    final radius = BorderRadius.circular(AppRadius.md.spMin);
    final fgColor = enabled
        ? AppColors.onHeroGradient
        : cs.onSurface.withValues(alpha: 0.45);

    final content = isLoading
        ? SizedBox(
            width: 20.spMin,
            height: 20.spMin,
            child: CircularProgressIndicator(
              strokeWidth: 2.spMin,
              color: fgColor,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20.spMin, color: fgColor),
                SizedBox(width: AppSpacing.xs.spMin),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelLarge?.copyWith(color: fgColor),
                ),
              ),
            ],
          );

    return RepaintBoundary(
      child: Semantics(
        button: true,
        enabled: enabled,
        label: label,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: enabled && !highContrast
                ? [
                    BoxShadow(
                      color: cs.primary.withValues(alpha: isDark ? 0.30 : 0.24),
                      blurRadius: 18.spMin,
                      offset: Offset(0, 8.spMin),
                    ),
                    BoxShadow(
                      color: cs.shadow.withValues(alpha: isDark ? 0.24 : 0.10),
                      blurRadius: 10.spMin,
                      offset: Offset(0, 3.spMin),
                    ),
                  ]
                : null,
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: CustomPaint(
              foregroundPainter: WaterDropOverlayPainter(
                topLeftColor: enabled && !highContrast
                    ? AppColors.onHeroGradient.withValues(alpha: 0.55)
                    : tokens.cardBorder,
                bottomRightColor: enabled && !highContrast
                    ? AppColors.onHeroGradient.withValues(alpha: 0.12)
                    : tokens.cardBorder,
                highlightColor: enabled && !highContrast
                    ? AppColors.onHeroGradient.withValues(
                        alpha: isDark ? 0.24 : 0.36,
                      )
                    : Colors.transparent,
                refractColor: enabled && !highContrast
                    ? cs.primaryContainer.withValues(alpha: 0.14)
                    : Colors.transparent,
                radius: radius,
                strokeWidth: 1.2.spMin,
              ),
              child: Material(
                color: Colors.transparent,
                child: Ink(
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    color: enabled ? null : tokens.surfaceSubtle,
                    gradient: enabled ? tokens.heroGradient : null,
                  ),
                  child: InkWell(
                    onTap: enabled ? _handleTap : null,
                    borderRadius: radius,
                    child: Container(
                      height: AppSpacing.buttonHeight.spMin,
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSpacing.md.spMin,
                      ),
                      alignment: Alignment.center,
                      child: content,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
