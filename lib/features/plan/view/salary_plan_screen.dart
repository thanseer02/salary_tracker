import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/design_tokens.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/stat_tile.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/disclaimer_card.dart';
import '../../../widgets/state_view.dart';
import '../model/salary_plan.dart';
import '../viewmodel/salary_plan_viewmodel.dart';
import '../widgets/plan_split_card.dart';
import '../widgets/plan_widgets.dart';

class SalaryPlanScreen extends StatelessWidget {
  const SalaryPlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final tokens = context.tokens;
    final text = context.text;
    final vm = context.read<SalaryPlanViewModel>();

    return Selector<
        SalaryPlanViewModel,
        ({
          bool isLoading,
          String? errorMessage,
          SalaryPlan? plan,
          int dailyFlexiblePaise,
          int daysInCurrentMonth,
        })>(
      selector: (_, m) => (
        isLoading: m.isLoading,
        errorMessage: m.errorMessage,
        plan: m.plan,
        dailyFlexiblePaise: m.dailyFlexiblePaise,
        daysInCurrentMonth: m.daysInCurrentMonth,
      ),
      builder: (context, state, _) {
        final plan = state.plan;
        if (plan == null) {
          return StateView(
            isLoading: state.isLoading,
            errorMessage: state.errorMessage,
            isEmpty: !state.isLoading && state.errorMessage == null,
            onRetry: vm.load,
            child: const SizedBox.shrink(),
          );
        }

        final mediaPadding = MediaQuery.paddingOf(context);
        final topPadding = mediaPadding.top + kToolbarHeight;
        final bottomPadding =
            82.spMin + mediaPadding.bottom + AppSpacing.md.spMin;

        return StateView(
          isLoading: state.isLoading,
          errorMessage: null,
          isEmpty: false,
          onRetry: vm.load,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md.spMin,
              topPadding + AppSpacing.xs.spMin,
              AppSpacing.md.spMin,
              bottomPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InkWell(
                  onTap: () => showPlanIncomeSheet(context, vm, plan),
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
                PlanSplitCard(plan: plan),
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
                          paise: state.dailyFlexiblePaise,
                          style: text.titleMedium,
                        ),
                        caption: l10n.daysInMonthNote(state.daysInCurrentMonth),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.md.spMin),
                Selector<SalaryPlanViewModel, bool>(
                  selector: (_, m) => m.isSaving,
                  builder: (_, isSaving, __) => PrimaryButton(
                    label: l10n.editSplit,
                    icon: Icons.tune_rounded,
                    isLoading: isSaving,
                    onPressed: () => _showSplitSheet(context, vm, plan),
                  ),
                ),
                SizedBox(height: AppSpacing.md.spMin),
                const DisclaimerCard(),
              ],
            ),
          ),
        );
      },
    );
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
