import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import 'worksheet_dto.dart';

abstract class WorksheetDataSource {
  Future<MonthlyWorksheetDto?> fetchWorksheet(String monthKey);
  Future<void> saveWorksheet(MonthlyWorksheetDto dto);
}

class LocalWorksheetDataSource implements WorksheetDataSource {
  LocalWorksheetDataSource(this._dbProvider);

  final AppDatabase _dbProvider;

  @override
  Future<MonthlyWorksheetDto?> fetchWorksheet(String monthKey) async {
    final db = await _dbProvider.database;
    final rows = await db.query(
      'worksheets',
      where: 'month_key = ?',
      whereArgs: [monthKey],
      limit: 1,
    );
    if (rows.isEmpty) return null;

    final billRows = await db.query(
      'bills',
      where: 'month_key = ?',
      whereArgs: [monthKey],
      orderBy: 'id ASC',
    );
    final bills = billRows.map(UpcomingBillDto.fromMap).toList();
    return MonthlyWorksheetDto.fromMap(rows.first, bills);
  }

  @override
  Future<void> saveWorksheet(MonthlyWorksheetDto dto) async {
    final db = await _dbProvider.database;
    await db.transaction((txn) async {
      await txn.insert(
        'worksheets',
        dto.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await txn.delete(
        'bills',
        where: 'month_key = ?',
        whereArgs: [dto.monthKey],
      );
      for (final bill in dto.bills) {
        await txn.insert('bills', bill.toMap());
      }
    });
  }
}

/// Stub for future REST/GraphQL API integration.
class RemoteWorksheetDataSource implements WorksheetDataSource {
  @override
  Future<MonthlyWorksheetDto?> fetchWorksheet(String monthKey) {
    throw UnimplementedError('RemoteWorksheetDataSource.fetchWorksheet not implemented');
  }

  @override
  Future<void> saveWorksheet(MonthlyWorksheetDto dto) {
    throw UnimplementedError('RemoteWorksheetDataSource.saveWorksheet not implemented');
  }
}
