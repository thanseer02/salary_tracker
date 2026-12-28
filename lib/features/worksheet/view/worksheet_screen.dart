import 'package:material_ui/material_ui.dart';
import '../../../l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/currency_formatter.dart';
import '../../../core/theme/app_colors.dart';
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
              padding:
                  EdgeInsets.fromLTRB(16.spMin, 8.spMin, 16.spMin, 24.spMin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Worksheet',
                      style: tsS22W700.copyWith(color: brand.onSurface)),
                  SizedBox(height: 4.spMin),
                  Text('Give every rupee a job',
                      style: tsS12W400.copyWith(color: brand.onSurfaceVariant)),
                  SizedBox(height: 12.spMin),
                  _MonthSelector(
                    selectedMonthKey: vm.selectedMonthKey,
                    onChanged: (key) => vm.load(key),
                  ),
                  SizedBox(height: 12.spMin),
                  _BalanceHero(worksheet: ws),
                  SizedBox(height: 24.spMin),
                  LayoutBuilder(builder: (context, constraints) {
                    final cards = <Widget>[
                      _AmountCard(
                          label: l10n.monthlyTakeHomeLabel,
                          icon: Icons.account_balance_wallet_outlined,
                          color: const Color(0xFF10B981),
                          controller: _incomeController,
                          onChanged: vm.updateTakeHome),
                      _AmountCard(
                          label: l10n.essentialsBillsDebtLabel,
                          icon: Icons.home_work_outlined,
                          color: const Color(0xFF6366F1),
                          controller: _essentialsController,
                          onChanged: vm.updateEssentials)
                    ];
                    if (constraints.maxWidth < 390.spMin) {
                      return Column(children: [
                        for (final card in cards)
                          Padding(
                              padding: EdgeInsets.only(bottom: 8.spMin),
                              child: card)
                      ]);
                    }
                    return Row(children: [
                      Expanded(child: cards.first),
                      SizedBox(width: 10.spMin),
                      Expanded(child: cards.last)
                    ]);
                  }),
                  SizedBox(height: 10.spMin),
                  LayoutBuilder(builder: (context, constraints) {
                    final cards = <Widget>[
                      _AmountCard(
                          label: l10n.plannedSavingsLabel,
                          icon: Icons.savings_outlined,
                          color: const Color(0xFF10B981),
                          controller: _savingsController,
                          onChanged: vm.updatePlannedSavings),
                      _AmountCard(
                          label: l10n.flexibleSpendingLabel,
                          icon: Icons.local_cafe_outlined,
                          color: const Color(0xFFF59E0B),
                          controller: _flexibleController,
                          onChanged: vm.updateFlexible)
                    ];
                    if (constraints.maxWidth < 390.spMin) {
                      return Column(children: [
                        for (final card in cards)
                          Padding(
                              padding: EdgeInsets.only(bottom: 8.spMin),
                              child: card)
                      ]);
                    }
                    return Row(children: [
                      Expanded(child: cards.first),
                      SizedBox(width: 10.spMin),
                      Expanded(child: cards.last)
                    ]);
                  }),
                  SizedBox(height: 12.spMin),
                  _EquationStrip(worksheet: ws),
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
                                style:
                                    tsS16W600.copyWith(color: brand.onSurface),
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

