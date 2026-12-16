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
          SizedBox(
              height: 42.spMin,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: monthKeys.length,
                separatorBuilder: (_, __) => SizedBox(width: 8.spMin),
                itemBuilder: (context, index) {
                  final key = monthKeys[index];
                  final selected = key == vm.selectedMonthKey;
                  final date = DateTime(int.parse(key.substring(0, 4)),
                      int.parse(key.substring(5, 7)));
                  return ChoiceChip(
                      label: Text(DateFormat('MMM yyyy').format(date)),
                      selected: selected,
                      onSelected: (_) => vm.selectMonth(key),
                      selectedColor: const Color(0xFF10B981),
                      labelStyle: tsS12W600.copyWith(
                          color: selected
                              ? Colors.white
                              : brand.onSurfaceVariant));
                },
              )),
          SizedBox(height: AppSpacing.lg.spMin),
          if (data != null)
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Container(
                        width: 30.spMin,
                        height: 30.spMin,
                        decoration: BoxDecoration(
                            color: const Color(0xFF10B981),
                            borderRadius: BorderRadius.circular(9.spMin)),
                        child: Icon(Icons.account_balance_wallet_outlined,
                            size: 18.spMin, color: Colors.white)),
                    SizedBox(width: 8.spMin),
                    Text('SALARY PLANNER',
                        style: tsS12W600.copyWith(
                            color: brand.onSurfaceVariant, letterSpacing: 1.2))
                  ]),
                  SizedBox(height: 12.spMin),
                  Text(
                    '${DateFormat('MMMM yyyy').format(DateTime(int.parse(data.monthKey.substring(0, 4)), int.parse(data.monthKey.substring(5, 7))))} Report',
                    style: tsS16W600.copyWith(color: brand.onSurface),
                  ),
                  SizedBox(height: AppSpacing.md.spMin),
                  Container(
                      padding: EdgeInsets.all(16.spMin),
                      decoration: BoxDecoration(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? const Color(0xFFF1F5F9)
                              : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(16.spMin)),
                      child: Column(children: [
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
                        SizedBox(height: 10.spMin),
                        ClipRRect(
                            borderRadius: BorderRadius.circular(99.spMin),
                            child: SizedBox(
                                height: 7.spMin,
                                child: Row(children: [
                                  Expanded(
                                      flex: 52,
                                      child: Container(
                                          color: const Color(0xFF6366F1))),
                                  Expanded(
                                      flex: 24,
                                      child: Container(
                                          color: const Color(0xFF10B981))),
                                  Expanded(
                                      flex: 24,
                                      child: Container(
                                          color: const Color(0xFFF59E0B)))
                                ]))),
                      ])),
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
          if (vm.status == ReportStatus.generating)
            AppCard(
                child:
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              SizedBox(
                  width: 34.spMin,
                  height: 34.spMin,
                  child: const CircularProgressIndicator()),
              SizedBox(width: 12.spMin),
              Text('Preparing your report…',
                  style: tsS14W600.copyWith(color: brand.onSurface))
            ])),
          if (vm.status != ReportStatus.generating &&
              vm.status != ReportStatus.success)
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
                    child: Column(children: [
                      AppCard(
                          child: Row(children: [
                        Icon(Icons.check_circle,
                            color: const Color(0xFF10B981), size: 24.spMin),
                        SizedBox(width: 8.spMin),
                        Expanded(
                            child: Text(
                                'Saved as salary-report-${vm.selectedMonthKey}.pdf',
                                style:
                                    tsS12W600.copyWith(color: brand.onSurface)))
                      ])),
                      SizedBox(height: 10.spMin),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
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
                                  name:
                                      'salary-report-${vm.selectedMonthKey}.pdf',
                                );
                              },
                              icon: const Icon(Icons.print_outlined),
                              label: Text(l10n.printPdf),
                            ),
                          ),
                        ],
                      )
                    ]),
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
