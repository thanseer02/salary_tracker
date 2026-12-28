import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/design_tokens.dart';
import '../../../core/currency_formatter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/money_input.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../l10n/app_localizations.dart';
import '../model/monthly_worksheet.dart';
import '../viewmodel/worksheet_viewmodel.dart';

class WorksheetSummarySection extends StatelessWidget {
  const WorksheetSummarySection({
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
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _AmountEditorSheet(
        label: label,
        currentPaise: currentPaise,
        onSave: onSave,
      ),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.worksheetSaved)),
      );
    }
  }
}

class _AmountEditorSheet extends StatefulWidget {
  const _AmountEditorSheet({
    required this.label,
    required this.currentPaise,
    required this.onSave,
  });

  final String label;
  final int currentPaise;
  final Future<void> Function(String) onSave;

  @override
  State<_AmountEditorSheet> createState() => _AmountEditorSheetState();
}

class _AmountEditorSheetState extends State<_AmountEditorSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.currentPaise > 0
          ? CurrencyFormatter.formatPaise(
              widget.currentPaise,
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
            Text(widget.label, style: context.text.titleLarge),
            SizedBox(height: AppSpacing.md.spMin),
            MoneyInput(
              controller: _controller,
              label: widget.label,
              autofocus: true,
            ),
            SizedBox(height: AppSpacing.md.spMin),
            PrimaryButton(
              label: l10n.save,
              onPressed: () async {
                await widget.onSave(_controller.text);
                if (context.mounted) Navigator.of(context).pop(true);
              },
            ),
          ],
        ),
      ),
    );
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
    final savFlex = (worksheet.plannedSavingsPaise * 100 ~/ total).clamp(1, 100);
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
              decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
            ),
            SizedBox(width: AppSpacing.sm.spMin),
            Expanded(child: Text(label, style: text.bodyMedium)),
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
