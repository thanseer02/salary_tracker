import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/design_tokens.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/state_view.dart';
import '../viewmodel/worksheet_viewmodel.dart';
import '../widgets/worksheet_bills_section.dart';
import '../widgets/worksheet_review_section.dart';
import '../widgets/worksheet_summary_section.dart';

enum _WorksheetTab { summary, bills, review }

class WorksheetScreen extends StatefulWidget {
  const WorksheetScreen({super.key});

  @override
  State<WorksheetScreen> createState() => _WorksheetScreenState();
}

class _WorksheetScreenState extends State<WorksheetScreen> {
  _WorksheetTab _tab = _WorksheetTab.summary;

  void _shiftMonth(WorksheetViewModel vm, int delta) {
    final parts = vm.selectedMonthKey.split('-');
    if (parts.length != 2) return;
    final year = int.tryParse(parts[0]) ?? DateTime.now().year;
    final month = int.tryParse(parts[1]) ?? DateTime.now().month;
    final next = DateTime(year, month + delta, 1);
    HapticFeedback.selectionClick();
    vm.load(DateFormat('yyyy-MM').format(next));
  }

  String _formatMonthTitle(String monthKey) {
    final parts = monthKey.split('-');
    if (parts.length != 2) return monthKey;
    final year = int.tryParse(parts[0]) ?? DateTime.now().year;
    final month = int.tryParse(parts[1]) ?? DateTime.now().month;
    return DateFormat('MMMM yyyy').format(DateTime(year, month, 1));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final text = context.text;
    final vm = context.watch<WorksheetViewModel>();
    final ws = vm.worksheet;
    final topPadding = MediaQuery.paddingOf(context).top + kToolbarHeight;
    final bottomPadding =
        82.spMin + MediaQuery.paddingOf(context).bottom + AppSpacing.md.spMin;

    return StateView(
      isLoading: vm.isLoading,
      errorMessage: ws == null ? vm.errorMessage : null,
      isEmpty: ws == null && !vm.isLoading && vm.errorMessage == null,
      onRetry: vm.load,
      child: ws == null
          ? const SizedBox.shrink()
          : SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md.spMin,
                topPadding + AppSpacing.xs.spMin,
                AppSpacing.md.spMin,
                bottomPadding,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () => _shiftMonth(vm, -1),
                        icon: const Icon(Icons.chevron_left_rounded),
                      ),
                      Text(
                        _formatMonthTitle(vm.selectedMonthKey),
                        style: text.titleMedium,
                      ),
                      IconButton(
                        onPressed: () => _shiftMonth(vm, 1),
                        icon: const Icon(Icons.chevron_right_rounded),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.xs.spMin),
                  SegmentedButton<_WorksheetTab>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: _WorksheetTab.summary,
                        label: Text(l10n.worksheetTabSummary),
                      ),
                      ButtonSegment(
                        value: _WorksheetTab.bills,
                        label: Text(l10n.worksheetTabBills),
                      ),
                      ButtonSegment(
                        value: _WorksheetTab.review,
                        label: Text(l10n.worksheetTabReview),
                      ),
                    ],
                    selected: {_tab},
                    onSelectionChanged: (selection) {
                      HapticFeedback.selectionClick();
                      setState(() => _tab = selection.first);
                    },
                    style: SegmentedButton.styleFrom(
                      selectedBackgroundColor: colors.primaryContainer,
                      selectedForegroundColor: colors.onPrimaryContainer,
                    ),
                  ),
                  SizedBox(height: AppSpacing.md.spMin),
                  AnimatedSwitcher(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : AppDurations.fast,
                    child: KeyedSubtree(
                      key: ValueKey<_WorksheetTab>(_tab),
                      child: switch (_tab) {
                        _WorksheetTab.summary =>
                          WorksheetSummarySection(worksheet: ws, vm: vm),
                        _WorksheetTab.bills =>
                          WorksheetBillsSection(worksheet: ws, vm: vm),
                        _WorksheetTab.review =>
                          WorksheetReviewSection(worksheet: ws, vm: vm),
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
