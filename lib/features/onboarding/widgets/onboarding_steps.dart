import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants.dart';
import '../../../core/constants/design_tokens.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/donut_split_chart.dart';
import '../../../core/widgets/money_input.dart';
import '../../../core/widgets/money_text.dart';
import '../../../l10n/app_localizations.dart';

class OnboardingIncomeStep extends StatelessWidget {
  const OnboardingIncomeStep({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = context.text;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.onboardingStep1Title, style: text.headlineMedium),
          SizedBox(height: AppSpacing.xs.spMin),
          Text(l10n.onboardingStep1Note, style: text.bodySmall),
          SizedBox(height: AppSpacing.lg.spMin),
          AppCard(
            child: MoneyInput(
              controller: controller,
              label: l10n.monthlyTakeHomeLabel,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}

class OnboardingSplitStep extends StatelessWidget {
  const OnboardingSplitStep({
    super.key,
    required this.essentialsPaise,
    required this.savingsPaise,
    required this.flexiblePaise,
  });

  final int essentialsPaise;
  final int savingsPaise;
  final int flexiblePaise;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = context.text;
    final tokens = context.tokens;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.onboardingStep2Title, style: text.headlineMedium),
          SizedBox(height: AppSpacing.xs.spMin),
          Text(l10n.onboardingStep2Subtitle, style: text.bodySmall),
          SizedBox(height: AppSpacing.lg.spMin),
          AppCard(
            child: Column(
              children: [
                const DonutSplitChart(
                  essentialsPercent: AppConstants.defaultEssentialsPercent,
                  savingsPercent: AppConstants.defaultSavingsPercent,
                  flexiblePercent: AppConstants.defaultFlexiblePercent,
                  size: 168,
                ),
                SizedBox(height: AppSpacing.lg.spMin),
                _BucketRow(
                  color: tokens.essentials,
                  label: l10n.essentialsLabel,
                  percent: AppConstants.defaultEssentialsPercent,
                  paise: essentialsPaise,
                ),
                const Divider(),
                _BucketRow(
                  color: tokens.savings,
                  label: l10n.savingsLabel,
                  percent: AppConstants.defaultSavingsPercent,
                  paise: savingsPaise,
                ),
                const Divider(),
                _BucketRow(
                  color: tokens.flexible,
                  label: l10n.flexibleLabel,
                  percent: AppConstants.defaultFlexiblePercent,
                  paise: flexiblePaise,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class OnboardingGoalStep extends StatelessWidget {
  const OnboardingGoalStep({
    super.key,
    required this.goalController,
    required this.targetController,
  });

  final TextEditingController goalController;
  final TextEditingController targetController;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = context.text;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.onboardingStep3Title, style: text.headlineMedium),
          SizedBox(height: AppSpacing.xs.spMin),
          Text(l10n.onboardingStep3Subtitle, style: text.bodySmall),
          SizedBox(height: AppSpacing.lg.spMin),
          AppCard(
            child: Column(
              children: [
                TextField(
                  controller: goalController,
                  decoration: InputDecoration(
                    labelText: l10n.goalNameLabel,
                    hintText: l10n.onboardingGoalHint,
                  ),
                ),
                SizedBox(height: AppSpacing.md.spMin),
                MoneyInput(
                  controller: targetController,
                  label: l10n.monthlyTargetLabel,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BucketRow extends StatelessWidget {
  const _BucketRow({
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
