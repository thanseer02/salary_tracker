import '../../../core/result.dart';
import '../data/salary_plan_data_source.dart';
import '../data/salary_plan_dto.dart';
import '../model/salary_plan.dart';

abstract class SalaryPlanRepository {
  Future<Result<SalaryPlan>> getPlan();
  Future<Result<void>> savePlan(SalaryPlan plan);
}

class SalaryPlanRepositoryImpl implements SalaryPlanRepository {
  SalaryPlanRepositoryImpl(this._dataSource);

  final SalaryPlanDataSource _dataSource;

  @override
  Future<Result<SalaryPlan>> getPlan() async {
    try {
      final dto = await _dataSource.fetchPlan();
      if (dto == null) {
        final initial = SalaryPlan.initial();
        await _dataSource.savePlan(SalaryPlanDto.fromEntity(initial));
        return Success(initial);
      }
      return Success(dto.toEntity());
    } catch (e) {
      return Failure(AppFailure('Failed to load salary plan', cause: e));
    }
  }

  @override
  Future<Result<void>> savePlan(SalaryPlan plan) async {
    try {
      await _dataSource.savePlan(SalaryPlanDto.fromEntity(plan));
      return const Success(null);
    } catch (e) {
      return Failure(AppFailure('Failed to save salary plan', cause: e));
    }
  }
}
