import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/currency_formatter.dart';
import '../../../utils/brand_colors.dart';
import '../../../utils/styles.dart';
import '../../../widgets/disclaimer_card.dart';
import '../../../widgets/state_view.dart';
import '../model/monthly_worksheet.dart';
import '../viewmodel/worksheet_viewmodel.dart';

class WorksheetScreen extends StatefulWidget {
  const WorksheetScreen({super.key});

  @override
  State<WorksheetScreen> createState() => _WorksheetScreenState();
}

class _WorksheetScreenState extends State<WorksheetScreen> {
  final _incomeController = TextEditingController();
  final _essentialsController = TextEditingController();
  final _savingsController = TextEditingController();
  final _flexibleController = TextEditingController();
  final _habitController = TextEditingController();
  String? _syncedMonthKey;

  @override
  void dispose() {
    _incomeController.dispose();
    _essentialsController.dispose();
    _savingsController.dispose();
    _flexibleController.dispose();
    _habitController.dispose();
    super.dispose();
  }

  void _syncControllers(MonthlyWorksheet ws) {
    if (_syncedMonthKey == ws.monthKey) return;
    _incomeController.text =
        CurrencyFormatter.formatPaiseForInput(ws.takeHomePaise);
    _essentialsController.text =
        CurrencyFormatter.formatPaiseForInput(ws.essentialsPaise);
    _savingsController.text =
        CurrencyFormatter.formatPaiseForInput(ws.plannedSavingsPaise);
    _flexibleController.text =
        CurrencyFormatter.formatPaiseForInput(ws.flexiblePaise);
    _habitController.text = ws.spendingHabitNote;
    _syncedMonthKey = ws.monthKey;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final brand = context.brand;
    final vm = context.watch<WorksheetViewModel>();
    final ws = vm.worksheet;

    if (ws != null) {
      _syncControllers(ws);
    }

    return StateView(
      isLoading: vm.isLoading,
      errorMessage: ws == null ? vm.errorMessage : null,
      isEmpty: ws == null && !vm.isLoading && vm.errorMessage == null,
      onRetry: vm.load,
      child: ws == null
          ? const SizedBox.shrink()
          : SingleChildScrollView(
              padding: EdgeInsets.all(16.spMin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _MonthSelector(
                    selectedMonthKey: vm.selectedMonthKey,
                    onChanged: (key) => vm.load(key),
                  ),
                  SizedBox(height: 12.spMin),
                  TextField(
                    controller: _incomeController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.monthlyTakeHomeLabel,
                      prefixText: '₹ ',
                    ),
                    onChanged: vm.updateTakeHome,
                  ),
                  SizedBox(height: 12.spMin),
                  TextField(
                    controller: _essentialsController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.essentialsBillsDebtLabel,
                      prefixText: '₹ ',
                    ),
                    onChanged: vm.updateEssentials,
                  ),
                  SizedBox(height: 12.spMin),
                  TextField(
                    controller: _savingsController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.plannedSavingsLabel,
                      prefixText: '₹ ',
                    ),
                    onChanged: vm.updatePlannedSavings,
                  ),
                  SizedBox(height: 12.spMin),
                  TextField(
                    controller: _flexibleController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.flexibleSpendingLabel,
                      prefixText: '₹ ',
                    ),
                    onChanged: vm.updateFlexible,
                  ),
                  SizedBox(height: 16.spMin),
                  _BalanceCheckCard(worksheet: ws),
                  SizedBox(height: 16.spMin),
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(16.spMin),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                l10n.upcomingBillsTitle,
                                style: tsS16W600.copyWith(color: brand.onSurface),
                              ),
                              TextButton.icon(
                                onPressed: () => _showBillDialog(context, vm),
                                icon: Icon(Icons.add, size: 18.spMin),
                                label: Text(l10n.addBill),
                              ),
                            ],
                          ),
                          if (ws.bills.isEmpty)
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 8.spMin),
                              child: Text(
                                l10n.noBillsYet,
                                style: tsS14W400.copyWith(
                                  color: brand.onSurfaceVariant,
                                ),
                              ),
                            )
                          else
                            ...List.generate(ws.bills.length, (index) {
                              final bill = ws.bills[index];
                              return ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: Checkbox(
                                  value: bill.isPaid,
                                  onChanged: (_) => vm.toggleBillPaid(index),
                                ),
                                title: Text(
                                  bill.name,
                                  style: tsS14W600.copyWith(
                                    color: brand.onSurface,
                                    decoration: bill.isPaid
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                                subtitle: Text(
                                  '${CurrencyFormatter.formatPaise(bill.amountPaise)} • ${bill.dueDate}',
                                  style: tsS12W400.copyWith(
                                    color: brand.onSurfaceVariant,
                                  ),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: Icon(Icons.edit, size: 18.spMin),
                                      onPressed: () => _showBillDialog(
                                        context,
                                        vm,
                                        existing: bill,
                                        index: index,
                                      ),
                                    ),
                                    IconButton(
                                      icon: Icon(
                                        Icons.delete_outline,
                                        size: 18.spMin,
                                        color: brand.danger,
                                      ),
                                      onPressed: () => vm.deleteBill(index),
                                    ),
                                  ],
                                ),
                              );
                            }),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 16.spMin),
                  TextField(
                    controller: _habitController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: l10n.spendingHabitLabel,
                    ),
                    onChanged: vm.updateSpendingHabit,
                  ),
                  SizedBox(height: 16.spMin),
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(16.spMin),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.weeklyChecklistTitle,
                            style: tsS16W600.copyWith(color: brand.onSurface),
                          ),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(l10n.checkTransactionsItem),
                            value: ws.checkTransactions,
                            onChanged: (v) =>
                                vm.toggleChecklist(checkTransactions: v),
                          ),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(l10n.updateSavingsItem),
                            value: ws.updateSavings,
                            onChanged: (v) =>
                                vm.toggleChecklist(updateSavings: v),
                          ),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(l10n.noteUpcomingBillsItem),
                            value: ws.noteUpcomingBills,
                            onChanged: (v) =>
                                vm.toggleChecklist(noteUpcomingBills: v),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 16.spMin),
                  FilledButton(
                    onPressed: !vm.isSaving
                        ? () async {
                            final ok = await vm.save();
                            if (ok && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(l10n.worksheetSaved)),
                              );
                            }
                          }
                        : null,
                    child: Text(l10n.saveWorksheet),
                  ),
                  SizedBox(height: 16.spMin),
                  const DisclaimerCard(),
                ],
              ),
            ),
    );
  }

  Future<void> _showBillDialog(
    BuildContext context,
    WorksheetViewModel vm, {
    UpcomingBill? existing,
    int? index,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final nameController = TextEditingController(text: existing?.name ?? '');
    final amountController = TextEditingController(
      text: existing != null
          ? CurrencyFormatter.formatPaiseForInput(existing.amountPaise)
          : '',
    );
    final dueController = TextEditingController(text: existing?.dueDate ?? '');

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(existing == null ? l10n.addBill : l10n.editBill),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(labelText: l10n.billNameLabel),
              ),
              SizedBox(height: 10.spMin),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.billAmountLabel,
                  prefixText: '₹ ',
                ),
              ),
              SizedBox(height: 10.spMin),
              TextField(
                controller: dueController,
                decoration: InputDecoration(labelText: l10n.billDueDateLabel),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () {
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
                Navigator.of(ctx).pop();
              },
              child: Text(l10n.save),
            ),
          ],
        );
      },
    );
  }
}

