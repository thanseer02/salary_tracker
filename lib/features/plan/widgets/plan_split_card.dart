import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/design_tokens.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/donut_split_chart.dart';
import '../../../l10n/app_localizations.dart';
import '../model/salary_plan.dart';
import 'plan_widgets.dart';

class PlanSplitCard extends StatelessWidget {
  const PlanSplitCard({super.key, required this.plan});

  final SalaryPlan plan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = context.tokens;
    final text = context.text;

    return AppCard(
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              DonutSplitChart(
                essentialsPercent: plan.essentialsPercent,
                savingsPercent: plan.savingsPercent,
                flexiblePercent: plan.flexiblePercent,
                size: 176.spMin,
              ),
              AnimatedSwitcher(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : AppDurations.fast,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.9, end: 1).animate(animation),
                    child: child,
                  ),
                ),
                child: Column(
                  key: ValueKey<String>(
                    '${plan.essentialsPercent}/${plan.savingsPercent}/${plan.flexiblePercent}',
                  ),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${plan.essentialsPercent}/${plan.savingsPercent}/${plan.flexiblePercent}',
                      style: text.titleSmall,
                    ),
                    Text('100%', style: text.bodySmall),
                  ],
                ),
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
    );
  }
}
