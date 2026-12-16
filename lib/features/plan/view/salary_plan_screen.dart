import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../core/currency_formatter.dart';
import '../../../core/widgets/donut_split_chart.dart';
import '../../../core/widgets/money_text.dart';
import '../../../utils/brand_colors.dart';
import '../../../utils/styles.dart';
import '../../../widgets/disclaimer_card.dart';
import '../../../widgets/state_view.dart';
import '../viewmodel/salary_plan_viewmodel.dart';

class SalaryPlanScreen extends StatefulWidget {
  const SalaryPlanScreen({super.key});

  @override
  State<SalaryPlanScreen> createState() => _SalaryPlanScreenState();
}

class _SalaryPlanScreenState extends State<SalaryPlanScreen> {
  final _incomeController = TextEditingController();
  final _realisticController = TextEditingController();
  bool _syncedControllers = false;

  @override
  void dispose() {
    _incomeController.dispose();
    _realisticController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final brand = context.brand;
    final vm = context.watch<SalaryPlanViewModel>();
    final plan = vm.plan;

    if (plan != null && !_syncedControllers) {
      _incomeController.text =
          CurrencyFormatter.formatPaiseForInput(plan.takeHomePaise);
      _realisticController.text =
          CurrencyFormatter.formatPaiseForInput(plan.realisticSavingsPaise);
      _syncedControllers = true;
    }

    return StateView(
      isLoading: vm.isLoading,
      errorMessage: plan == null ? vm.errorMessage : null,
      isEmpty: plan == null && !vm.isLoading && vm.errorMessage == null,
      onRetry: vm.load,
      child: plan == null
          ? const SizedBox.shrink()
          : SingleChildScrollView(
              padding: EdgeInsets.all(16.spMin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.monthlyTakeHomeLabel,
                    style: tsS14W600.copyWith(color: brand.onSurface),
                  ),
                  SizedBox(height: 8.spMin),
                  TextField(
                    controller: _incomeController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(prefixText: '₹ '),
                    onChanged: vm.updateTakeHomeFromInput,
                  ),
                  SizedBox(height: 16.spMin),
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(16.spMin),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                l10n.splitPercentagesTitle,
                                style: tsS16W600.copyWith(color: brand.onSurface),
                              ),
                              Text(
                                l10n.totalPercentageLabel(plan.totalPercent),
                                style: tsS14W600.copyWith(
                                  color: plan.isValidSplit
                                      ? brand.success
                                      : brand.danger,
                                ),
                              ),
                            ],
                          ),
                          if (!plan.isValidSplit) ...[
                            SizedBox(height: 4.spMin),
                            Text(
                              l10n.percentageMustEqual100,
                              style: tsS12W400.copyWith(color: brand.danger),
                            ),
                          ],
                          SizedBox(height: 12.spMin),
                          _PercentSliderRow(
                            label: l10n.essentialsLabel,
                            value: plan.essentialsPercent,
                            onChanged: (v) =>
                                vm.updatePercentages(essentials: v),
                          ),
                          _PercentSliderRow(
                            label: l10n.savingsLabel,
                            value: plan.savingsPercent,
                            onChanged: (v) => vm.updatePercentages(savings: v),
                          ),
                          _PercentSliderRow(
                            label: l10n.flexibleLabel,
                            value: plan.flexiblePercent,
                            onChanged: (v) => vm.updatePercentages(flexible: v),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 16.spMin),
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(16.spMin),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.computedAmountsTitle,
                            style: tsS16W600.copyWith(color: brand.onSurface),
                          ),
                          SizedBox(height: 16.spMin),
                          Center(
                            child: DonutSplitChart(
                              essentialsPercent: plan.essentialsPercent,
                              savingsPercent: plan.savingsPercent,
                              flexiblePercent: plan.flexiblePercent,
                            ),
                          ),
                          SizedBox(height: 16.spMin),
                          _AmountRow(
                            label: l10n.essentialsLabel,
                            amount: CurrencyFormatter.formatPaise(
                              plan.essentialsPaise,
                            ),
                          ),
                          SizedBox(height: 8.spMin),
                          _AmountRow(
                            label: l10n.savingsLabel,
                            amount: CurrencyFormatter.formatPaise(
                              plan.effectiveSavingsPaise,
                            ),
                          ),
                          SizedBox(height: 8.spMin),
                          _AmountRow(
                            label: l10n.flexibleLabel,
                            amount: CurrencyFormatter.formatPaise(
                              plan.flexiblePaise,
                            ),
                          ),
                          Divider(height: 24.spMin),
                          _AmountRow(
                            label: l10n.annualSavingsLabel,
                            amount: CurrencyFormatter.formatPaise(
                              plan.annualSavingsPaise,
                            ),
                            emphasize: true,
                          ),
                          Text(
                            l10n.annualSavingsNote,
                            style: tsS12W400.copyWith(
                              color: brand.onSurfaceVariant,
                            ),
                          ),
                          SizedBox(height: 12.spMin),
                          _AmountRow(
                            label: l10n.dailyFlexibleBudgetLabel,
                            amount: CurrencyFormatter.formatPaise(
                              vm.dailyFlexiblePaise,
                            ),
                          ),
                          Text(
                            l10n.daysInMonthNote(vm.daysInCurrentMonth),
                            style: tsS12W400.copyWith(
                              color: brand.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 12.spMin),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l10n.realisticSavingsToggle,
                      style: tsS14W400.copyWith(color: brand.onSurface),
                    ),
                    value: plan.useRealisticSavings,
                    onChanged: vm.toggleRealisticSavings,
                  ),
                  if (plan.useRealisticSavings) ...[
                    TextField(
                      controller: _realisticController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n.realisticSavingsLabel,
                        prefixText: '₹ ',
                      ),
                      onChanged: vm.updateRealisticSavingsFromInput,
                    ),
                    SizedBox(height: 12.spMin),
                  ],
                  SizedBox(height: 12.spMin),
                  FilledButton(
                    onPressed: plan.isValidSplit && !vm.isSaving
                        ? () async {
                            final ok = await vm.save();
                            if (ok && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(l10n.planSaved)),
                              );
                            }
                          }
                        : null,
                    child: Text(l10n.savePlan),
                  ),
                  SizedBox(height: 16.spMin),
                  const DisclaimerCard(),
                ],
              ),
            ),
    );
  }
}

class _PercentSliderRow extends StatelessWidget {
  const _PercentSliderRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: tsS14W400.copyWith(color: brand.onSurface)),
            Text('$value%', style: tsS14W600.copyWith(color: brand.primary)),
          ],
        ),
        Slider(
          value: value.toDouble(),
          min: 0,
          max: 100,
          divisions: 100,
          onChanged: (v) => onChanged(v.round()),
        ),
      ],
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.label,
    required this.amount,
    this.emphasize = false,
  });

  final String label;
  final String amount;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: (emphasize ? tsS14W600 : tsS14W400).copyWith(
              color: brand.onSurface,
            ),
          ),
        ),
        Text(
          amount,
          style: (emphasize ? tsS16W600 : tsS14W600).copyWith(
            color: emphasize ? brand.primary : brand.onSurface,
          ),
        ),
      ],
    );
  }
}