class _MonthSelector extends StatelessWidget {
  const _MonthSelector({
    required this.selectedMonthKey,
    required this.onChanged,
  });

  final String selectedMonthKey;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final keys = List.generate(12, (i) {
      final d = DateTime(now.year, now.month - 2 + i, 1);
      return DateFormat('yyyy-MM').format(d);
    });
    if (!keys.contains(selectedMonthKey)) {
      keys.insert(0, selectedMonthKey);
    }

    return DropdownButtonFormField<String>(
      value: selectedMonthKey,
      decoration: InputDecoration(labelText: l10n.selectMonthLabel),
      items: keys
          .map((k) => DropdownMenuItem(value: k, child: Text(k)))
          .toList(),
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }
}

class _BalanceCheckCard extends StatelessWidget {
  const _BalanceCheckCard({required this.worksheet});

  final MonthlyWorksheet worksheet;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final brand = context.brand;
    final balance = worksheet.balancePaise;

    final Color accentColor;
    final String statusText;
    if (worksheet.isBalanced) {
      accentColor = brand.success;
      statusText = l10n.everyRupeeHasPurpose;
    } else if (worksheet.isOverBudget) {
      accentColor = brand.danger;
      statusText = l10n.overBudgetAmount(
        CurrencyFormatter.formatPaise(balance.abs()),
      );
    } else {
      accentColor = brand.warning;
      statusText = l10n.remainingAmount(
        CurrencyFormatter.formatPaise(balance),
      );
    }

    return Container(
      padding: EdgeInsets.all(14.spMin),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12.spMin),
        border: Border.all(color: accentColor),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            l10n.balanceCheckTitle,
            style: tsS14W600.copyWith(color: brand.onSurface),
          ),
          Text(
            statusText,
            style: tsS14W600.copyWith(color: accentColor),
          ),
        ],
      ),
    );
  }
}
