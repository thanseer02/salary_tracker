import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/design_tokens.dart';
import '../../../core/currency_formatter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/animated_progress_ring.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/money_input.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/section_header.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/disclaimer_card.dart';
import '../../../widgets/state_view.dart';
import '../model/savings_tracker.dart';
import '../viewmodel/tracker_viewmodel.dart';

class TrackerScreen extends StatelessWidget {
  const TrackerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final tokens = context.tokens;
    final text = context.text;
    final vm = context.watch<TrackerViewModel>();
    final tracker = vm.tracker;

    final currentMonthLabel = DateFormat('MMM yyyy').format(DateTime.now());
    final hasMissedMonth =
        tracker?.entries.any((e) => e.isMissed && e.actualPaise > 0) ?? false;

    return StateView(
      isLoading: vm.isLoading,
      errorMessage: tracker == null ? vm.errorMessage : null,
      isEmpty: tracker == null && !vm.isLoading && vm.errorMessage == null,
      onRetry: vm.load,
      child: tracker == null
          ? const SizedBox.shrink()
          : SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md.spMin,
                AppSpacing.xs.spMin,
                AppSpacing.md.spMin,
                AppSpacing.navBarClearance.spMin,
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
                        onPressed: () => _showGoalSheet(context, vm, tracker),
                        icon: Icon(
                          Icons.edit_outlined,
                          size: 20.spMin,
                          color: colors.primary,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.xs.spMin),
                  AppCard(
                    child: Row(
                      children: [
                        AnimatedProgressRing(
                          progress: tracker.progressRatio,
                          size: 76,
                          strokeWidth: 8,
                        ),
                        SizedBox(width: AppSpacing.md.spMin),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.annualTargetProgress.toUpperCase(),
                                style: text.labelMedium,
                              ),
                              SizedBox(height: AppSpacing.xxs.spMin),
                              MoneyText(
                                paise: tracker.totalSavedPaise,
                                style: text.headlineMedium,
                              ),
                              Text(
                                l10n.savedOfTarget(
                                  CurrencyFormatter.formatPaise(
                                    tracker.totalSavedPaise,
                                  ),
                                  CurrencyFormatter.formatPaise(
                                    tracker.annualTargetPaise,
                                  ),
                                ),
                                style: text.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (hasMissedMonth) ...[
                    SizedBox(height: AppSpacing.sm.spMin),
                    Container(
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
                              style: text.bodySmall?.copyWith(
                                color: tokens.warning,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  SizedBox(height: AppSpacing.lg.spMin),
                  SectionHeader(title: l10n.trackerTitle),
                  AppCard(
                    padding: EdgeInsets.symmetric(
                      vertical: AppSpacing.xxs.spMin,
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < tracker.entries.length; i++) ...[
                          _MonthRow(
                            entry: tracker.entries[i],
                            runningTotalPaise: tracker.runningTotalsPaise[i],
                            isCurrent:
                                tracker.entries[i].monthLabel == currentMonthLabel,
                            onTap: () => _showLogSheet(
                              context,
                              vm,
                              tracker.entries[i],
                              i,
                            ),
                          ),
                          if (i < tracker.entries.length - 1) const Divider(),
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
      builder: (_) => _GoalEditorSheet(vm: vm, tracker: tracker),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.trackerSaved)),
      );
    }
  }

  Future<void> _showLogSheet(
    BuildContext context,
    TrackerViewModel vm,
    TrackerMonthEntry entry,
    int index,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(
      text: entry.actualPaise > 0
          ? CurrencyFormatter.formatPaise(entry.actualPaise, showSymbol: false)
          : '',
    );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.md.spMin,
            0,
            AppSpacing.md.spMin,
            MediaQuery.viewInsetsOf(ctx).bottom + AppSpacing.lg.spMin,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${l10n.logSavingsTitle} — ${entry.monthLabel}',
                style: ctx.text.titleLarge,
              ),
              SizedBox(height: AppSpacing.xxs.spMin),
              Text(
                '${l10n.colTarget}: ${CurrencyFormatter.formatPaise(entry.targetPaise)}',
                style: ctx.text.bodySmall,
              ),
              SizedBox(height: AppSpacing.md.spMin),
              MoneyInput(
                controller: controller,
                label: l10n.colActual,
                autofocus: true,
              ),
              SizedBox(height: AppSpacing.md.spMin),
              PrimaryButton(
                label: l10n.save,
                onPressed: () async {
                  vm.updateActualForMonth(index, controller.text);
                  final ok = await vm.save();
                  if (ctx.mounted) Navigator.of(ctx).pop();
                  if (ok && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.trackerSaved)),
                    );
                  }
                },
              ),
            ],
          ),
        );
      },
    );
    controller.dispose();
  }
}

