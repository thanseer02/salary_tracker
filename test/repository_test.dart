import 'package:flutter_test/flutter_test.dart';
import 'package:salary_planner/features/plan/data/salary_plan_data_source.dart';
import 'package:salary_planner/features/plan/data/salary_plan_dto.dart';
import 'package:salary_planner/features/plan/model/salary_plan.dart';
import 'package:salary_planner/features/plan/repository/salary_plan_repository.dart';

class _FakePlanDataSource implements SalaryPlanDataSource {
  SalaryPlanDto? dto;
  bool shouldThrow = false;

  @override
  Future<SalaryPlanDto?> fetchPlan() async {
    if (shouldThrow) throw Exception('db error');
    return dto;
  }

  @override
  Future<void> savePlan(SalaryPlanDto dto) async {
    if (shouldThrow) throw Exception('db error');
    this.dto = dto;
  }
}

void main() {
  test('SalaryPlanRepositoryImpl seeds initial plan on first launch', () async {
    final ds = _FakePlanDataSource();
    final repo = SalaryPlanRepositoryImpl(ds);

    final result = await repo.getPlan();
    expect(result.isSuccess, isTrue);
    expect(ds.dto, isNotNull);
    expect(ds.dto!.essentialsPercent, 52);
  });

  test('SalaryPlanRepositoryImpl returns Failure when data source throws', () async {
    final ds = _FakePlanDataSource()..shouldThrow = true;
    final repo = SalaryPlanRepositoryImpl(ds);

    final result = await repo.savePlan(SalaryPlan.initial());
    expect(result.isFailure, isTrue);
  });
}
