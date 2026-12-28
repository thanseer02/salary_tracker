import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/design_tokens.dart';
import '../../../core/currency_formatter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/money_input.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../l10n/app_localizations.dart';
import '../model/monthly_worksheet.dart';
import '../viewmodel/worksheet_viewmodel.dart';

class WorksheetBillsSection extends StatelessWidget {
  const WorksheetBillsSection({
    super.key,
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
            padding: EdgeInsets.zero,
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
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _BillEditorSheet(
        vm: vm,
        existing: existing,
        index: index,
      ),
    );
  }
}

class _BillEditorSheet extends StatefulWidget {
  const _BillEditorSheet({
    required this.vm,
    this.existing,
    this.index,
  });

  final WorksheetViewModel vm;
  final UpcomingBill? existing;
  final int? index;

  @override
  State<_BillEditorSheet> createState() => _BillEditorSheetState();
}

class _BillEditorSheetState extends State<_BillEditorSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _amountController;
  late final TextEditingController _dueController;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _amountController = TextEditingController(
      text: existing != null
          ? CurrencyFormatter.formatPaise(
              existing.amountPaise,
              showSymbol: false,
            )
          : '',
    );
    _dueController = TextEditingController(text: existing?.dueDate ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _dueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final existing = widget.existing;
    final index = widget.index;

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
              existing == null ? l10n.addBill : l10n.editBill,
              style: context.text.titleLarge,
            ),
            SizedBox(height: AppSpacing.md.spMin),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: l10n.billNameLabel),
            ),
            SizedBox(height: AppSpacing.sm.spMin),
            MoneyInput(
              controller: _amountController,
              label: l10n.billAmountLabel,
            ),
            SizedBox(height: AppSpacing.sm.spMin),
            TextField(
              controller: _dueController,
              decoration: InputDecoration(labelText: l10n.billDueDateLabel),
            ),
            SizedBox(height: AppSpacing.md.spMin),
            PrimaryButton(
              label: l10n.save,
              onPressed: () async {
                final name = _nameController.text.trim();
                final amount = CurrencyFormatter.tryParseRupeesToPaise(
                  _amountController.text,
                );
                if (name.isEmpty || amount == null) return;
                if (existing != null && index != null) {
                  widget.vm.updateBill(
                    index,
                    existing.copyWith(
                      name: name,
                      amountPaise: amount,
                      dueDate: _dueController.text.trim(),
                    ),
                  );
                } else {
                  widget.vm.addBill(
                    name: name,
                    amountPaise: amount,
                    dueDate: _dueController.text.trim(),
                  );
                }
                await widget.vm.save();
                if (context.mounted) Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}
