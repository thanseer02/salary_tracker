import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/constants/design_tokens.dart';
import '../../../core/currency_formatter.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/money_text.dart';
import '../../../l10n/app_localizations.dart';
import '../../../utils/brand_colors.dart';
import '../../../utils/styles.dart';
import '../../../widgets/disclaimer_card.dart';
import '../viewmodel/report_viewmodel.dart';

class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final brand = context.brand;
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

    return SingleChildScrollView(
      padding: EdgeInsets.all(AppSpacing.lg.spMin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<String>(
            initialValue: vm.selectedMonthKey,
            decoration: InputDecoration(labelText: l10n.selectMonthLabel),
            items: monthKeys
                .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                .toList(),
            onChanged: (v) {
              if (v != null) vm.selectMonth(v);
            },
          ),
          SizedBox(height: AppSpacing.lg.spMin),
          if (data != null)
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${l10n.reportPreviewTitle} (${data.monthKey})',
                    style: tsS16W600.copyWith(color: brand.onSurface),
                  ),
                  SizedBox(height: AppSpacing.md.spMin),
                  _PreviewRow(
                    label: l10n.monthlyTakeHomeLabel,
                    paise: data.worksheet.takeHomePaise,
                  ),
                  SizedBox(height: AppSpacing.sm.spMin),
                  _PreviewRow(
                    label: l10n.essentialsLabel,
                    paise: data.worksheet.essentialsPaise,
                  ),
                  SizedBox(height: AppSpacing.sm.spMin),
                  _PreviewRow(
                    label: l10n.savingsLabel,
                    paise: data.worksheet.plannedSavingsPaise,
                  ),
                  SizedBox(height: AppSpacing.sm.spMin),
                  _PreviewRow(
                    label: l10n.flexibleLabel,
                    paise: data.worksheet.flexiblePaise,
                  ),
                  Divider(height: AppSpacing.xl.spMin),
                  Text(
                    '${l10n.upcomingBillsTitle}: ${data.worksheet.bills.length} '
                    '(${CurrencyFormatter.formatPaise(data.pendingBillsPaise)} pending)',
                    style: tsS12W400.copyWith(color: brand.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          SizedBox(height: AppSpacing.lg.spMin),
          FilledButton.icon(
            onPressed: vm.status == ReportStatus.generating
                ? null
                : vm.generateReport,
            icon: vm.status == ReportStatus.generating
                ? SizedBox(
                    width: 18.spMin,
                    height: 18.spMin,
                    child: const CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.picture_as_pdf_outlined),
            label: Text(
              vm.status == ReportStatus.generating
                  ? l10n.generatingReport
                  : l10n.generateReport,
            ),
          ),
          if (vm.errorMessage != null) ...[
            SizedBox(height: AppSpacing.sm.spMin),
            Text(
              vm.errorMessage!,
              style: tsS12W400.copyWith(color: brand.danger),
            ),
          ],
          AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : AppDurations.normal,
            child: vm.status == ReportStatus.success && vm.pdfBytes != null
                ? Padding(
                    key: const ValueKey('report_actions'),
                    padding: EdgeInsets.only(top: AppSpacing.md.spMin),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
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
                        SizedBox(width: AppSpacing.sm.spMin),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final path = vm.savedFilePath ??
                                  await vm.savePdfToDevice();
                              if (path != null) {
                                await Share.shareXFiles([XFile(path)]);
                              }
                            },
                            icon: const Icon(Icons.share_outlined),
                            label: Text(l10n.sharePdf),
                          ),
                        ),
                        SizedBox(width: AppSpacing.sm.spMin),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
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
                  )
                : const SizedBox.shrink(),
          ),
          SizedBox(height: AppSpacing.lg.spMin),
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
    final brand = context.brand;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: tsS14W400.copyWith(color: brand.onSurface)),
        MoneyText(paise: paise, style: tsS14W600),
      ],
    );
  }
}
