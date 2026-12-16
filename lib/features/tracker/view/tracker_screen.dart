import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/design_tokens.dart';
import '../../../core/currency_formatter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/animated_progress_ring.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/money_text.dart';
import '../../../l10n/app_localizations.dart';
import '../../../utils/brand_colors.dart';
import '../../../utils/styles.dart';
import '../../../widgets/disclaimer_card.dart';
import '../../../widgets/state_view.dart';
import '../model/savings_tracker.dart';
import '../viewmodel/tracker_viewmodel.dart';

class TrackerScreen extends StatefulWidget {
  const TrackerScreen({super.key});

  @override
  State<TrackerScreen> createState() => _TrackerScreenState();
}

class _TrackerScreenState extends State<TrackerScreen> {
  final _goalController = TextEditingController();
  final _targetController = TextEditingController();
  bool _synced = false;

  @override
  void dispose() {
    _goalController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final brand = context.brand;
    final tokens = context.tokens;
    final vm = context.watch<TrackerViewModel>();
    final tracker = vm.tracker;

    if (tracker != null && !_synced) {
      _goalController.text = tracker.goalName;
      _targetController.text =
          CurrencyFormatter.formatPaiseForInput(tracker.monthlyTargetPaise);
      _synced = true;
    }

    return StateView(
      isLoading: vm.isLoading,
      errorMessage: tracker == null ? vm.errorMessage : null,
      isEmpty: tracker == null && !vm.isLoading && vm.errorMessage == null,
      onRetry: vm.load,
      child: tracker == null
          ? const SizedBox.shrink()
          : SingleChildScrollView(
              padding: EdgeInsets.all(AppSpacing.lg.spMin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: _goalController,
                          decoration: InputDecoration(
                            labelText: l10n.goalNameLabel,
                            prefixIcon: const Icon(Icons.flag_outlined),
                          ),
                          onChanged: vm.updateGoalName,
                        ),
                        SizedBox(height: AppSpacing.md.spMin),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<int>(
                                initialValue: tracker.startMonth,
                                decoration: InputDecoration(
                                  labelText: l10n.startMonthLabel,
                                ),
                                items: List.generate(12, (i) {
                                  final month = i + 1;
                                  final label = DateFormat('MMMM').format(
                                    DateTime(tracker.startYear, month),
                                  );
                                  return DropdownMenuItem(
                                    value: month,
                                    child: Text(label),
                                  );
                                }),
                                onChanged: (m) {
                                  if (m != null) {
                                    vm.updateStartMonth(m, tracker.startYear);
                                  }
                                },
                              ),
                            ),
                            SizedBox(width: AppSpacing.md.spMin),
                            Expanded(
                              child: TextField(
                                controller: _targetController,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: l10n.monthlyTargetLabel,
                                  prefixText: '${CurrencyFormatter.symbol} ',
                                ),
                                onChanged: vm.updateMonthlyTargetFromInput,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: AppSpacing.lg.spMin),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            AnimatedProgressRing(
                              progress: tracker.progressRatio,
                              size: 72,
                            ),
                            SizedBox(width: AppSpacing.lg.spMin),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.annualTargetProgress,
                                    style: tsS16W600.copyWith(
                                      color: brand.onSurface,
                                    ),
                                  ),
                                  SizedBox(height: AppSpacing.xs.spMin),
                                  MoneyText(
                                    paise: tracker.totalSavedPaise,
                                    style: tsS18W700.copyWith(
                                      color: brand.primary,
                                    ),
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
                                    style: tsS12W400.copyWith(
                                      color: brand.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: AppSpacing.md.spMin),
                        Container(
                          padding: EdgeInsets.all(AppSpacing.sm.spMin),
                          decoration: BoxDecoration(
                            color: tokens.surfaceSubtle,
                            borderRadius: BorderRadius.circular(
                              AppRadius.sm.spMin,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.lightbulb_outline,
                                size: 16.spMin,
                                color: tokens.warning,
                              ),
                              SizedBox(width: AppSpacing.sm.spMin),
                              Expanded(
                                child: Text(
                                  l10n.missedMonthGuidance,
                                  style: tsS12W400.copyWith(
                                    color: brand.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: AppSpacing.lg.spMin),
                  ...List.generate(tracker.entries.length, (index) {
                    final entry = tracker.entries[index];
                    final runningTotal = tracker.runningTotalsPaise[index];
                    return Padding(
                      padding: EdgeInsets.only(bottom: AppSpacing.sm.spMin),
                      child: _TrackerMonthCard(
                        entry: entry,
                        runningTotalPaise: runningTotal,
                        onActualChanged: (v) =>
                            vm.updateActualForMonth(index, v),
                      ),
                    );
                  }),
                  SizedBox(height: AppSpacing.md.spMin),
                  FilledButton.icon(
                    onPressed: !vm.isSaving
                        ? () async {
                            final ok = await vm.save();
                            if (ok && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(l10n.trackerSaved)),
                              );
                            }
                          }
                        : null,
                    icon: const Icon(Icons.save_outlined),
                    label: Text(l10n.saveTracker),
                  ),
                  SizedBox(height: AppSpacing.lg.spMin),
                  const DisclaimerCard(),
                ],
              ),
            ),
    );
  }
}

class _TrackerMonthCard extends StatelessWidget {
  const _TrackerMonthCard({
    required this.entry,
    required this.runningTotalPaise,
    required this.onActualChanged,
  });

  final TrackerMonthEntry entry;
  final int runningTotalPaise;
  final ValueChanged<String> onActualChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final brand = context.brand;
    final tokens = context.tokens;
    final isMissed = entry.isMissed;

    return Card(
      color: isMissed ? tokens.warning.withValues(alpha: 0.06) : null,
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.md.spMin),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      entry.monthLabel,
                      style: tsS14W600.copyWith(color: brand.onSurface),
                    ),
                    if (isMissed) ...[
                      SizedBox(width: AppSpacing.sm.spMin),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm.spMin,
                          vertical: 2.spMin,
                        ),
                        decoration: BoxDecoration(
                          color: tokens.warning.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(999.spMin),
                        ),
                        child: Text(
                          l10n.missedBadge,
                          style: tsS12W600.copyWith(color: tokens.warning),
                        ),
                      ),
                    ],
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    MoneyText(
                      paise: runningTotalPaise,
                      style: tsS14W600.copyWith(color: brand.primary),
                    ),
                    Text(
                      '${l10n.colTarget}: ${CurrencyFormatter.formatPaise(entry.targetPaise)}',
                      style: tsS12W400.copyWith(color: brand.onSurfaceVariant),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: AppSpacing.sm.spMin),
            TextFormField(
              key: ValueKey('actual_${entry.monthIndex}_${entry.monthLabel}'),
              initialValue:
                  CurrencyFormatter.formatPaiseForInput(entry.actualPaise),
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.colActual,
                prefixText: '${CurrencyFormatter.symbol} ',
                isDense: true,
              ),
              onChanged: onActualChanged,
            ),
          ],
        ),
      ),
    );
  }
}
