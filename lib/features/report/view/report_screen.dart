import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/constants/design_tokens.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/disclaimer_card.dart';
import '../viewmodel/report_viewmodel.dart';

class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  String _formatMonth(String key, String pattern) {
    final parts = key.split('-');
    if (parts.length != 2) return key;
    final year = int.tryParse(parts[0]) ?? DateTime.now().year;
    final month = int.tryParse(parts[1]) ?? DateTime.now().month;
    return DateFormat(pattern).format(DateTime(year, month, 1));
  }

  Future<bool> _ensureGenerated(ReportViewModel vm) async {
    if (vm.pdfBytes != null && vm.status == ReportStatus.success) {
      return true;
    }
    return vm.generateReport();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final tokens = context.tokens;
    final text = context.text;
    final vm = context.watch<ReportViewModel>();
    final data = vm.reportData;

    final now = DateTime.now();
    final monthKeys = List.generate(12, (i) {
      final d = DateTime(now.year, now.month - 2 + i, 1);
      return DateFormat('yyyy-MM').format(d);
    });
    if (!monthKeys.contains(vm.selectedMonthKey)) {
      monthKeys.insert(0, vm.selectedMonthKey);
    }

    final isGenerating = vm.status == ReportStatus.generating;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md.spMin,
        AppSpacing.xs.spMin,
        AppSpacing.md.spMin,
        AppSpacing.navBarClearance.spMin,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 44.spMin,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: monthKeys.length,
              separatorBuilder: (_, __) =>
                  SizedBox(width: AppSpacing.xs.spMin),
              itemBuilder: (context, index) {
                final key = monthKeys[index];
                final selected = key == vm.selectedMonthKey;
                return ChoiceChip(
                  label: Text(_formatMonth(key, 'MMM yyyy')),
                  selected: selected,
                  onSelected: (_) {
                    HapticFeedback.selectionClick();
                    vm.selectMonth(key);
                  },
                  selectedColor: colors.primaryContainer,
                  labelStyle: text.labelLarge?.copyWith(
                    color: selected
                        ? colors.onPrimaryContainer
                        : tokens.textMuted,
                  ),
                );
              },
            ),
          ),
          SizedBox(height: AppSpacing.md.spMin),
          if (data == null)
            AppCard(
              child: EmptyState(
                icon: Icons.picture_as_pdf_outlined,
                title: l10n.emptyStateMessage,
                actionLabel: l10n.retry,
                onAction: vm.loadPreview,
              ),
            )
          else
            AppCard(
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
                          borderRadius:
                              BorderRadius.circular(AppRadius.sm.spMin),
                        ),
                        child: Icon(
                          Icons.account_balance_wallet_outlined,
                          size: 18.spMin,
                          color: colors.onPrimary,
                        ),
                      ),
                      SizedBox(width: AppSpacing.xs.spMin),
                      Text(
                        l10n.appTitle.toUpperCase(),
                        style: text.labelMedium,
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.sm.spMin),
                  Text(
                    l10n.reportSummaryTitle(
                      _formatMonth(data.monthKey, 'MMMM yyyy'),
                    ),
                    style: text.titleLarge,
                  ),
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
                          borderRadius:
                              BorderRadius.circular(AppRadius.pill.spMin),
                          child: SizedBox(
                            height: 8.spMin,
                            child: Row(
                              children: [
                                Expanded(
                                  flex: data.plan.essentialsPercent
                                      .clamp(1, 100),
                                  child: Container(color: tokens.essentials),
                                ),
                                Expanded(
                                  flex:
                                      data.plan.savingsPercent.clamp(1, 100),
                                  child: Container(color: tokens.savings),
                                ),
                                Expanded(
                                  flex:
                                      data.plan.flexiblePercent.clamp(1, 100),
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
            ),
          if (vm.errorMessage != null) ...[
            SizedBox(height: AppSpacing.sm.spMin),
            Text(
              vm.errorMessage!,
              style: text.bodySmall?.copyWith(color: tokens.error),
            ),
          ],
          if (vm.status == ReportStatus.success) ...[
            SizedBox(height: AppSpacing.sm.spMin),
            Container(
              padding: EdgeInsets.all(AppSpacing.sm.spMin),
              decoration: BoxDecoration(
                color: tokens.successBg,
                borderRadius: BorderRadius.circular(AppRadius.md.spMin),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    color: tokens.success,
                    size: 18.spMin,
                  ),
                  SizedBox(width: AppSpacing.xs.spMin),
                  Expanded(
                    child: Text(
                      l10n.reportSavedFile(vm.selectedMonthKey),
                      style: text.bodySmall?.copyWith(color: tokens.success),
                    ),
                  ),
                ],
              ),
            ),
          ],
          SizedBox(height: AppSpacing.md.spMin),
          PrimaryButton(
            label: isGenerating ? l10n.generatingReport : l10n.sharePdf,
            icon: Icons.share_rounded,
            isLoading: isGenerating,
            onPressed: data == null
                ? null
                : () async {
                    final ok = await _ensureGenerated(vm);
                    if (!ok) return;
                    final path =
                        vm.savedFilePath ?? await vm.savePdfToDevice();
                    if (path != null) {
                      await Share.shareXFiles([XFile(path)]);
                    }
                  },
          ),
          SizedBox(height: AppSpacing.xs.spMin),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: isGenerating || data == null
                      ? null
                      : () async {
                          HapticFeedback.lightImpact();
                          final ok = await _ensureGenerated(vm);
                          if (!ok) return;
                          final path = await vm.savePdfToDevice();
                          if (path != null && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(l10n.reportSavedTo(path)),
                              ),
                            );
                          }
                        },
                  icon: const Icon(Icons.download_outlined),
                  label: Text(l10n.savePdf),
                ),
              ),
              SizedBox(width: AppSpacing.xs.spMin),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: isGenerating || data == null
                      ? null
                      : () async {
                          HapticFeedback.lightImpact();
                          final ok = await _ensureGenerated(vm);
                          if (!ok || vm.pdfBytes == null) return;
                          await Printing.layoutPdf(
                            onLayout: (_) async => vm.pdfBytes!,
                            name: 'salary-report-${vm.selectedMonthKey}.pdf',
                          );
                        },
                  icon: const Icon(Icons.print_outlined),
                  label: Text(l10n.printPdf),
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.md.spMin),
          const DisclaimerCard(),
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
        Expanded(
          child: Text(label, style: text.bodyMedium),
        ),
        MoneyText(paise: paise, style: text.titleSmall),
      ],
    );
  }
}
