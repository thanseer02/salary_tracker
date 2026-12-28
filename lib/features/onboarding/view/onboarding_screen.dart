import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants.dart';
import '../../../core/constants/design_tokens.dart';
import '../../../core/currency_formatter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/donut_split_chart.dart';
import '../../../core/widgets/money_input.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../plan/viewmodel/salary_plan_viewmodel.dart';
import '../../tracker/viewmodel/tracker_viewmodel.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onComplete});

  final VoidCallback onComplete;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _incomeController = TextEditingController(text: '25,000');
  final _goalController = TextEditingController();
  final _targetController = TextEditingController(text: '6,000');

  int _step = 0;
  bool _saving = false;

  int get _incomePaise =>
      CurrencyFormatter.tryParseRupeesToPaise(_incomeController.text) ?? 0;

  int get _essentialsPaise =>
      (_incomePaise * AppConstants.defaultEssentialsPercent) ~/ 100;
  int get _savingsPaise =>
      (_incomePaise * AppConstants.defaultSavingsPercent) ~/ 100;
  int get _flexiblePaise =>
      (_incomePaise * AppConstants.defaultFlexiblePercent) ~/ 100;

  @override
  void dispose() {
    _incomeController.dispose();
    _goalController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  void _nextStep() {
    HapticFeedback.selectionClick();
    if (_step == 0) {
      _targetController.text =
          CurrencyFormatter.formatPaiseForInput(_savingsPaise);
    }
    setState(() => _step += 1);
  }

  void _prevStep() {
    HapticFeedback.selectionClick();
    setState(() => _step -= 1);
  }

  Future<void> _finish({bool saveInputs = true}) async {
    if (_saving) return;
    setState(() => _saving = true);

    if (saveInputs) {
      final planVm = context.read<SalaryPlanViewModel>();
      final trackerVm = context.read<TrackerViewModel>();

      if (_incomePaise > 0) {
        planVm.updateTakeHomeFromInput(_incomeController.text);
        await planVm.save();
      }
      final goalName = _goalController.text.trim();
      if (goalName.isNotEmpty) {
        trackerVm.updateGoalName(goalName);
      }
      if (_targetController.text.trim().isNotEmpty) {
        trackerVm.updateMonthlyTargetFromInput(_targetController.text);
      }
      await trackerVm.save();
    }

    if (mounted) {
      setState(() => _saving = false);
      widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final tokens = context.tokens;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.md.spMin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: List.generate(3, (index) {
                      final active = index == _step;
                      return AnimatedContainer(
                        duration: disableAnimations
                            ? Duration.zero
                            : AppDurations.fast,
                        margin: EdgeInsets.only(right: AppSpacing.xs.spMin),
                        width: (active ? 24 : 8).spMin,
                        height: 8.spMin,
                        decoration: BoxDecoration(
                          color: active ? colors.primary : tokens.surfaceSubtle,
                          borderRadius:
                              BorderRadius.circular(AppRadius.pill.spMin),
                        ),
                      );
                    }),
                  ),
                  TextButton(
                    onPressed: _saving ? null : () => _finish(saveInputs: false),
                    child: Text(l10n.onboardingSkip),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.lg.spMin),
              Expanded(
                child: AnimatedSwitcher(
                  duration:
                      disableAnimations ? Duration.zero : AppDurations.normal,
                  child: KeyedSubtree(
                    key: ValueKey<int>(_step),
                    child: switch (_step) {
                      0 => _IncomeStep(
                          controller: _incomeController,
                          onChanged: (_) => setState(() {}),
                        ),
                      1 => _SplitPreviewStep(
                          essentialsPaise: _essentialsPaise,
                          savingsPaise: _savingsPaise,
                          flexiblePaise: _flexiblePaise,
                        ),
                      _ => _GoalStep(
                          goalController: _goalController,
                          targetController: _targetController,
                        ),
                    },
                  ),
                ),
              ),
              SizedBox(height: AppSpacing.md.spMin),
              Row(
                children: [
                  if (_step > 0) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _saving ? null : _prevStep,
                        child: Text(l10n.onboardingBack),
                      ),
                    ),
                    SizedBox(width: AppSpacing.sm.spMin),
                  ],
                  Expanded(
                    flex: 2,
                    child: PrimaryButton(
                      label: _step < 2
                          ? l10n.onboardingContinue
                          : l10n.onboardingStart,
                      isLoading: _saving,
                      onPressed: _step < 2
                          ? (_incomePaise > 0 ? _nextStep : null)
                          : () => _finish(saveInputs: true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IncomeStep extends StatelessWidget {
  const _IncomeStep({
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = context.text;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.onboardingStep1Title, style: text.headlineMedium),
          SizedBox(height: AppSpacing.xs.spMin),
          Text(l10n.onboardingStep1Note, style: text.bodySmall),
          SizedBox(height: AppSpacing.lg.spMin),
          AppCard(
            child: MoneyInput(
              controller: controller,
              label: l10n.monthlyTakeHomeLabel,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}

class _SplitPreviewStep extends StatelessWidget {
  const _SplitPreviewStep({
    required this.essentialsPaise,
    required this.savingsPaise,
    required this.flexiblePaise,
  });

  final int essentialsPaise;
  final int savingsPaise;
  final int flexiblePaise;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = context.text;
    final tokens = context.tokens;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.onboardingStep2Title, style: text.headlineMedium),
          SizedBox(height: AppSpacing.xs.spMin),
          Text(l10n.onboardingStep2Subtitle, style: text.bodySmall),
          SizedBox(height: AppSpacing.lg.spMin),
          AppCard(
            child: Column(
              children: [
                const DonutSplitChart(
                  essentialsPercent: AppConstants.defaultEssentialsPercent,
                  savingsPercent: AppConstants.defaultSavingsPercent,
                  flexiblePercent: AppConstants.defaultFlexiblePercent,
                  size: 168,
                ),
                SizedBox(height: AppSpacing.lg.spMin),
                _BucketRow(
                  color: tokens.essentials,
                  label: l10n.essentialsLabel,
                  percent: AppConstants.defaultEssentialsPercent,
                  paise: essentialsPaise,
                ),
                const Divider(),
                _BucketRow(
                  color: tokens.savings,
                  label: l10n.savingsLabel,
                  percent: AppConstants.defaultSavingsPercent,
                  paise: savingsPaise,
                ),
                const Divider(),
                _BucketRow(
                  color: tokens.flexible,
                  label: l10n.flexibleLabel,
                  percent: AppConstants.defaultFlexiblePercent,
                  paise: flexiblePaise,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BucketRow extends StatelessWidget {
  const _BucketRow({
    required this.color,
    required this.label,
    required this.percent,
    required this.paise,
  });

  final Color color;
  final String label;
  final int percent;
  final int paise;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.sm.spMin),
      child: Row(
        children: [
          Container(
            width: 10.spMin,
            height: 10.spMin,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          SizedBox(width: AppSpacing.xs.spMin),
          Expanded(
            child: Text(label, style: text.bodyMedium),
          ),
          Text('$percent%', style: text.labelMedium),
          SizedBox(width: AppSpacing.md.spMin),
          MoneyText(paise: paise, style: text.titleSmall),
        ],
      ),
    );
  }
}

class _GoalStep extends StatelessWidget {
  const _GoalStep({
    required this.goalController,
    required this.targetController,
  });

  final TextEditingController goalController;
  final TextEditingController targetController;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = context.text;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.onboardingStep3Title, style: text.headlineMedium),
          SizedBox(height: AppSpacing.xs.spMin),
          Text(l10n.onboardingStep3Subtitle, style: text.bodySmall),
          SizedBox(height: AppSpacing.lg.spMin),
          AppCard(
            child: Column(
              children: [
                TextField(
                  controller: goalController,
                  decoration: InputDecoration(
                    labelText: l10n.goalNameLabel,
                    hintText: l10n.onboardingGoalHint,
                  ),
                ),
                SizedBox(height: AppSpacing.md.spMin),
                MoneyInput(
                  controller: targetController,
                  label: l10n.monthlyTargetLabel,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
