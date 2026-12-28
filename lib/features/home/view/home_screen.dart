import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/design_tokens.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/glass_surface.dart';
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

  static final DateFormat _monthFormat = DateFormat('MMMM yyyy');

  void _go(int index) {
    HapticFeedback.selectionClick();
    onNavigateTab(index);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = context.text;
    final monthTitle = _monthFormat.format(DateTime.now());
    final mediaPadding = MediaQuery.paddingOf(context);
    final topPadding = mediaPadding.top + kToolbarHeight;
    final bottomPadding =
        82.spMin + mediaPadding.bottom + AppSpacing.md.spMin;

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
          Selector<WorksheetViewModel, MonthlyWorksheet?>(
            selector: (_, vm) => vm.worksheet,
            builder: (_, ws, __) => HomeBalanceHeroCard(
              worksheet: ws,
              onTap: () => _go(3),
            ),
          ),
          SizedBox(height: AppSpacing.md.spMin),
          Row(
            children: [
              Expanded(
                child: Selector<
                    TrackerViewModel,
                    ({
                      bool hasTracker,
                      double progressRatio,
                      int totalSavedPaise,
                      int annualTargetPaise,
                    })>(
                  selector: (_, vm) {
                    final t = vm.tracker;
                    if (t == null) {
                      return (
                        hasTracker: false,
                        progressRatio: 0.0,
                        totalSavedPaise: 0,
                        annualTargetPaise: 0,
                      );
                    }
                    final totalSaved = t.totalSavedPaise;
                    final annualTarget = t.annualTargetPaise;
                    final ratio = annualTarget <= 0
                        ? 0.0
                        : (totalSaved / annualTarget).clamp(0.0, 1.0);
                    return (
                      hasTracker: true,
                      progressRatio: ratio,
                      totalSavedPaise: totalSaved,
                      annualTargetPaise: annualTarget,
                    );
                  },
                  builder: (_, s, __) => HomeSavingsGoalCard(
                    hasTracker: s.hasTracker,
                    progressRatio: s.progressRatio,
                    totalSavedPaise: s.totalSavedPaise,
                    annualTargetPaise: s.annualTargetPaise,
                    onTap: () => _go(2),
                  ),
                ),
              ),
              SizedBox(width: AppSpacing.sm.spMin),
              Expanded(
                child: Selector<SalaryPlanViewModel,
                    ({int dailyFlexiblePaise, int daysInCurrentMonth})>(
                  selector: (_, vm) => (
                    dailyFlexiblePaise: vm.dailyFlexiblePaise,
                    daysInCurrentMonth: vm.daysInCurrentMonth,
                  ),
                  builder: (_, s, __) => HomeDailyFlexCard(
                    dailyFlexiblePaise: s.dailyFlexiblePaise,
                    daysInCurrentMonth: s.daysInCurrentMonth,
                    onTap: () => _go(1),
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
          Selector<WorksheetViewModel, List<UpcomingBill>>(
            selector: (_, vm) => (vm.worksheet?.bills ?? const <UpcomingBill>[])
                .where((b) => !b.isPaid)
                .take(3)
                .toList(),
            builder: (_, unpaidBills, __) => GlassCard(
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
          Selector<SalaryPlanViewModel, bool>(
            selector: (_, vm) => vm.plan != null,
            builder: (_, hasPlan, __) => hasPlan
                ? Padding(
                    padding: EdgeInsets.only(top: AppSpacing.md.spMin),
                    child: Text(
                      l10n.disclaimerBody,
                      textAlign: TextAlign.center,
                      style: text.bodySmall,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
