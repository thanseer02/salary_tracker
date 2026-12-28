import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/design_tokens.dart';
import '../../../core/theme/app_colors.dart';

class ThemePreviewCard extends StatelessWidget {
  const ThemePreviewCard({
    super.key,
    required this.label,
    required this.mode,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final ThemeMode mode;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final text = context.text;
    final radius = BorderRadius.circular(AppRadius.lg.spMin);

    final previewBg = switch (mode) {
      ThemeMode.light => AppColors.bgLight,
      ThemeMode.dark => AppColors.bgDark,
      ThemeMode.system => tokens.surfaceSubtle,
    };

    final icon = switch (mode) {
      ThemeMode.light => Icons.light_mode_outlined,
      ThemeMode.dark => Icons.dark_mode_outlined,
      ThemeMode.system => Icons.brightness_auto_outlined,
    };

    return Semantics(
      selected: selected,
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppDurations.fast,
          padding: EdgeInsets.all(AppSpacing.sm.spMin),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: radius,
            border: Border.all(
              color: selected ? colors.primary : tokens.cardBorder,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 44.spMin,
                decoration: BoxDecoration(
                  color: previewBg,
                  borderRadius: BorderRadius.circular(AppRadius.sm.spMin),
                  border: Border.all(color: tokens.cardBorder),
                ),
                child: Center(
                  child: Icon(
                    icon,
                    size: 20.spMin,
                    color: mode == ThemeMode.dark
                        ? AppColors.textPrimaryDark
                        : (mode == ThemeMode.light
                            ? AppColors.textPrimaryLight
                            : colors.primary),
                  ),
                ),
              ),
              SizedBox(height: AppSpacing.xs.spMin),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.labelMedium?.copyWith(
                  color: selected ? colors.primary : colors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AccentSwatch extends StatelessWidget {
  const AccentSwatch({
    super.key,
    required this.accent,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final AppAccent accent;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = AppAccentPalette.of(accent);
    final swatchColor = isDark ? palette.primaryDark : palette.primaryLight;
    final onSwatch = isDark ? palette.onPrimaryDark : palette.onPrimaryLight;
    final text = context.text;
    final colors = context.colors;

    return Semantics(
      selected: selected,
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md.spMin),
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.xxs.spMin),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : AppDurations.fast,
                width: AppSpacing.minTouchTarget.spMin,
                height: AppSpacing.minTouchTarget.spMin,
                decoration: BoxDecoration(
                  color: swatchColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? colors.onSurface : Colors.transparent,
                    width: selected ? 2.5 : 0,
                  ),
                ),
                child: selected
                    ? Icon(Icons.check_rounded, size: 22.spMin, color: onSwatch)
                    : null,
              ),
              SizedBox(height: AppSpacing.xxs.spMin),
              Text(
                label,
                style: text.labelMedium?.copyWith(
                  color: selected ? colors.onSurface : text.labelMedium?.color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
