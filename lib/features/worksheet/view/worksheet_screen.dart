import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/design_tokens.dart';
import '../../../core/currency_formatter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/money_input.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/section_header.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/disclaimer_card.dart';
import '../../../widgets/state_view.dart';
import '../model/monthly_worksheet.dart';
import '../viewmodel/worksheet_viewmodel.dart';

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
                AppSpacing.xs.spMin,
                AppSpacing.md.spMin,
                AppSpacing.navBarClearance.spMin,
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
                        _WorksheetTab.summary => _SummarySection(
                            worksheet: ws,
                            vm: vm,
                          ),
                        _WorksheetTab.bills => _BillsSection(
                            worksheet: ws,
                            vm: vm,
                          ),
                        _WorksheetTab.review => _ReviewSection(
                            worksheet: ws,
                            vm: vm,
                          ),
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _SummarySection extends StatelessWidget {
  const _SummarySection({
    required this.worksheet,
    required this.vm,
  });

  final MonthlyWorksheet worksheet;
  final WorksheetViewModel vm;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = context.tokens;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _BalanceHeroCard(worksheet: worksheet),
        SizedBox(height: AppSpacing.md.spMin),
        AppCard(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.xxs.spMin),
          child: Column(
            children: [
              _AllocationRow(
                label: l10n.monthlyTakeHomeLabel,
                paise: worksheet.takeHomePaise,
                dotColor: context.colors.primary,
                onTap: () => _editAmount(
                  context,
                  label: l10n.monthlyTakeHomeLabel,
                  currentPaise: worksheet.takeHomePaise,
                  onSave: (v) async {
                    vm.updateTakeHome(v);
                    await vm.save();
                  },
                ),
              ),
              const Divider(),
              _AllocationRow(
                label: l10n.essentialsBillsDebtLabel,
                paise: worksheet.essentialsPaise,
                dotColor: tokens.essentials,
                onTap: () => _editAmount(
                  context,
                  label: l10n.essentialsBillsDebtLabel,
                  currentPaise: worksheet.essentialsPaise,
                  onSave: (v) async {
                    vm.updateEssentials(v);
                    await vm.save();
                  },
                ),
              ),
              const Divider(),
              _AllocationRow(
                label: l10n.plannedSavingsLabel,
                paise: worksheet.plannedSavingsPaise,
                dotColor: tokens.savings,
                onTap: () => _editAmount(
                  context,
                  label: l10n.plannedSavingsLabel,
                  currentPaise: worksheet.plannedSavingsPaise,
                  onSave: (v) async {
                    vm.updatePlannedSavings(v);
                    await vm.save();
                  },
                ),
              ),
              const Divider(),
              _AllocationRow(
                label: l10n.flexibleSpendingLabel,
                paise: worksheet.flexiblePaise,
                dotColor: tokens.flexible,
                onTap: () => _editAmount(
                  context,
                  label: l10n.flexibleSpendingLabel,
                  currentPaise: worksheet.flexiblePaise,
                  onSave: (v) async {
                    vm.updateFlexible(v);
                    await vm.save();
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _editAmount(
    BuildContext context, {
    required String label,
    required int currentPaise,
    required Future<void> Function(String) onSave,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(
      text: currentPaise > 0
          ? CurrencyFormatter.formatPaise(currentPaise, showSymbol: false)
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
              Text(label, style: ctx.text.titleLarge),
              SizedBox(height: AppSpacing.md.spMin),
              MoneyInput(
                controller: controller,
                label: label,
                autofocus: true,
              ),
              SizedBox(height: AppSpacing.md.spMin),
              PrimaryButton(
                label: l10n.save,
                onPressed: () async {
                  await onSave(controller.text);
                  if (ctx.mounted) Navigator.of(ctx).pop();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.worksheetSaved)),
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

class _BalanceHeroCard extends StatelessWidget {
  const _BalanceHeroCard({required this.worksheet});

  final MonthlyWorksheet worksheet;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = context.tokens;
    final text = context.text;

    final balanced = worksheet.isBalanced;
    final over = worksheet.isOverBudget;
    final accent =
        balanced ? tokens.success : (over ? tokens.error : tokens.warning);
    final accentBg =
        balanced ? tokens.successBg : (over ? tokens.errorBg : tokens.warningBg);

    final total = worksheet.takeHomePaise.clamp(1, 1 << 62);
    final essFlex = (worksheet.essentialsPaise * 100 ~/ total).clamp(1, 100);
    final savFlex =
        (worksheet.plannedSavingsPaise * 100 ~/ total).clamp(1, 100);
    final flxFlex = (worksheet.flexiblePaise * 100 ~/ total).clamp(1, 100);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.worksheetLeftToAssign.toUpperCase(), style: text.labelMedium),
          SizedBox(height: AppSpacing.xxs.spMin),
          Row(
            children: [
              Expanded(
                child: MoneyText(
                  paise: worksheet.balancePaise.abs(),
                  style: text.displaySmall,
                ),
              ),
              AnimatedContainer(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : AppDurations.fast,
                width: 36.spMin,
                height: 36.spMin,
                decoration: BoxDecoration(
                  color: accentBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  balanced ? Icons.check_rounded : Icons.priority_high_rounded,
                  color: accent,
                  size: 20.spMin,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.xxs.spMin),
          Text(
            balanced
                ? l10n.everyRupeeHasPurpose
                : (over
                    ? l10n.overBudgetAmount(
                        CurrencyFormatter.formatPaise(
                          worksheet.balancePaise.abs(),
                        ),
                      )
                    : l10n.remainingAmount(
                        CurrencyFormatter.formatPaise(worksheet.balancePaise),
                      )),
            style: text.bodySmall?.copyWith(color: accent),
          ),
          SizedBox(height: AppSpacing.md.spMin),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill.spMin),
            child: SizedBox(
              height: 8.spMin,
              child: Row(
                children: [
                  Expanded(
                    flex: essFlex,
                    child: Container(color: tokens.essentials),
                  ),
                  Expanded(
                    flex: savFlex,
                    child: Container(color: tokens.savings),
                  ),
                  Expanded(
                    flex: flxFlex,
                    child: Container(color: tokens.flexible),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AllocationRow extends StatelessWidget {
  const _AllocationRow({
    required this.label,
    required this.paise,
    required this.dotColor,
    required this.onTap,
  });

  final String label;
  final int paise;
  final Color dotColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final tokens = context.tokens;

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
        child: Row(
          children: [
            Container(
              width: 10.spMin,
              height: 10.spMin,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            SizedBox(width: AppSpacing.sm.spMin),
            Expanded(
              child: Text(label, style: text.bodyMedium),
            ),
            MoneyText(paise: paise, style: text.titleSmall),
            SizedBox(width: AppSpacing.xxs.spMin),
            Icon(
              Icons.chevron_right_rounded,
              size: 18.spMin,
              color: tokens.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class _BillsSection extends StatelessWidget {
  const _BillsSection({
    required this.worksheet,
    required this.vm,
  });

  final MonthlyWorksheet worksheet;
  final WorksheetViewModel vm;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = context.tokens;
    final text = context.text;

    final paidTotal = worksheet.bills
        .where((b) => b.isPaid)
        .fold<int>(0, (sum, b) => sum + b.amountPaise);
    final pendingTotal = worksheet.bills
        .where((b) => !b.isPaid)
        .fold<int>(0, (sum, b) => sum + b.amountPaise);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (worksheet.bills.isNotEmpty) ...[
          Text(
            l10n.worksheetBillsSummary(
              CurrencyFormatter.formatPaise(paidTotal),
              CurrencyFormatter.formatPaise(pendingTotal),
            ),
            style: text.bodySmall,
          ),
          SizedBox(height: AppSpacing.xs.spMin),
        ],
        PrimaryButton(
          label: l10n.addBill,
          icon: Icons.add_rounded,
          onPressed: () => _showBillSheet(context, vm),
        ),
        SizedBox(height: AppSpacing.md.spMin),
        if (worksheet.bills.isEmpty)
          AppCard(
            child: EmptyState(
              icon: Icons.receipt_long_outlined,
              title: l10n.noBillsYet,
            ),
          )
        else
          AppCard(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.xxs.spMin),
            child: Column(
              children: [
                for (var i = 0; i < worksheet.bills.length; i++) ...[
                  Dismissible(
                    key: ValueKey('bill_${worksheet.bills[i].name}_$i'),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: EdgeInsets.only(right: AppSpacing.md.spMin),
                      color: tokens.errorBg,
                      child: Icon(
                        Icons.delete_outline_rounded,
                        color: tokens.error,
                      ),
                    ),
                    onDismissed: (_) async {
                      final removed = worksheet.bills[i];
                      HapticFeedback.lightImpact();
                      vm.deleteBill(i);
                      await vm.save();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.billDeleted),
                            action: SnackBarAction(
                              label: l10n.undo,
                              onPressed: () async {
                                vm.addBill(
                                  name: removed.name,
                                  amountPaise: removed.amountPaise,
                                  dueDate: removed.dueDate,
                                );
                                await vm.save();
                              },
                            ),
                          ),
                        );
                      }
                    },
                    child: ListTile(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs.spMin,
                      ),
                      leading: Checkbox(
                        value: worksheet.bills[i].isPaid,
                        onChanged: (_) async {
                          HapticFeedback.selectionClick();
                          vm.toggleBillPaid(i);
                          await vm.save();
                        },
                      ),
                      title: Text(
                        worksheet.bills[i].name,
                        style: text.titleSmall?.copyWith(
                          decoration: worksheet.bills[i].isPaid
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      subtitle: Text(
                        worksheet.bills[i].dueDate,
                        style: text.bodySmall,
                      ),
                      trailing: MoneyText(
                        paise: worksheet.bills[i].amountPaise,
                        style: text.titleSmall,
                      ),
                      onTap: () => _showBillSheet(
                        context,
                        vm,
                        existing: worksheet.bills[i],
                        index: i,
                      ),
                    ),
                  ),
                  if (i < worksheet.bills.length - 1) const Divider(),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _showBillSheet(
    BuildContext context,
    WorksheetViewModel vm, {
    UpcomingBill? existing,
    int? index,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final nameController = TextEditingController(text: existing?.name ?? '');
    final amountController = TextEditingController(
      text: existing != null
          ? CurrencyFormatter.formatPaise(
              existing.amountPaise,
              showSymbol: false,
            )
          : '',
    );
    final dueController = TextEditingController(text: existing?.dueDate ?? '');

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
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  existing == null ? l10n.addBill : l10n.editBill,
                  style: ctx.text.titleLarge,
                ),
                SizedBox(height: AppSpacing.md.spMin),
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(labelText: l10n.billNameLabel),
                ),
                SizedBox(height: AppSpacing.sm.spMin),
                MoneyInput(
                  controller: amountController,
                  label: l10n.billAmountLabel,
                ),
                SizedBox(height: AppSpacing.sm.spMin),
                TextField(
                  controller: dueController,
                  decoration: InputDecoration(labelText: l10n.billDueDateLabel),
                ),
                SizedBox(height: AppSpacing.md.spMin),
                PrimaryButton(
                  label: l10n.save,
                  onPressed: () async {
                    final name = nameController.text.trim();
                    final amount = CurrencyFormatter.tryParseRupeesToPaise(
                      amountController.text,
                    );
                    if (name.isEmpty || amount == null) return;
                    if (existing != null && index != null) {
                      vm.updateBill(
                        index,
                        existing.copyWith(
                          name: name,
                          amountPaise: amount,
                          dueDate: dueController.text.trim(),
                        ),
                      );
                    } else {
                      vm.addBill(
                        name: name,
                        amountPaise: amount,
                        dueDate: dueController.text.trim(),
                      );
                    }
                    await vm.save();
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
    nameController.dispose();
    amountController.dispose();
    dueController.dispose();
  }
}

class _ReviewSection extends StatefulWidget {
  const _ReviewSection({
    required this.worksheet,
    required this.vm,
  });

  final MonthlyWorksheet worksheet;
  final WorksheetViewModel vm;

  @override
  State<_ReviewSection> createState() => _ReviewSectionState();
}

class _ReviewSectionState extends State<_ReviewSection> {
  late final TextEditingController _habitController;

  @override
  void initState() {
    super.initState();
    _habitController =
        TextEditingController(text: widget.worksheet.spendingHabitNote);
  }

  @override
  void didUpdateWidget(covariant _ReviewSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.worksheet.monthKey != widget.worksheet.monthKey) {
      _habitController.text = widget.worksheet.spendingHabitNote;
    }
  }

  @override
  void dispose() {
    _habitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ws = widget.worksheet;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l10n.weeklyChecklistTitle),
        AppCard(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.xxs.spMin),
          child: Column(
            children: [
              CheckboxListTile(
                title: Text(l10n.checkTransactionsItem),
                value: ws.checkTransactions,
                onChanged: (v) async {
                  HapticFeedback.selectionClick();
                  widget.vm.toggleChecklist(checkTransactions: v);
                  await widget.vm.save();
                },
              ),
              const Divider(),
              CheckboxListTile(
                title: Text(l10n.updateSavingsItem),
                value: ws.updateSavings,
                onChanged: (v) async {
                  HapticFeedback.selectionClick();
                  widget.vm.toggleChecklist(updateSavings: v);
                  await widget.vm.save();
                },
              ),
              const Divider(),
              CheckboxListTile(
                title: Text(l10n.noteUpcomingBillsItem),
                value: ws.noteUpcomingBills,
                onChanged: (v) async {
                  HapticFeedback.selectionClick();
                  widget.vm.toggleChecklist(noteUpcomingBills: v);
                  await widget.vm.save();
                },
              ),
            ],
          ),
        ),
        SizedBox(height: AppSpacing.md.spMin),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _habitController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: l10n.spendingHabitLabel,
                ),
                onChanged: widget.vm.updateSpendingHabit,
              ),
              SizedBox(height: AppSpacing.sm.spMin),
              PrimaryButton(
                label: l10n.saveWorksheet,
                onPressed: () async {
                  final ok = await widget.vm.save();
                  if (ok && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.worksheetSaved)),
                    );
                  }
                },
              ),
            ],
          ),
        ),
        SizedBox(height: AppSpacing.md.spMin),
        const DisclaimerCard(),
      ],
    );
  }
}
