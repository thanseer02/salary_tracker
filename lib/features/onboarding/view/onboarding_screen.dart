import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants.dart';
import '../../../core/constants/design_tokens.dart';
import '../../../core/currency_formatter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../plan/viewmodel/salary_plan_viewmodel.dart';
import '../../tracker/viewmodel/tracker_viewmodel.dart';
import '../widgets/onboarding_steps.dart';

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
      if (goalName.isNotEmpty) trackerVm.updateGoalName(goalName);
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
                      0 => OnboardingIncomeStep(
                          controller: _incomeController,
                          onChanged: (_) => setState(() {}),
                        ),
                      1 => OnboardingSplitStep(
                          essentialsPaise: _essentialsPaise,
                          savingsPaise: _savingsPaise,
                          flexiblePaise: _flexiblePaise,
                        ),
                      _ => OnboardingGoalStep(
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
