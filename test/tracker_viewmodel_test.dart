import 'package:flutter_test/flutter_test.dart';
import 'package:salary_planner/core/result.dart';
import 'package:salary_planner/features/tracker/model/savings_tracker.dart';
import 'package:salary_planner/features/tracker/repository/tracker_repository.dart';
import 'package:salary_planner/features/tracker/viewmodel/tracker_viewmodel.dart';

class _FakeTrackerRepository implements TrackerRepository {
  SavingsTracker stored = SavingsTracker.initial(monthlyTargetPaise: 600000);

  @override
  Future<Result<SavingsTracker>> getTracker() async => Success(stored);

  @override
  Future<Result<void>> saveTracker(SavingsTracker tracker) async {
    stored = tracker;
    return const Success(null);
  }
}

void main() {
  test('auto-calculates running totals and flags missed months', () async {
    final repo = _FakeTrackerRepository();
    final vm = TrackerViewModel(repo);
    await vm.load();

    vm.updateActualForMonth(0, '6000');
    vm.updateActualForMonth(1, '4000'); // Missed target of 6000
    vm.updateActualForMonth(2, '6000');

    final tracker = vm.tracker!;
    expect(tracker.entries[0].isMissed, isFalse);
    expect(tracker.entries[1].isMissed, isTrue);
    expect(tracker.runningTotalsPaise[0], 600000);
    expect(tracker.runningTotalsPaise[1], 1000000);
    expect(tracker.runningTotalsPaise[2], 1600000);
    expect(tracker.totalSavedPaise, 1600000);
  });
}
