import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/design_tokens.dart';
import '../../../core/currency_formatter.dart';
import '../../../core/widgets/app_card.dart';
import '../../../l10n/app_localizations.dart';
import '../../../utils/brand_colors.dart';
import '../../../utils/styles.dart';
import '../../plan/viewmodel/salary_plan_viewmodel.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onComplete});

  final VoidCallback onComplete;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _incomeController = TextEditingController(text: '25000');

  @override
  void dispose() {
    _incomeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final brand = context.brand;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.lg.spMin),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.onboardingStep,
                        style: tsS12W600.copyWith(color: brand.primary),
                      ),
                      Text(
                        l10n.onboardingTime,
                        style: tsS12W400.copyWith(color: brand.onSurfaceVariant),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.xl.spMin),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.onboardingTitle,
                          style: tsS22W700.copyWith(color: brand.onSurface),
                        ),
                        SizedBox(height: AppSpacing.sm.spMin),
                        Text(
                          l10n.onboardingSubtitle,
                          style: tsS14W400.copyWith(
                            color: brand.onSurfaceVariant,
                          ),
                        ),
                        SizedBox(height: AppSpacing.lg.spMin),
                        TextField(
                          controller: _incomeController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: l10n.monthlyTakeHomeLabel,
                            prefixText: '${CurrencyFormatter.symbol} ',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              FilledButton(
                onPressed: () async {
                  final vm = context.read<SalaryPlanViewModel>();
                  vm.updateTakeHomeFromInput(_incomeController.text);
                  await vm.save();
                  widget.onComplete();
                },
                child: Text(l10n.onboardingContinue),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
