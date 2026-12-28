import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/design_tokens.dart';
import '../../../core/theme/app_colors.dart';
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
    final colors = context.colors;
    final text = context.text;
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
        final hasMissedMonth =
            entries.any((e) => e.isMissed && e.actualPaise > 0);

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
                  children: [
                    Expanded(
                      child: Text(
                        tracker.goalName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleLarge,
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.editGoal,
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _showGoalSheet(context, vm, tracker),
                      icon: Icon(
                        Icons.edit_outlined,
                        size: 20.spMin,
                        color: colors.primary,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.xxs.spMin),
                TrackerProgressCard(
                  progressRatio: progressRatio,
                  totalSavedPaise: totalSavedPaise,
                  annualTargetPaise: annualTargetPaise,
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
                      for (var i = 0; i < entries.length; i++) ...[
                        TrackerMonthRow(
                          entry: entries[i],
                          runningTotalPaise: runningTotals[i],
                          isCurrent:
                              entries[i].monthLabel == currentMonthLabel,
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
