import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/design_tokens.dart';
import '../../../core/currency_formatter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/animated_progress_ring.dart';
import '../../../core/widgets/glass_surface.dart';
import '../../../core/widgets/money_text.dart';
import '../../../l10n/app_localizations.dart';
import '../../worksheet/model/monthly_worksheet.dart';

class HomeBalanceHeroCard extends StatelessWidget {
  const HomeBalanceHeroCard({
    super.key,
    required this.worksheet,
    required this.onTap,
  });

  final MonthlyWorksheet? worksheet;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = context.tokens;
    final text = context.text;

    final ws = worksheet;
    final isBalanced = ws?.isBalanced ?? true;
    final isOver = ws?.isOverBudget ?? false;
    final accent = isBalanced
        ? tokens.success
        : (isOver ? tokens.error : tokens.warning);
    final accentBg = isBalanced
        ? tokens.successBg
        : (isOver ? tokens.errorBg : tokens.warningBg);

    final total = (ws?.takeHomePaise ?? 0).clamp(1, 1 << 62);
    final essFlex = ((ws?.essentialsPaise ?? 0) * 100 ~/ total).clamp(1, 100);
    final savFlex = ((ws?.plannedSavingsPaise ?? 0) * 100 ~/ total).clamp(1, 100);
    final flxFlex = ((ws?.flexiblePaise ?? 0) * 100 ~/ total).clamp(1, 100);

