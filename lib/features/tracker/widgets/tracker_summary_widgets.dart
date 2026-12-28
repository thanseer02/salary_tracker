import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/design_tokens.dart';
import '../../../core/currency_formatter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/animated_progress_ring.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../l10n/app_localizations.dart';

class TrackerProgressCard extends StatelessWidget {
  const TrackerProgressCard({
    super.key,
    required this.goalName,
    required this.progressRatio,
    required this.totalSavedPaise,
    required this.annualTargetPaise,
    required this.monthlyTargetPaise,
    required this.onTrackCount,
    required this.onEditGoal,
    this.primaryActionLabel,
    this.onPrimaryAction,
  });

  final String goalName;
  final double progressRatio;
  final int totalSavedPaise;
  final int annualTargetPaise;
  final int monthlyTargetPaise;
  final int onTrackCount;
  final VoidCallback onEditGoal;
  final String? primaryActionLabel;
  final VoidCallback? onPrimaryAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final tokens = context.tokens;
    final text = context.text;
    final remaining = annualTargetPaise - totalSavedPaise;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  goalName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium,
                ),
              ),
              IconButton(
                tooltip: l10n.editGoal,
                visualDensity: VisualDensity.compact,
                onPressed: onEditGoal,
                icon: Icon(
                  Icons.edit_outlined,
                  size: 18.spMin,
                  color: colors.primary,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.xs.spMin),
          Row(
            children: [
              AnimatedProgressRing(
                progress: progressRatio,
                size: 88.spMin,
                strokeWidth: 8.spMin,
              ),
              SizedBox(width: AppSpacing.md.spMin),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.annualTargetProgress.toUpperCase(),
                      style: text.labelSmall?.copyWith(color: tokens.textMuted),
                    ),
                    SizedBox(height: AppSpacing.xxs.spMin),
                    MoneyText(
                      paise: totalSavedPaise,
                      style: text.headlineMedium,
                    ),
                    SizedBox(height: AppSpacing.xxs.spMin),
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
          SizedBox(height: AppSpacing.sm.spMin),
          const Divider(),
          SizedBox(height: AppSpacing.xs.spMin),
          Row(
            children: [
              Expanded(
                child: _MiniStat(
                  label: l10n.monthlyTargetLabel,
                  value: CurrencyFormatter.formatPaise(monthlyTargetPaise),
                ),
              ),
              SizedBox(width: AppSpacing.sm.spMin),
              Expanded(
                child: _MiniStat(
                  label: l10n.trackerOnTrackCount(onTrackCount),
                  value: remaining <= 0
                      ? l10n.trackerGoalReached
                      : l10n.trackerRemaining(
                          CurrencyFormatter.formatPaise(remaining),
                        ),
                  valueColor: remaining <= 0 ? tokens.success : null,
                ),
              ),
            ],
          ),
          if (primaryActionLabel != null && onPrimaryAction != null) ...[
            SizedBox(height: AppSpacing.md.spMin),
            PrimaryButton(
              label: primaryActionLabel!,
              icon: Icons.add_rounded,
              onPressed: onPrimaryAction,
            ),
          ],
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final tokens = context.tokens;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: text.labelSmall?.copyWith(color: tokens.textMuted),
        ),
        SizedBox(height: 2.spMin),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: text.titleSmall?.copyWith(color: valueColor),
        ),
      ],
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

class TrackerTableHeader extends StatelessWidget {
  const TrackerTableHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = context.text.labelSmall?.copyWith(
      color: context.tokens.textMuted,
      fontWeight: FontWeight.w600,
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md.spMin,
        AppSpacing.xs.spMin,
        AppSpacing.md.spMin,
        AppSpacing.xs.spMin,
      ),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Text(l10n.trackerColMonth.toUpperCase(), style: style),
          ),
          Expanded(
            flex: 3,
            child: Text(
              l10n.trackerColSaved.toUpperCase(),
              textAlign: TextAlign.right,
              style: style,
            ),
          ),
          SizedBox(width: AppSpacing.sm.spMin),
          Expanded(
            flex: 3,
            child: Text(
              l10n.trackerColTotal.toUpperCase(),
              textAlign: TextAlign.right,
              style: style,
            ),
          ),
        ],
      ),
    );
  }
}
