import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/design_tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/section_header.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/disclaimer_card.dart';
import '../model/monthly_worksheet.dart';
import '../viewmodel/worksheet_viewmodel.dart';

class WorksheetReviewSection extends StatefulWidget {
  const WorksheetReviewSection({
    super.key,
    required this.worksheet,
    required this.vm,
  });

  final MonthlyWorksheet worksheet;
  final WorksheetViewModel vm;

  @override
  State<WorksheetReviewSection> createState() => _WorksheetReviewSectionState();
}

class _WorksheetReviewSectionState extends State<WorksheetReviewSection> {
  late final TextEditingController _habitController;

  @override
  void initState() {
    super.initState();
    _habitController =
        TextEditingController(text: widget.worksheet.spendingHabitNote);
  }

  @override
  void didUpdateWidget(covariant WorksheetReviewSection oldWidget) {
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
                decoration: InputDecoration(labelText: l10n.spendingHabitLabel),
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
