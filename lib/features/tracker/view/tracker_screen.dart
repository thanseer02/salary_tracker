import 'package:material_ui/material_ui.dart';
import '../../../l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/currency_formatter.dart';
import '../../../core/widgets/animated_progress_ring.dart';
import '../../../utils/brand_colors.dart';
import '../../../utils/styles.dart';
import '../../../widgets/disclaimer_card.dart';
import '../../../widgets/state_view.dart';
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
              padding: EdgeInsets.all(16.spMin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _goalController,
                    decoration: InputDecoration(labelText: l10n.goalNameLabel),
                    onChanged: vm.updateGoalName,
                  ),
                  SizedBox(height: 12.spMin),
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
                            final label = DateFormat('MMMM')
                                .format(DateTime(tracker.startYear, month));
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
                      SizedBox(width: 12.spMin),
                      Expanded(
                        child: TextField(
                          controller: _targetController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: l10n.monthlyTargetLabel,
                            prefixText: '₹ ',
                          ),
                          onChanged: vm.updateMonthlyTargetFromInput,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16.spMin),
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(16.spMin),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              AnimatedProgressRing(
                                progress: tracker.progressRatio,
                              ),
                              SizedBox(width: 16.spMin),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.annualTargetProgress,
                                      style: tsS14W600.copyWith(
                                        color: brand.onSurface,
                                      ),
                                    ),
                                    SizedBox(height: 4.spMin),
                                    Text(
                                      l10n.savedOfTarget(
                                        CurrencyFormatter.formatPaise(
                                          tracker.totalSavedPaise,
                                        ),
                                        CurrencyFormatter.formatPaise(
                                          tracker.annualTargetPaise,
                                        ),
                                      ),
                                      style: tsS12W600.copyWith(
                                        color: brand.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 10.spMin),
                          Text(
                            l10n.missedMonthGuidance,
                            style: tsS12W400.copyWith(
                              color: brand.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 16.spMin),
                  _TrackerTable(
                    entries: tracker.entries,
                    runningTotals: tracker.runningTotalsPaise,
                    onActualChanged: vm.updateActualForMonth,
                  ),
                  SizedBox(height: 16.spMin),
                  FilledButton(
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
                    child: Text(l10n.saveTracker),
                  ),
                  SizedBox(height: 16.spMin),
                  const DisclaimerCard(),
                ],
              ),
            ),
    );
  }
}

class _TrackerTable extends StatelessWidget {
  const _TrackerTable({
    required this.entries,
    required this.runningTotals,
    required this.onActualChanged,
  });

  final List<dynamic> entries;
  final List<int> runningTotals;
  final void Function(int index, String value) onActualChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final brand = context.brand;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(12.spMin),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(l10n.colMonth, style: tsS12W600),
                ),
                Expanded(
                  flex: 2,
                  child: Text(l10n.colTarget, style: tsS12W600),
                ),
                Expanded(
                  flex: 2,
                  child: Text(l10n.colActual, style: tsS12W600),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    l10n.colTotalSaved,
                    textAlign: TextAlign.end,
                    style: tsS12W600,
                  ),
                ),
              ],
            ),
            Divider(height: 16.spMin),
            ...List.generate(entries.length, (index) {
              final entry = entries[index];
              final isMissed = entry.isMissed as bool;
              return Container(
                padding: EdgeInsets.symmetric(vertical: 6.spMin),
                color: isMissed
                    ? brand.danger.withValues(alpha: 0.06)
                    : Colors.transparent,
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.monthLabel as String,
                            style: tsS12W600.copyWith(color: brand.onSurface),
                          ),
                          if (isMissed)
                            Text(
                              l10n.missedBadge,
                              style: tsS12W400.copyWith(color: brand.danger),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        CurrencyFormatter.formatPaise(entry.targetPaise as int),
                        style: tsS12W400.copyWith(color: brand.onSurfaceVariant),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        key: ValueKey('actual_${entry.monthIndex}_${entry.monthLabel}'),
                        initialValue: CurrencyFormatter.formatPaiseForInput(
                          entry.actualPaise as int,
                        ),
                        keyboardType: TextInputType.number,
                        style: tsS12W400,
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 8.spMin,
                            vertical: 6.spMin,
                          ),
                        ),
                        onChanged: (v) => onActualChanged(index, v),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        CurrencyFormatter.formatPaise(runningTotals[index]),
                        textAlign: TextAlign.end,
                        style: tsS12W600.copyWith(color: brand.primary),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
