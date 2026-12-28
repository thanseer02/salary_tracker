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
import '../../../core/widgets/primary_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/disclaimer_card.dart';
import '../viewmodel/report_viewmodel.dart';
import '../widgets/report_preview_card.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final vm = context.read<ReportViewModel>();
      if (vm.reportData == null) {
        vm.loadPreview();
      }
    });
  }

  String _formatMonth(String key, String pattern) {
    final parts = key.split('-');
    if (parts.length != 2) return key;
    final year = int.tryParse(parts[0]) ?? DateTime.now().year;
    final month = int.tryParse(parts[1]) ?? DateTime.now().month;
    return DateFormat(pattern).format(DateTime(year, month, 1));
  }

  Future<bool> _ensureGenerated(ReportViewModel vm) async {
    if (vm.pdfBytes != null && vm.status == ReportStatus.success) return true;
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
    final topPadding = MediaQuery.paddingOf(context).top + kToolbarHeight;

    final bottomPadding =
        MediaQuery.paddingOf(context).bottom + AppSpacing.lg.spMin;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md.spMin,
        topPadding + AppSpacing.xs.spMin,
        AppSpacing.md.spMin,
        bottomPadding,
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
              padding: EdgeInsets.zero,
              child: EmptyState(
                icon: Icons.picture_as_pdf_outlined,
                title: l10n.emptyStateMessage,
                actionLabel: l10n.retry,
                onAction: vm.loadPreview,
              ),
            )
          else
            ReportPreviewCard(
              data: data,
              monthTitle: _formatMonth(data.monthKey, 'MMMM yyyy'),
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
                      await SharePlus.instance.share(
                        ShareParams(files: [XFile(path)]),
                      );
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
                              SnackBar(content: Text(l10n.reportSavedTo(path))),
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
