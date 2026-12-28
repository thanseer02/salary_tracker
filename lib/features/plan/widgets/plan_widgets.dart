import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/design_tokens.dart';
import '../../../core/currency_formatter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/money_input.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../l10n/app_localizations.dart';
import '../model/salary_plan.dart';
import '../viewmodel/salary_plan_viewmodel.dart';

class SplitRow extends StatelessWidget {
  const SplitRow({
    super.key,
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
          Expanded(child: Text(label, style: text.bodyMedium)),
          Text('$percent%', style: text.labelMedium),
          SizedBox(width: AppSpacing.md.spMin),
          MoneyText(paise: paise, style: text.titleSmall),
        ],
      ),
    );
  }
}

class SplitEditorSheet extends StatefulWidget {
  const SplitEditorSheet({
    super.key,
    required this.vm,
    required this.initialPlan,
  });

  final SalaryPlanViewModel vm;
  final SalaryPlan initialPlan;

  @override
  State<SplitEditorSheet> createState() => _SplitEditorSheetState();
}

class _SplitEditorSheetState extends State<SplitEditorSheet> {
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

  void _setEssentials(int value) {
    final ess = value.clamp(0, 100);
    final remaining = 100 - ess;
    final sav = _savings.clamp(0, remaining);
    setState(() {
      _essentials = ess;
      _savings = sav;
      _flexible = remaining - sav;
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
              title: Text(l10n.realisticSavingsToggle, style: text.bodyMedium),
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
            Text('$value%', style: text.titleSmall?.copyWith(color: color)),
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

Future<void> showPlanIncomeSheet(
  BuildContext context,
  SalaryPlanViewModel vm,
  SalaryPlan plan,
) async {
  final l10n = AppLocalizations.of(context)!;
  final controller = TextEditingController(
    text: CurrencyFormatter.formatPaise(plan.takeHomePaise, showSymbol: false),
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
