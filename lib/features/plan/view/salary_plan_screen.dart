import 'package:flutter/services.dart';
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
                AppSpacing.xs.spMin,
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
                                Text(
                                  '100%',
                                  style: text.bodySmall,
                                ),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: AppSpacing.lg.spMin),
                        _SplitRow(
                          color: tokens.essentials,
                          label: l10n.essentialsLabel,
                          percent: plan.essentialsPercent,
                          paise: plan.essentialsPaise,
                        ),
                        const Divider(),
                        _SplitRow(
                          color: tokens.savings,
                          label: l10n.savingsLabel,
                          percent: plan.savingsPercent,
                          paise: plan.effectiveSavingsPaise,
                        ),
                        const Divider(),
                        _SplitRow(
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
      builder: (ctx) {
        return Padding(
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
        );
      },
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
      builder: (_) => _SplitEditorSheet(vm: vm, initialPlan: plan),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.planSaved)),
      );
    }
  }
}

class _SplitRow extends StatelessWidget {
  const _SplitRow({
    required this.color,
    required this.label,
    required this.percent,
    required this.paise,
  });

  final Color color;
  final String label;
  final int percent;
  final int paise;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.sm.spMin),
      child: Row(
        children: [
          Container(
            width: 10.spMin,
            height: 10.spMin,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          SizedBox(width: AppSpacing.xs.spMin),
          Expanded(
            child: Text(label, style: text.bodyMedium),
          ),
          Text('$percent%', style: text.labelMedium),
          SizedBox(width: AppSpacing.md.spMin),
          MoneyText(paise: paise, style: text.titleSmall),
        ],
      ),
    );
  }
}

class _SplitEditorSheet extends StatefulWidget {
  const _SplitEditorSheet({
    required this.vm,
    required this.initialPlan,
  });

  final SalaryPlanViewModel vm;
  final SalaryPlan initialPlan;

  @override
  State<_SplitEditorSheet> createState() => _SplitEditorSheetState();
}

class _SplitEditorSheetState extends State<_SplitEditorSheet> {
  late int _essentials;
  late int _savings;
  late int _flexible;
  late bool _useRealistic;
  late final TextEditingController _realisticController;

  @override
  void initState() {
    super.initState();
    _essentials = widget.initialPlan.essentialsPercent;
    _savings = widget.initialPlan.savingsPercent;
    _flexible = widget.initialPlan.flexiblePercent;
    _useRealistic = widget.initialPlan.useRealisticSavings;
    _realisticController = TextEditingController(
      text: widget.initialPlan.realisticSavingsPaise > 0
          ? CurrencyFormatter.formatPaise(
              widget.initialPlan.realisticSavingsPaise,
              showSymbol: false,
            )
          : '',
    );
  }

  @override
  void dispose() {
    _realisticController.dispose();
    super.dispose();
  }

  /// Keeps the 3 buckets locked to 100% by adjusting flexible (or savings) automatically.
  void _setEssentials(int value) {
    final ess = value.clamp(0, 100);
    final remaining = 100 - ess;
    final sav = _savings.clamp(0, remaining);
    final flx = remaining - sav;
    setState(() {
      _essentials = ess;
      _savings = sav;
      _flexible = flx;
    });
  }

  void _setSavings(int value) {
    final maxSavings = 100 - _essentials;
    final sav = value.clamp(0, maxSavings);
    setState(() {
      _savings = sav;
      _flexible = maxSavings - sav;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = context.text;
    final tokens = context.tokens;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md.spMin,
        0,
        AppSpacing.md.spMin,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg.spMin,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.editSplit, style: text.titleLarge),
            SizedBox(height: AppSpacing.xxs.spMin),
            Text(l10n.splitLockedHint, style: text.bodySmall),
            SizedBox(height: AppSpacing.md.spMin),
            _SliderTile(
              label: l10n.essentialsLabel,
              value: _essentials,
              color: tokens.essentials,
              onChanged: _setEssentials,
            ),
            _SliderTile(
              label: l10n.savingsLabel,
              value: _savings,
              color: tokens.savings,
              onChanged: _setSavings,
            ),
            Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xs.spMin),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(l10n.flexibleLabel, style: text.bodyMedium),
                  Text(
                    '$_flexible%',
                    style: text.titleSmall?.copyWith(color: tokens.flexible),
                  ),
                ],
              ),
            ),
            const Divider(),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                l10n.realisticSavingsToggle,
                style: text.bodyMedium,
              ),
              value: _useRealistic,
              onChanged: (v) {
                HapticFeedback.selectionClick();
                setState(() => _useRealistic = v);
              },
            ),
            if (_useRealistic) ...[
              MoneyInput(
                controller: _realisticController,
                label: l10n.realisticSavingsLabel,
              ),
              SizedBox(height: AppSpacing.sm.spMin),
            ],
            SizedBox(height: AppSpacing.md.spMin),
            PrimaryButton(
              label: l10n.savePlan,
              onPressed: () async {
                widget.vm.updatePercentages(
                  essentials: _essentials,
                  savings: _savings,
                  flexible: _flexible,
                );
                widget.vm.toggleRealisticSavings(_useRealistic);
                if (_useRealistic) {
                  widget.vm
                      .updateRealisticSavingsFromInput(_realisticController.text);
                }
                final ok = await widget.vm.save();
                if (context.mounted) Navigator.of(context).pop(ok);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SliderTile extends StatelessWidget {
  const _SliderTile({
    required this.label,
    required this.value,
    required this.color,
    required this.onChanged,
  });

  final String label;
  final int value;
  final Color color;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: text.bodyMedium),
            Text(
              '$value%',
              style: text.titleSmall?.copyWith(color: color),
            ),
          ],
        ),
        Slider(
          value: value.toDouble(),
          min: 0,
          max: 100,
          divisions: 100,
          activeColor: color,
          onChanged: (v) => onChanged(v.round()),
        ),
      ],
    );
  }
}