class _BalanceHero extends StatelessWidget {
  const _BalanceHero({required this.worksheet});
  final MonthlyWorksheet worksheet;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final balanced = worksheet.isBalanced;
    return Card(
      child: Padding(
        padding: EdgeInsets.all(18.spMin),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('LEFT TO ASSIGN',
              style: tsS12W600.copyWith(
                  color: brand.onSurfaceVariant, letterSpacing: 1.2)),
          SizedBox(height: 4.spMin),
          Row(children: [
            Expanded(
                child: TweenAnimationBuilder<double>(
                    tween: Tween(
                        begin: 0, end: worksheet.balancePaise.abs() / 100.0),
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) => Text(
                        balanced
                            ? '₹0'
                            : '${CurrencyFormatter.symbol}${NumberFormat('#,##,##0').format(value.round())}${worksheet.isOverBudget ? ' over' : ''}',
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                                fontSize: 36.spMin,
                                fontWeight: FontWeight.w800,
                                color: brand.onSurface)))),
            Container(
                width: 34.spMin,
                height: 34.spMin,
                decoration: BoxDecoration(
                    color: brand.success.withOpacity(0.14),
                    shape: BoxShape.circle),
                child: Icon(
                    balanced ? Icons.check_rounded : Icons.pending_outlined,
                    color: brand.success,
                    size: 20.spMin))
          ]),
          SizedBox(height: 4.spMin),
          Text(
              balanced
                  ? 'Every rupee has a purpose'
                  : 'Adjust your plan to balance the month',
              style: tsS12W400.copyWith(color: brand.onSurfaceVariant)),
          SizedBox(height: 16.spMin),
          ClipRRect(
              borderRadius: BorderRadius.circular(999.spMin),
              child: SizedBox(
                  height: 9.spMin,
                  child: Row(children: [
                    Expanded(
                        flex: worksheet.takeHomePaise == 0
                            ? 1
                            : worksheet.essentialsPaise
                                .clamp(0, worksheet.takeHomePaise)
                                .toInt(),
                        child: Container(color: context.tokens.essentials)),
                    Expanded(
                        flex: worksheet.takeHomePaise == 0
                            ? 1
                            : worksheet.plannedSavingsPaise
                                .clamp(0, worksheet.takeHomePaise)
                                .toInt(),
                        child: Container(color: context.tokens.savings)),
                    Expanded(
                        flex: worksheet.takeHomePaise == 0
                            ? 1
                            : worksheet.flexiblePaise
                                .clamp(0, worksheet.takeHomePaise)
                                .toInt(),
                        child: Container(color: context.tokens.flexible))
                  ]))),
          SizedBox(height: 8.spMin),
          Text('Essentials     Savings     Flexible',
              style: tsS12W400.copyWith(color: brand.onSurfaceVariant)),
        ]),
      ),
    );
  }
}

class _AmountCard extends StatelessWidget {
  const _AmountCard(
      {required this.label,
      required this.icon,
      required this.color,
      required this.controller,
      required this.onChanged});
  final String label;
  final IconData icon;
  final Color color;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Card(
      child: Padding(
          padding: EdgeInsets.all(12.spMin),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                  width: 30.spMin,
                  height: 30.spMin,
                  decoration: BoxDecoration(
                      color: color.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(9.spMin)),
                  child: Icon(icon, color: color, size: 17.spMin)),
              SizedBox(width: 7.spMin),
              Expanded(
                  child: Text(label,
                      maxLines: 2,
                      style: tsS12W600.copyWith(
                          color: context.brand.onSurfaceVariant)))
            ]),
            SizedBox(height: 8.spMin),
            TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                style: tsS18W700.copyWith(color: context.brand.onSurface),
                decoration: const InputDecoration(
                    prefixText: '₹ ',
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    border: InputBorder.none),
                onChanged: onChanged),
          ])));
}

class _EquationStrip extends StatelessWidget {
  const _EquationStrip({required this.worksheet});
  final MonthlyWorksheet worksheet;
  @override
  Widget build(BuildContext context) {
    final muted = context.brand.onSurfaceVariant;
    Widget pill(String text) => Container(
        padding: EdgeInsets.symmetric(horizontal: 7.spMin, vertical: 6.spMin),
        decoration: BoxDecoration(
            color: context.brand.surfaceContainer,
            borderRadius: BorderRadius.circular(8.spMin)),
        child: Text(text,
            style: tsS12W600.copyWith(color: context.brand.onSurface)));
    return Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 5.spMin,
        runSpacing: 5.spMin,
        children: [
          pill('Income'),
          Text('−', style: tsS12W600.copyWith(color: muted)),
          pill('Essentials'),
          Text('−', style: tsS12W600.copyWith(color: muted)),
          pill('Savings'),
          Text('−', style: tsS12W600.copyWith(color: muted)),
          pill('Flexible'),
          Text('=', style: tsS12W600.copyWith(color: muted)),
          pill(CurrencyFormatter.formatPaise(worksheet.balancePaise))
        ]);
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
      initialValue: selectedMonthKey,
      decoration: InputDecoration(labelText: l10n.selectMonthLabel),
      items:
          keys.map((k) => DropdownMenuItem(value: k, child: Text(k))).toList(),
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }
}
