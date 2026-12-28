import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/design_tokens.dart';
import '../../../core/currency_formatter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/animated_progress_ring.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/glass_surface.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/section_header.dart';
import '../../../l10n/app_localizations.dart';
import '../../../utils/routes.dart';
import '../../plan/viewmodel/salary_plan_viewmodel.dart';
import '../../tracker/viewmodel/tracker_viewmodel.dart';
import '../../worksheet/model/monthly_worksheet.dart';
import '../../worksheet/viewmodel/worksheet_viewmodel.dart';
import '../widgets/home_widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onNavigateTab});

  final ValueChanged<int> onNavigateTab;

  void _go(int index) {
    HapticFeedback.selectionClick();
    onNavigateTab(index);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
    final topPadding = MediaQuery.paddingOf(context).top + kToolbarHeight;
    final bottomPadding =
        82.spMin + MediaQuery.paddingOf(context).bottom + AppSpacing.md.spMin;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md.spMin,
        topPadding + AppSpacing.xs.spMin,
        AppSpacing.md.spMin,
        bottomPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(monthTitle, style: text.bodySmall),
          SizedBox(height: AppSpacing.sm.spMin),
          HomeBalanceHeroCard(worksheet: ws, onTap: () => _go(3)),
          SizedBox(height: AppSpacing.md.spMin),
          Row(
            children: [
              Expanded(
                child: GlassCard(
                  onTap: () => _go(2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          AnimatedProgressRing(
                            progress: tracker?.progressRatio ?? 0,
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
                      MoneyText(
                        paise: tracker?.totalSavedPaise ?? 0,
                        style: text.titleMedium,
                      ),
                      if (tracker != null)
                        Text(
                          l10n.savedOfTarget(
                            CurrencyFormatter.formatPaise(tracker.totalSavedPaise),
                            CurrencyFormatter.formatPaise(tracker.annualTargetPaise),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall,
                        ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: AppSpacing.sm.spMin),
              Expanded(
                child: GlassCard(
                  onTap: () => _go(1),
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
                      MoneyText(
                        paise: planVm.dailyFlexiblePaise,
                        style: text.titleMedium,
                      ),
                      Text(
                        l10n.homePerDay(planVm.daysInCurrentMonth),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.lg.spMin),
          SectionHeader(
            title: l10n.upcomingBillsTitle,
            actionLabel: l10n.homeSeeAll,
            onAction: () => _go(3),
          ),
          GlassCard(
            useBlur: false,
            padding: unpaidBills.isEmpty
                ? EdgeInsets.zero
                : EdgeInsets.all(AppSpacing.xs.spMin),
            child: unpaidBills.isEmpty
                ? EmptyState(
                    icon: Icons.check_circle_outline_rounded,
                    title: l10n.homeNoPendingBills,
                  )
                : Column(
                    children: [
                      for (var i = 0; i < unpaidBills.length; i++) ...[
                        HomeBillRow(bill: unpaidBills[i]),
                        if (i < unpaidBills.length - 1) const Divider(),
                      ],
                    ],
                  ),
          ),
          SizedBox(height: AppSpacing.lg.spMin),
          SectionHeader(title: l10n.homeQuickActions),
          Wrap(
            spacing: AppSpacing.xs.spMin,
            runSpacing: AppSpacing.xs.spMin,
            children: [
              GlassChip(
                icon: Icons.pie_chart_outline_rounded,
                label: l10n.homeActionSplit,
                useBlur: false,
                onTap: () => _go(1),
              ),
              GlassChip(
                icon: Icons.receipt_long_outlined,
                label: l10n.homeActionWorksheet,
                useBlur: false,
                onTap: () => _go(3),
              ),
              GlassChip(
                icon: Icons.picture_as_pdf_outlined,
                label: l10n.homeActionReport,
                useBlur: false,
                onTap: () {
                  HapticFeedback.selectionClick();
                  Navigator.of(context).pushNamed(AppRoutes.reports);
                },
              ),
            ],
          ),
          if (plan != null) ...[
            SizedBox(height: AppSpacing.md.spMin),
            Text(
              l10n.disclaimerBody,
              textAlign: TextAlign.center,
              style: text.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}