class _MonthRow extends StatelessWidget {
  const _MonthRow({
    required this.entry,
    required this.runningTotalPaise,
    required this.isCurrent,
    required this.onTap,
  });

  final TrackerMonthEntry entry;
  final int runningTotalPaise;
  final bool isCurrent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final tokens = context.tokens;
    final text = context.text;

    final hasLogged = entry.actualPaise > 0;
    final isMissed = hasLogged && entry.isMissed;

    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        constraints: BoxConstraints(
          minHeight: AppSpacing.minTouchTarget.spMin,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md.spMin,
          vertical: AppSpacing.sm.spMin,
        ),
        color: isCurrent
            ? colors.primaryContainer.withValues(alpha: 0.35)
            : null,
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Row(
                children: [
                  if (isCurrent) ...[
                    Container(
                      width: 6.spMin,
                      height: 6.spMin,
                      decoration: BoxDecoration(
                        color: colors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: AppSpacing.xs.spMin),
                  ],
                  Flexible(
                    child: Text(
                      entry.monthLabel,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall?.copyWith(
                        color: isCurrent ? colors.primary : colors.onSurface,
                      ),
                    ),
                  ),
                  if (isMissed) ...[
                    SizedBox(width: AppSpacing.xs.spMin),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs.spMin,
                        vertical: 2.spMin,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.warningBg,
                        borderRadius:
                            BorderRadius.circular(AppRadius.pill.spMin),
                      ),
                      child: Text(
                        l10n.missedBadge,
                        style: text.labelSmall?.copyWith(
                          color: tokens.warning,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: hasLogged
                  ? MoneyText(
                      paise: entry.actualPaise,
                      style: text.bodyMedium,
                    )
                  : Text(
                      l10n.tapToLog,
                      style: text.bodySmall?.copyWith(
                        color: isCurrent ? colors.primary : tokens.textMuted,
                      ),
                    ),
            ),
            MoneyText(
              paise: runningTotalPaise,
              style: text.titleSmall?.copyWith(color: colors.primary),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalEditorSheet extends StatefulWidget {
  const _GoalEditorSheet({
    required this.vm,
    required this.tracker,
  });

  final TrackerViewModel vm;
  final SavingsTracker tracker;

  @override
  State<_GoalEditorSheet> createState() => _GoalEditorSheetState();
}

class _GoalEditorSheetState extends State<_GoalEditorSheet> {
  late final TextEditingController _goalController;
  late final TextEditingController _targetController;
  late int _startMonth;

  @override
  void initState() {
    super.initState();
    _goalController = TextEditingController(text: widget.tracker.goalName);
    _targetController = TextEditingController(
      text: CurrencyFormatter.formatPaise(
        widget.tracker.monthlyTargetPaise,
        showSymbol: false,
      ),
    );
    _startMonth = widget.tracker.startMonth;
  }

  @override
  void dispose() {
    _goalController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md.spMin,
        0,
        AppSpacing.md.spMin,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg.spMin,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.editGoal, style: context.text.titleLarge),
            SizedBox(height: AppSpacing.md.spMin),
            TextField(
              controller: _goalController,
              decoration: InputDecoration(labelText: l10n.goalNameLabel),
            ),
            SizedBox(height: AppSpacing.sm.spMin),
            DropdownButtonFormField<int>(
              initialValue: _startMonth,
              decoration: InputDecoration(labelText: l10n.startMonthLabel),
              items: List.generate(12, (i) {
                final month = i + 1;
                final label = DateFormat('MMMM').format(
                  DateTime(widget.tracker.startYear, month),
                );
                return DropdownMenuItem(value: month, child: Text(label));
              }),
              onChanged: (m) {
                if (m != null) setState(() => _startMonth = m);
              },
            ),
            SizedBox(height: AppSpacing.sm.spMin),
            MoneyInput(
              controller: _targetController,
              label: l10n.monthlyTargetLabel,
            ),
            SizedBox(height: AppSpacing.md.spMin),
            PrimaryButton(
              label: l10n.saveTracker,
              onPressed: () async {
                final name = _goalController.text.trim();
                if (name.isNotEmpty) {
                  widget.vm.updateGoalName(name);
                }
                widget.vm.updateStartMonth(
                  _startMonth,
                  widget.tracker.startYear,
                );
                widget.vm.updateMonthlyTargetFromInput(_targetController.text);
                final ok = await widget.vm.save();
                if (context.mounted) Navigator.of(context).pop(ok);
              },
            ),
          ],
        ),
      ),
    );
  }
}