    final cs = context.colors;
    final highContrast = MediaQuery.highContrastOf(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(AppRadius.lg.spMin);

    return RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: highContrast
              ? null
              : [
                  BoxShadow(
                    color: cs.primary.withValues(alpha: isDark ? 0.28 : 0.22),
                    blurRadius: 24.spMin,
                    offset: Offset(0, 10.spMin),
                  ),
                  BoxShadow(
                    color: cs.shadow.withValues(alpha: isDark ? 0.28 : 0.10),
                    blurRadius: 12.spMin,
                    offset: Offset(0, 4.spMin),
                  ),
                ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: CustomPaint(
            foregroundPainter: WaterDropOverlayPainter(
              topLeftColor: highContrast
                  ? tokens.cardBorder
                  : AppColors.onHeroGradient.withValues(alpha: 0.48),
              bottomRightColor: highContrast
                  ? tokens.cardBorder
                  : AppColors.onHeroGradient.withValues(alpha: 0.10),
              highlightColor: highContrast
                  ? Colors.transparent
                  : AppColors.onHeroGradient.withValues(
                      alpha: isDark ? 0.20 : 0.30,
                    ),
              refractColor: highContrast
                  ? Colors.transparent
                  : cs.primaryContainer.withValues(alpha: 0.14),
              radius: radius,
              strokeWidth: 1.25.spMin,
            ),
            child: InkWell(
              onTap: onTap,
              borderRadius: radius,
              child: Container(
                padding: EdgeInsets.all(AppSpacing.md.spMin),
                decoration: BoxDecoration(
                  gradient: tokens.heroGradient,
                  borderRadius: radius,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.homeBalanceLabel.toUpperCase(),
                          style: text.labelMedium?.copyWith(
                            color: AppColors.onHeroGradient
                                .withValues(alpha: 0.85),
                          ),
                        ),
                        AnimatedContainer(
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : AppDurations.fast,
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs.spMin,
                            vertical: AppSpacing.xxs.spMin,
                          ),
                          decoration: BoxDecoration(
                            color: accentBg,
                            borderRadius:
                                BorderRadius.circular(AppRadius.pill.spMin),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isBalanced
                                    ? Icons.check_circle_rounded
                                    : Icons.info_rounded,
                                size: 14.spMin,
                                color: accent,
                              ),
                              SizedBox(width: AppSpacing.xxs.spMin),
                              Text(
                                isBalanced
                                    ? l10n.everyRupeeHasPurpose
                                    : (isOver
                                        ? l10n.overBudgetAmount(
                                            CurrencyFormatter.formatPaise(
                                              ws!.balancePaise.abs(),
                                            ),
                                          )
                                        : l10n.remainingAmount(
                                            CurrencyFormatter.formatPaise(
                                              ws!.balancePaise,
                                            ),
                                          )),
                                style: text.labelSmall?.copyWith(
                                  color: accent,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: AppSpacing.xs.spMin),
                    MoneyText(
                      paise: ws?.balancePaise.abs() ?? 0,
                      style: text.displaySmall?.copyWith(
                        color: AppColors.onHeroGradient,
                      ),
                    ),
                    SizedBox(height: AppSpacing.xxs.spMin),
                    Text(
                      ws != null
                          ? l10n.homeIncomeSummary(
                              CurrencyFormatter.formatPaise(ws.takeHomePaise),
                            )
                          : l10n.homeUnbalancedHint,
                      style: text.bodySmall?.copyWith(
                        color:
                            AppColors.onHeroGradient.withValues(alpha: 0.85),
                      ),
                    ),
                    SizedBox(height: AppSpacing.md.spMin),
                    ClipRRect(
                      borderRadius:
                          BorderRadius.circular(AppRadius.pill.spMin),
                      child: SizedBox(
                        height: 8.spMin,
                        child: Row(
                          children: [
                            Expanded(
                              flex: essFlex,
                              child: Container(color: tokens.essentials),
                            ),
                            Expanded(
                              flex: savFlex,
                              child: Container(color: tokens.savings),
                            ),
                            Expanded(
                              flex: flxFlex,
                              child: Container(color: tokens.flexible),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HomeBillRow extends StatelessWidget {
  const HomeBillRow({super.key, required this.bill});

  final UpcomingBill bill;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = context.text;
    final tokens = context.tokens;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.xs.spMin,
        vertical: AppSpacing.sm.spMin,
      ),
      child: Row(
        children: [
          Container(
            width: 36.spMin,
            height: 36.spMin,
            decoration: BoxDecoration(
              color: tokens.surfaceSubtle,
              borderRadius: BorderRadius.circular(AppRadius.sm.spMin),
            ),
            child: Icon(
              Icons.receipt_outlined,
              size: 18.spMin,
              color: tokens.textMuted,
            ),
          ),
          SizedBox(width: AppSpacing.sm.spMin),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(bill.name, style: text.titleSmall),
                Text(l10n.homeDuePrefix(bill.dueDate), style: text.bodySmall),
              ],
            ),
          ),
          MoneyText(paise: bill.amountPaise, style: text.titleSmall),
        ],
      ),
    );
  }
}

class HomeSavingsGoalCard extends StatelessWidget {
  const HomeSavingsGoalCard({
    super.key,
    required this.hasTracker,
    required this.progressRatio,
    required this.totalSavedPaise,
    required this.annualTargetPaise,
    required this.onTap,
  });

  final bool hasTracker;
  final double progressRatio;
  final int totalSavedPaise;
  final int annualTargetPaise;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = context.text;

    return GlassCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AnimatedProgressRing(
                progress: progressRatio,
                size: 40.spMin,
                strokeWidth: 4.5.spMin,
              ),
              SizedBox(width: AppSpacing.xs.spMin),
              Expanded(
                child: Text(
                  l10n.homeSavingsGoal,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelMedium,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.xs.spMin),
          MoneyText(paise: totalSavedPaise, style: text.titleMedium),
          if (hasTracker)
            Text(
              l10n.savedOfTarget(
                CurrencyFormatter.formatPaise(totalSavedPaise),
                CurrencyFormatter.formatPaise(annualTargetPaise),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.bodySmall,
            ),
        ],
      ),
    );
  }
}

class HomeDailyFlexCard extends StatelessWidget {
  const HomeDailyFlexCard({
    super.key,
    required this.dailyFlexiblePaise,
    required this.daysInCurrentMonth,
    required this.onTap,
  });

  final int dailyFlexiblePaise;
  final int daysInCurrentMonth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = context.tokens;
    final text = context.text;

    return GlassCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.wb_sunny_outlined,
                size: 18.spMin,
                color: tokens.flexible,
              ),
              SizedBox(width: AppSpacing.xs.spMin),
              Expanded(
                child: Text(
                  l10n.homeDailyFlex,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelMedium,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.sm.spMin),
          MoneyText(paise: dailyFlexiblePaise, style: text.titleMedium),
          Text(
            l10n.homePerDay(daysInCurrentMonth),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.bodySmall,
          ),
        ],
      ),
    );
  }
}
