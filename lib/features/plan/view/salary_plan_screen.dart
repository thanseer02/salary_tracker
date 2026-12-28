import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/design_tokens.dart';
import '../../../core/currency_formatter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/donut_split_chart.dart';
import '../../../core/widgets/money_input.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/stat_tile.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/disclaimer_card.dart';
import '../../../widgets/state_view.dart';
import '../model/salary_plan.dart';
import '../viewmodel/salary_plan_viewmodel.dart';
import '../widgets/plan_widgets.dart';

class SalaryPlanScreen extends StatelessWidget {
  const SalaryPlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final tokens = context.tokens;
    final text = context.text;
    final vm = context.watch<SalaryPlanViewModel>();
    final plan = vm.plan;
    final topPadding = MediaQuery.paddingOf(context).top + kToolbarHeight;

    return StateView(
      isLoading: vm.isLoading,
      errorMessage: plan == null ? vm.errorMessage : null,
      isEmpty: plan == null && !vm.isLoading && vm.errorMessage == null,
      onRetry: vm.load,
      child: plan == null
          ? const SizedBox.shrink()
          : SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md.spMin,
                topPadding + AppSpacing.xs.spMin,
                AppSpacing.md.spMin,
                AppSpacing.navBarClearance.spMin,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  InkWell(
                    onTap: () => _showIncomeSheet(context, vm, plan),
                    borderRadius: BorderRadius.circular(AppRadius.lg.spMin),
                    child: AppCard(
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.monthlyTakeHomeLabel.toUpperCase(),
                                  style: text.labelMedium,
                                ),
                                SizedBox(height: AppSpacing.xxs.spMin),
                                MoneyText(
                                  paise: plan.takeHomePaise,
                                  style: text.displaySmall,
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.edit_outlined,
                            size: 20.spMin,
                            color: colors.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: AppSpacing.md.spMin),
                  AppCard(
                    child: Column(
                      children: [
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            DonutSplitChart(
                              essentialsPercent: plan.essentialsPercent,
                              savingsPercent: plan.savingsPercent,
                              flexiblePercent: plan.flexiblePercent,
                              size: 176,
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${plan.essentialsPercent}/${plan.savingsPercent}/${plan.flexiblePercent}',
                                  style: text.titleSmall,
                                ),
                                Text('100%', style: text.bodySmall),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: AppSpacing.lg.spMin),
                        SplitRow(
                          color: tokens.essentials,
                          label: l10n.essentialsLabel,
                          percent: plan.essentialsPercent,
                          paise: plan.essentialsPaise,
                        ),
                        const Divider(),
                        SplitRow(
                          color: tokens.savings,
                          label: l10n.savingsLabel,
                          percent: plan.savingsPercent,
                          paise: plan.effectiveSavingsPaise,
                        ),
                        const Divider(),
                        SplitRow(
                          color: tokens.flexible,
                          label: l10n.flexibleLabel,
                          percent: plan.flexiblePercent,
                          paise: plan.flexiblePaise,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: AppSpacing.md.spMin),
                  Row(
                    children: [
                      Expanded(
                        child: StatTile(
                          label: l10n.annualSavingsLabel,
                          leading: Icon(
                            Icons.savings_outlined,
                            size: 18.spMin,
                            color: tokens.savings,
                          ),
                          value: MoneyText(
                            paise: plan.annualSavingsPaise,
                            style: text.titleMedium,
                          ),
                          caption: l10n.annualSavingsNote,
                        ),
                      ),
                      SizedBox(width: AppSpacing.sm.spMin),
                      Expanded(
                        child: StatTile(
                          label: l10n.dailyFlexibleBudgetLabel,
                          leading: Icon(
                            Icons.wb_sunny_outlined,
                            size: 18.spMin,
                            color: tokens.flexible,
                          ),
                          value: MoneyText(
                            paise: vm.dailyFlexiblePaise,
                            style: text.titleMedium,
                          ),
                          caption: l10n.daysInMonthNote(vm.daysInCurrentMonth),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.md.spMin),
                  PrimaryButton(
                    label: l10n.editSplit,
                    icon: Icons.tune_rounded,
                    isLoading: vm.isSaving,
                    onPressed: () => _showSplitSheet(context, vm, plan),
                  ),
                  SizedBox(height: AppSpacing.md.spMin),
                  const DisclaimerCard(),
                ],
              ),
            ),
    );
  }

  Future<void> _showIncomeSheet(
    BuildContext context,
    SalaryPlanViewModel vm,
    SalaryPlan plan,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(
      text: CurrencyFormatter.formatPaise(
        plan.takeHomePaise,
        showSymbol: false,
      ),
    );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md.spMin,
          0,
          AppSpacing.md.spMin,
          MediaQuery.viewInsetsOf(ctx).bottom + AppSpacing.lg.spMin,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.editIncome, style: ctx.text.titleLarge),
            SizedBox(height: AppSpacing.md.spMin),
            MoneyInput(
              controller: controller,
              label: l10n.monthlyTakeHomeLabel,
              autofocus: true,
            ),
            SizedBox(height: AppSpacing.md.spMin),
            PrimaryButton(
              label: l10n.save,
              onPressed: () async {
                vm.updateTakeHomeFromInput(controller.text);
                final ok = await vm.save();
                if (ctx.mounted) Navigator.of(ctx).pop();
                if (ok && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.planSaved)),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
    controller.dispose();
  }

  Future<void> _showSplitSheet(
    BuildContext context,
    SalaryPlanViewModel vm,
    SalaryPlan plan,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SplitEditorSheet(vm: vm, initialPlan: plan),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.planSaved)),
      );
    }
  }
}
