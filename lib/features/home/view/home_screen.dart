import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/design_tokens.dart';
import '../../../core/currency_formatter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/animated_progress_ring.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/stat_tile.dart';
import '../../../l10n/app_localizations.dart';
import '../../plan/viewmodel/salary_plan_viewmodel.dart';
import '../../tracker/viewmodel/tracker_viewmodel.dart';
import '../../worksheet/model/monthly_worksheet.dart';
import '../../worksheet/viewmodel/worksheet_viewmodel.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onNavigateTab,
  });

  final ValueChanged<int> onNavigateTab;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final tokens = context.tokens;
    final text = context.text;

    final planVm = context.watch<SalaryPlanViewModel>();
    final trackerVm = context.watch<TrackerViewModel>();
    final wsVm = context.watch<WorksheetViewModel>();

    final plan = planVm.plan;
    final tracker = trackerVm.tracker;
    final ws = wsVm.worksheet;

    final unpaidBills = (ws?.bills ?? const <UpcomingBill>[])
        .where((b) => !b.isPaid)
        .take(3)
        .toList();

    final monthTitle = DateFormat('MMMM yyyy').format(DateTime.now());

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md.spMin,
        AppSpacing.xs.spMin,
        AppSpacing.md.spMin,
        AppSpacing.navBarClearance.spMin,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            monthTitle,
            style: text.bodySmall?.copyWith(color: tokens.textMuted),
          ),
          SizedBox(height: AppSpacing.sm.spMin),
          _BalanceHeroCard(
            worksheet: ws,
            onTap: () => _go(context, 3),
          ),
          SizedBox(height: AppSpacing.md.spMin),
          Row(
            children: [
              Expanded(
                child: StatTile(
                  label: l10n.homeSavingsGoal,
                  leading: AnimatedProgressRing(
                    progress: tracker?.progressRatio ?? 0,
                    size: 40,
                    strokeWidth: 4.5,
                  ),
                  value: MoneyText(
                    paise: tracker?.totalSavedPaise ?? 0,
                    style: text.titleMedium,
                  ),
                  caption: tracker != null
                      ? l10n.savedOfTarget(
                          CurrencyFormatter.formatPaise(tracker.totalSavedPaise),
                          CurrencyFormatter.formatPaise(
                            tracker.annualTargetPaise,
                          ),
                        )
                      : null,
                  onTap: () => _go(context, 2),
                ),
              ),
              SizedBox(width: AppSpacing.sm.spMin),
              Expanded(
                child: StatTile(
                  label: l10n.homeDailyFlex,
                  leading: Icon(
                    Icons.wb_sunny_outlined,
                    size: 18.spMin,
                    color: tokens.flexible,
                  ),
                  value: MoneyText(
                    paise: planVm.dailyFlexiblePaise,
                    style: text.titleMedium,
                  ),
                  caption: l10n.homePerDay(planVm.daysInCurrentMonth),
                  onTap: () => _go(context, 1),
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.lg.spMin),
          SectionHeader(
            title: l10n.upcomingBillsTitle,
            actionLabel: l10n.homeSeeAll,
            onAction: () => _go(context, 3),
          ),
          AppCard(
            padding: EdgeInsets.all(
              unpaidBills.isEmpty ? AppSpacing.sm.spMin : AppSpacing.xs.spMin,
            ),
            child: unpaidBills.isEmpty
                ? EmptyState(
                    icon: Icons.check_circle_outline_rounded,
                    title: l10n.homeNoPendingBills,
                  )
                : Column(
                    children: [
                      for (var i = 0; i < unpaidBills.length; i++) ...[
                        _BillRow(bill: unpaidBills[i]),
                        if (i < unpaidBills.length - 1) const Divider(),
                      ],
                    ],
                  ),
          ),
          SizedBox(height: AppSpacing.lg.spMin),
          SectionHeader(title: l10n.homeQuickActions),
          Row(
            children: [
              Expanded(
                child: _QuickActionChip(
                  icon: Icons.pie_chart_outline_rounded,
                  label: l10n.homeActionSplit,
                  color: colors.primary,
                  onTap: () => _go(context, 1),
                ),
              ),
              SizedBox(width: AppSpacing.xs.spMin),
              Expanded(
                child: _QuickActionChip(
                  icon: Icons.receipt_long_outlined,
                  label: l10n.homeActionWorksheet,
                  color: colors.primary,
                  onTap: () => _go(context, 3),
                ),
              ),
              SizedBox(width: AppSpacing.xs.spMin),
              Expanded(
                child: _QuickActionChip(
                  icon: Icons.picture_as_pdf_outlined,
                  label: l10n.homeActionReport,
                  color: colors.primary,
                  onTap: () => _go(context, 4),
                ),
              ),
            ],
          ),
          if (plan != null) ...[
            SizedBox(height: AppSpacing.md.spMin),
            Text(
              l10n.disclaimerBody,
              textAlign: TextAlign.center,
              style: text.bodySmall?.copyWith(color: tokens.textMuted),
            ),
          ],
        ],
      ),
    );
  }

  void _go(BuildContext context, int index) {
    HapticFeedback.selectionClick();
    onNavigateTab(index);
  }
}

class _BalanceHeroCard extends StatelessWidget {
  const _BalanceHeroCard({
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

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg.spMin),
      child: Container(
        padding: EdgeInsets.all(AppSpacing.md.spMin),
        decoration: BoxDecoration(
          gradient: AppColors.heroGradient,
          borderRadius: BorderRadius.circular(AppRadius.lg.spMin),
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
                    color: AppColors.onPrimaryLight.withValues(alpha: 0.85),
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
                    borderRadius: BorderRadius.circular(AppRadius.pill.spMin),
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
                color: AppColors.onPrimaryLight,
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
                color: AppColors.onPrimaryLight.withValues(alpha: 0.85),
              ),
            ),
            SizedBox(height: AppSpacing.md.spMin),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.pill.spMin),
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
    );
  }
}

class _BillRow extends StatelessWidget {
  const _BillRow({required this.bill});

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
                Text(
                  l10n.homeDuePrefix(bill.dueDate),
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
          MoneyText(paise: bill.amountPaise, style: text.titleSmall),
        ],
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  const _QuickActionChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = context.text;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md.spMin),
      child: AppCard(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.xs.spMin,
          vertical: AppSpacing.sm.spMin,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22.spMin, color: color),
            SizedBox(height: AppSpacing.xxs.spMin),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.labelSmall?.copyWith(color: context.colors.onSurface),
            ),
          ],
        ),
      ),
    );
  }
}
