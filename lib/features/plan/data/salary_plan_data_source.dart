import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import 'salary_plan_dto.dart';

abstract class SalaryPlanDataSource {
  Future<SalaryPlanDto?> fetchPlan();
  Future<void> savePlan(SalaryPlanDto dto);
}

class LocalSalaryPlanDataSource implements SalaryPlanDataSource {
  LocalSalaryPlanDataSource(this._dbProvider);

  final AppDatabase _dbProvider;

  @override
  Future<SalaryPlanDto?> fetchPlan() async {
    final db = await _dbProvider.database;
    final rows = await db.query('salary_plans', where: 'id = 1', limit: 1);
    if (rows.isEmpty) return null;
    return SalaryPlanDto.fromMap(rows.first);
  }

  @override
  Future<void> savePlan(SalaryPlanDto dto) async {
    final db = await _dbProvider.database;
    await db.insert(
      'salary_plans',
      dto.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}

/// Stub for future REST/GraphQL API integration.
class RemoteSalaryPlanDataSource implements SalaryPlanDataSource {
  @override
  Future<SalaryPlanDto?> fetchPlan() {
    throw UnimplementedError('RemoteSalaryPlanDataSource.fetchPlan not implemented');
  }

  @override
  Future<void> savePlan(SalaryPlanDto dto) {
    throw UnimplementedError('RemoteSalaryPlanDataSource.savePlan not implemented');
  }
}
