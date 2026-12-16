import '../../../core/result.dart';
import '../data/tracker_data_source.dart';
import '../data/tracker_dto.dart';
import '../model/savings_tracker.dart';

abstract class TrackerRepository {
  Future<Result<SavingsTracker>> getTracker();
  Future<Result<void>> saveTracker(SavingsTracker tracker);
}

class TrackerRepositoryImpl implements TrackerRepository {
  TrackerRepositoryImpl(this._dataSource);

  final TrackerDataSource _dataSource;

  @override
  Future<Result<SavingsTracker>> getTracker() async {
    try {
      final dto = await _dataSource.fetchTracker();
      if (dto == null) {
        final initial = SavingsTracker.initial();
        await _dataSource.saveTracker(SavingsTrackerDto.fromEntity(initial));
        return Success(initial);
      }
      return Success(dto.toEntity());
    } catch (e) {
      return Failure(AppFailure('Failed to load 12-month tracker', cause: e));
    }
  }

  @override
  Future<Result<void>> saveTracker(SavingsTracker tracker) async {
    try {
      await _dataSource.saveTracker(SavingsTrackerDto.fromEntity(tracker));
      return const Success(null);
    } catch (e) {
      return Failure(AppFailure('Failed to save 12-month tracker', cause: e));
    }
  }
}
