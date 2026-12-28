import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/design_tokens.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/state_view.dart';
import '../model/monthly_worksheet.dart';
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
  static final DateFormat _monthKeyFormat = DateFormat('yyyy-MM');
  static final DateFormat _monthTitleFormat = DateFormat('MMMM yyyy');

  _WorksheetTab _tab = _WorksheetTab.summary;

  DateTime? _parseMonthKey(String monthKey) {
    final parts = monthKey.split('-');
    if (parts.length != 2) return null;
    final now = DateTime.now();
    final year = int.tryParse(parts[0]) ?? now.year;
    final month = int.tryParse(parts[1]) ?? now.month;
    return DateTime(year, month, 1);
  }

  void _shiftMonth(WorksheetViewModel vm, int delta) {
    final current = _parseMonthKey(vm.selectedMonthKey);
    if (current == null) return;
    final next = DateTime(current.year, current.month + delta, 1);
    HapticFeedback.selectionClick();
    vm.load(_monthKeyFormat.format(next));
  }

  String _formatMonthTitle(String monthKey) {
    final date = _parseMonthKey(monthKey);
    return date == null ? monthKey : _monthTitleFormat.format(date);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final text = context.text;
    final vm = context.read<WorksheetViewModel>();

    return Selector<
        WorksheetViewModel,
        ({
          bool isLoading,
          String? errorMessage,
          String selectedMonthKey,
          MonthlyWorksheet? worksheet,
        })>(
      selector: (_, m) => (
        isLoading: m.isLoading,
        errorMessage: m.errorMessage,
        selectedMonthKey: m.selectedMonthKey,
        worksheet: m.worksheet,
      ),
      builder: (context, state, _) {
        final ws = state.worksheet;
        if (ws == null) {
          return StateView(
            isLoading: state.isLoading,
            errorMessage: state.errorMessage,
            isEmpty: !state.isLoading && state.errorMessage == null,
            onRetry: vm.load,
            child: const SizedBox.shrink(),
          );
        }

        final mediaPadding = MediaQuery.paddingOf(context);
        final topPadding = mediaPadding.top + kToolbarHeight;
        final bottomPadding =
            82.spMin + mediaPadding.bottom + AppSpacing.md.spMin;

        return StateView(
          isLoading: state.isLoading,
          errorMessage: null,
          isEmpty: false,
          onRetry: vm.load,
          child: SingleChildScrollView(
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
                      _formatMonthTitle(state.selectedMonthKey),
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
      },
    );
  }
}
