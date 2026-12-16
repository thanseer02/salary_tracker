import '../../../core/result.dart';
import '../data/worksheet_data_source.dart';
import '../data/worksheet_dto.dart';
import '../model/monthly_worksheet.dart';

abstract class WorksheetRepository {
  Future<Result<MonthlyWorksheet>> getWorksheet(String monthKey);
  Future<Result<void>> saveWorksheet(MonthlyWorksheet worksheet);
}

class WorksheetRepositoryImpl implements WorksheetRepository {
  WorksheetRepositoryImpl(this._dataSource);

  final WorksheetDataSource _dataSource;

  @override
  Future<Result<MonthlyWorksheet>> getWorksheet(String monthKey) async {
    try {
      final dto = await _dataSource.fetchWorksheet(monthKey);
      if (dto == null) {
        final initial = MonthlyWorksheet.initial(monthKey);
        await _dataSource.saveWorksheet(MonthlyWorksheetDto.fromEntity(initial));
        return Success(initial);
      }
      return Success(dto.toEntity());
    } catch (e) {
      return Failure(AppFailure('Failed to load monthly worksheet', cause: e));
    }
  }

  @override
  Future<Result<void>> saveWorksheet(MonthlyWorksheet worksheet) async {
    try {
      await _dataSource.saveWorksheet(MonthlyWorksheetDto.fromEntity(worksheet));
      return const Success(null);
    } catch (e) {
      return Failure(AppFailure('Failed to save monthly worksheet', cause: e));
    }
  }
}
