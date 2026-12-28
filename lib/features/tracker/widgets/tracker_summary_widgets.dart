import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/design_tokens.dart';
import '../../../core/currency_formatter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/animated_progress_ring.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/money_text.dart';
import '../../../l10n/app_localizations.dart';

class TrackerProgressCard extends StatelessWidget {
  const TrackerProgressCard({
    super.key,
    required this.progressRatio,
    required this.totalSavedPaise,
    required this.annualTargetPaise,
  });

  final double progressRatio;
  final int totalSavedPaise;
  final int annualTargetPaise;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = context.text;

    return AppCard(
      child: Row(
        children: [
          AnimatedProgressRing(
            progress: progressRatio,
            size: 84.spMin,
            strokeWidth: 8.spMin,
          ),
          SizedBox(width: AppSpacing.md.spMin),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.annualTargetProgress.toUpperCase(),
                  style: text.labelMedium,
                ),
                SizedBox(height: AppSpacing.xxs.spMin),
                MoneyText(
                  paise: totalSavedPaise,
                  style: text.headlineMedium,
                ),
                Text(
                  l10n.savedOfTarget(
                    CurrencyFormatter.formatPaise(totalSavedPaise),
                    CurrencyFormatter.formatPaise(annualTargetPaise),
                  ),
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MissedMonthBanner extends StatelessWidget {
  const MissedMonthBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = context.tokens;
    final text = context.text;

    return Container(
      padding: EdgeInsets.all(AppSpacing.sm.spMin),
      decoration: BoxDecoration(
        color: tokens.warningBg,
        borderRadius: BorderRadius.circular(AppRadius.md.spMin),
      ),
      child: Row(
        children: [
          Icon(
            Icons.lightbulb_outline_rounded,
            size: 18.spMin,
            color: tokens.warning,
          ),
          SizedBox(width: AppSpacing.xs.spMin),
          Expanded(
            child: Text(
              l10n.missedMonthGuidance,
              style: text.bodySmall?.copyWith(color: tokens.warning),
            ),
          ),
        ],
      ),
    );
  }
}
