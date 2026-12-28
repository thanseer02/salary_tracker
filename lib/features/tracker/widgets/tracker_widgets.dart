import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/design_tokens.dart';
import '../../../core/currency_formatter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/money_input.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../l10n/app_localizations.dart';
import '../model/savings_tracker.dart';
import '../viewmodel/tracker_viewmodel.dart';

class TrackerMonthRow extends StatelessWidget {
  const TrackerMonthRow({
    super.key,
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
    final isMet = hasLogged && !entry.isMissed;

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
            ? colors.primaryContainer.withValues(alpha: 0.28)
            : null,
        child: Row(
          children: [
            Expanded(
              flex: 5,
              child: Row(
                children: [
                  if (isMet)
                    Icon(
                      Icons.check_circle_rounded,
                      size: 16.spMin,
                      color: tokens.success,
                    )
                  else if (isMissed)
                    Icon(
                      Icons.error_outline_rounded,
                      size: 16.spMin,
                      color: tokens.warning,
                    )
                  else
                    Container(
                      width: 8.spMin,
                      height: 8.spMin,
                      margin: EdgeInsets.symmetric(horizontal: 4.spMin),
                      decoration: BoxDecoration(
                        color: isCurrent ? colors.primary : tokens.cardBorder,
                        shape: BoxShape.circle,
                      ),
                    ),
                  SizedBox(width: AppSpacing.xs.spMin),
                  Flexible(
                    child: Text(
                      entry.monthLabel,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall?.copyWith(
                        color: isCurrent ? colors.primary : colors.onSurface,
                        fontWeight:
                            isCurrent ? FontWeight.w700 : FontWeight.w600,
                      ),
                    ),
                  ),
                  if (isCurrent) ...[
                    SizedBox(width: AppSpacing.xs.spMin),
                    _StatusBadge(
                      label: l10n.currentMonthLabel,
                      color: colors.primary,
                      background: colors.primaryContainer,
                    ),
                  ] else if (isMissed) ...[
                    SizedBox(width: AppSpacing.xs.spMin),
                    _StatusBadge(
                      label: l10n.missedBadge,
                      color: tokens.warning,
                      background: tokens.warningBg,
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              flex: 3,
              child: Align(
                alignment: Alignment.centerRight,
                child: hasLogged
                    ? MoneyText(
                        paise: entry.actualPaise,
                        style: text.bodyMedium?.copyWith(
                          color: isMissed ? tokens.warning : colors.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      )
                    : Text(
                        l10n.tapToLog,
                        textAlign: TextAlign.right,
                        style: text.bodySmall?.copyWith(
                          color: isCurrent ? colors.primary : tokens.textMuted,
                        ),
                      ),
              ),
            ),
            SizedBox(width: AppSpacing.sm.spMin),
            Expanded(
              flex: 3,
              child: Align(
                alignment: Alignment.centerRight,
                child: MoneyText(
                  paise: runningTotalPaise,
                  style: text.titleSmall?.copyWith(color: colors.primary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.label,
    required this.color,
    required this.background,
  });

  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.xs.spMin,
        vertical: 2.spMin,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.pill.spMin),
      ),
      child: Text(
        label,
        style: context.text.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class GoalEditorSheet extends StatefulWidget {
  const GoalEditorSheet({
    super.key,
    required this.vm,
    required this.tracker,
  });

  final TrackerViewModel vm;
  final SavingsTracker tracker;

  @override
  State<GoalEditorSheet> createState() => _GoalEditorSheetState();
}

class _GoalEditorSheetState extends State<GoalEditorSheet> {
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
                if (name.isNotEmpty) widget.vm.updateGoalName(name);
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

Future<void> showTrackerLogSheet(
  BuildContext context,
  TrackerViewModel vm,
  TrackerMonthEntry entry,
  int index,
) async {
  final l10n = AppLocalizations.of(context)!;
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _TrackerLogSheet(vm: vm, entry: entry, index: index),
  );
  if (saved == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.trackerSaved)),
    );
  }
}

class _TrackerLogSheet extends StatefulWidget {
  const _TrackerLogSheet({
    required this.vm,
    required this.entry,
    required this.index,
  });

  final TrackerViewModel vm;
  final TrackerMonthEntry entry;
  final int index;

  @override
  State<_TrackerLogSheet> createState() => _TrackerLogSheetState();
}

class _TrackerLogSheetState extends State<_TrackerLogSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.entry.actualPaise > 0
          ? CurrencyFormatter.formatPaise(
              widget.entry.actualPaise,
              showSymbol: false,
            )
          : '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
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
            Text(
              '${l10n.logSavingsTitle} — ${widget.entry.monthLabel}',
              style: context.text.titleLarge,
            ),
            SizedBox(height: AppSpacing.xxs.spMin),
            Text(
              '${l10n.colTarget}: ${CurrencyFormatter.formatPaise(widget.entry.targetPaise)}',
              style: context.text.bodySmall,
            ),
            SizedBox(height: AppSpacing.md.spMin),
            MoneyInput(
              controller: _controller,
              label: l10n.colActual,
              autofocus: true,
            ),
            if (widget.entry.targetPaise > 0) ...[
              SizedBox(height: AppSpacing.xs.spMin),
              Align(
                alignment: Alignment.centerLeft,
                child: ActionChip(
                  avatar: Icon(
                    Icons.bolt_rounded,
                    size: 16.spMin,
                    color: context.colors.primary,
                  ),
                  label: Text(
                    l10n.trackerMatchTarget(
                      CurrencyFormatter.formatPaise(widget.entry.targetPaise),
                    ),
                  ),
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    _controller.text = CurrencyFormatter.formatPaise(
                      widget.entry.targetPaise,
                      showSymbol: false,
                    );
                  },
                ),
              ),
            ],
            SizedBox(height: AppSpacing.md.spMin),
            PrimaryButton(
              label: l10n.save,
              onPressed: () async {
                widget.vm.updateActualForMonth(widget.index, _controller.text);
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
