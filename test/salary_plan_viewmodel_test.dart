import 'package:flutter_test/flutter_test.dart';
import 'package:salary_planner/core/result.dart';
import 'package:salary_planner/features/plan/model/salary_plan.dart';
import 'package:salary_planner/features/plan/repository/salary_plan_repository.dart';
import 'package:salary_planner/features/plan/viewmodel/salary_plan_viewmodel.dart';

class _FakePlanRepository implements SalaryPlanRepository {
  SalaryPlan stored = SalaryPlan.initial();

  @override
  Future<Result<SalaryPlan>> getPlan() async => Success(stored);

  @override
  Future<Result<void>> savePlan(SalaryPlan plan) async {
    stored = plan;
    return const Success(null);
  }
}

void main() {
  test('computes 52/24/24 split, annual savings, and daily flexible budget', () async {
    final repo = _FakePlanRepository();
    final vm = SalaryPlanViewModel(
      repo,
      nowProvider: () => DateTime(2026, 12, 16), // Dec has 31 days
    );

    await vm.load();
    vm.updateTakeHomeFromInput('25000');

    final plan = vm.plan!;
    expect(plan.essentialsPaise, 1300000); // ₹13,000
    expect(plan.effectiveSavingsPaise, 600000); // ₹6,000
    expect(plan.flexiblePaise, 600000); // ₹6,000
    expect(plan.annualSavingsPaise, 7200000); // ₹72,000
    expect(vm.daysInCurrentMonth, 31);
    expect(vm.dailyFlexiblePaise, 600000 ~/ 31);
  });

  test('validates that percentages must total 100%', () async {
    final repo = _FakePlanRepository();
    final vm = SalaryPlanViewModel(repo);
    await vm.load();

    vm.updatePercentages(essentials: 60);
    expect(vm.plan!.isValidSplit, isFalse);
    expect(await vm.save(), isFalse);

    vm.updatePercentages(savings: 20, flexible: 20);
    expect(vm.plan!.isValidSplit, isTrue);
    expect(await vm.save(), isTrue);
  });
}
