import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/design_tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/disclaimer_card.dart';
import '../../../widgets/state_view.dart';
import '../model/savings_tracker.dart';
import '../viewmodel/tracker_viewmodel.dart';
import '../widgets/tracker_summary_widgets.dart';
import '../widgets/tracker_widgets.dart';

class TrackerScreen extends StatelessWidget {
  const TrackerScreen({super.key});

  static final DateFormat _monthFormat = DateFormat('MMM yyyy');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final vm = context.read<TrackerViewModel>();

    return Selector<
        TrackerViewModel,
        ({bool isLoading, String? errorMessage, SavingsTracker? tracker})>(
      selector: (_, m) => (
        isLoading: m.isLoading,
        errorMessage: m.errorMessage,
        tracker: m.tracker,
      ),
      builder: (context, state, _) {
        final tracker = state.tracker;
        if (tracker == null) {
          return StateView(
            isLoading: state.isLoading,
            errorMessage: state.errorMessage,
            isEmpty: !state.isLoading && state.errorMessage == null,
            onRetry: vm.load,
            child: const SizedBox.shrink(),
          );
        }

        final entries = tracker.entries;
        final runningTotals = tracker.runningTotalsPaise;
        final totalSavedPaise =
            runningTotals.isEmpty ? 0 : runningTotals.last;
        final annualTargetPaise = tracker.annualTargetPaise;
        final progressRatio = annualTargetPaise <= 0
            ? 0.0
            : (totalSavedPaise / annualTargetPaise).clamp(0.0, 1.0);
        final currentMonthLabel = _monthFormat.format(DateTime.now());
        final currentIndex =
            entries.indexWhere((e) => e.monthLabel == currentMonthLabel);
        final hasMissedMonth =
            entries.any((e) => e.isMissed && e.actualPaise > 0);
        final onTrackCount = entries
            .where((e) => e.actualPaise > 0 && !e.isMissed)
            .length;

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
                TrackerProgressCard(
                  goalName: tracker.goalName,
                  progressRatio: progressRatio,
                  totalSavedPaise: totalSavedPaise,
                  annualTargetPaise: annualTargetPaise,
                  monthlyTargetPaise: tracker.monthlyTargetPaise,
                  onTrackCount: onTrackCount,
                  onEditGoal: () => _showGoalSheet(context, vm, tracker),
                  primaryActionLabel: currentIndex >= 0
                      ? l10n.trackerLogMonth(entries[currentIndex].monthLabel)
                      : null,
                  onPrimaryAction: currentIndex >= 0
                      ? () => showTrackerLogSheet(
                            context,
                            vm,
                            entries[currentIndex],
                            currentIndex,
                          )
                      : null,
                ),
                if (hasMissedMonth) ...[
                  SizedBox(height: AppSpacing.sm.spMin),
                  const MissedMonthBanner(),
                ],
                SizedBox(height: AppSpacing.lg.spMin),
                SectionHeader(title: l10n.trackerTitle),
                AppCard(
                  padding: EdgeInsets.symmetric(
                    vertical: AppSpacing.xxs.spMin,
                  ),
                  child: Column(
                    children: [
                      const TrackerTableHeader(),
                      const Divider(),
                      for (var i = 0; i < entries.length; i++) ...[
                        TrackerMonthRow(
                          entry: entries[i],
                          runningTotalPaise: runningTotals[i],
                          isCurrent: i == currentIndex,
                          onTap: () => showTrackerLogSheet(
                            context,
                            vm,
                            entries[i],
                            i,
                          ),
                        ),
                        if (i < entries.length - 1) const Divider(),
                      ],
                    ],
                  ),
                ),
                SizedBox(height: AppSpacing.md.spMin),
                const DisclaimerCard(),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showGoalSheet(
    BuildContext context,
    TrackerViewModel vm,
    SavingsTracker tracker,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => GoalEditorSheet(vm: vm, tracker: tracker),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.trackerSaved)),
      );
    }
  }
}
