import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/design_tokens.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/money_text.dart';
import '../../../l10n/app_localizations.dart';
import '../model/report_data.dart';

class ReportPreviewCard extends StatelessWidget {
  const ReportPreviewCard({
    super.key,
    required this.data,
    required this.monthTitle,
  });

  final ReportData data;
  final String monthTitle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final tokens = context.tokens;
    final text = context.text;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32.spMin,
                height: 32.spMin,
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(AppRadius.sm.spMin),
                ),
                child: Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 18.spMin,
                  color: colors.onPrimary,
                ),
              ),
              SizedBox(width: AppSpacing.xs.spMin),
              Text(l10n.appTitle.toUpperCase(), style: text.labelMedium),
            ],
          ),
          SizedBox(height: AppSpacing.sm.spMin),
          Text(l10n.reportSummaryTitle(monthTitle), style: text.titleLarge),
          SizedBox(height: AppSpacing.md.spMin),
          Container(
            padding: EdgeInsets.all(AppSpacing.md.spMin),
            decoration: BoxDecoration(
              color: tokens.surfaceSubtle,
              borderRadius: BorderRadius.circular(AppRadius.md.spMin),
            ),
            child: Column(
              children: [
                _PreviewRow(
                  label: l10n.monthlyTakeHomeLabel,
                  paise: data.worksheet.takeHomePaise,
                ),
                SizedBox(height: AppSpacing.xs.spMin),
                _PreviewRow(
                  label: l10n.essentialsLabel,
                  paise: data.worksheet.essentialsPaise,
                ),
                SizedBox(height: AppSpacing.xs.spMin),
                _PreviewRow(
                  label: l10n.savingsLabel,
                  paise: data.worksheet.plannedSavingsPaise,
                ),
                SizedBox(height: AppSpacing.xs.spMin),
                _PreviewRow(
                  label: l10n.flexibleLabel,
                  paise: data.worksheet.flexiblePaise,
                ),
                SizedBox(height: AppSpacing.sm.spMin),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.pill.spMin),
                  child: SizedBox(
                    height: 8.spMin,
                    child: Row(
                      children: [
                        Expanded(
                          flex: data.plan.essentialsPercent.clamp(1, 100),
                          child: Container(color: tokens.essentials),
                        ),
                        Expanded(
                          flex: data.plan.savingsPercent.clamp(1, 100),
                          child: Container(color: tokens.savings),
                        ),
                        Expanded(
                          flex: data.plan.flexiblePercent.clamp(1, 100),
                          child: Container(color: tokens.flexible),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: AppSpacing.sm.spMin),
          Text(
            l10n.reportBillsSummary(
              data.worksheet.bills.where((b) => b.isPaid).length,
              data.worksheet.bills.where((b) => !b.isPaid).length,
            ),
            style: text.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _PreviewRow extends StatelessWidget {
  const _PreviewRow({required this.label, required this.paise});

  final String label;
  final int paise;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: Text(label, style: text.bodyMedium)),
        MoneyText(paise: paise, style: text.titleSmall),
      ],
    );
  }
}
