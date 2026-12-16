import 'package:flutter_test/flutter_test.dart';
import 'package:salary_planner/core/result.dart';
import 'package:salary_planner/features/worksheet/model/monthly_worksheet.dart';
import 'package:salary_planner/features/worksheet/repository/worksheet_repository.dart';
import 'package:salary_planner/features/worksheet/viewmodel/worksheet_viewmodel.dart';

class _FakeWorksheetRepository implements WorksheetRepository {
  MonthlyWorksheet stored = MonthlyWorksheet.initial('2026-12');

  @override
  Future<Result<MonthlyWorksheet>> getWorksheet(String monthKey) async =>
      Success(stored);

  @override
  Future<Result<void>> saveWorksheet(MonthlyWorksheet worksheet) async {
    stored = worksheet;
    return const Success(null);
  }
}

void main() {
  test('computes live balance check: income - essentials - savings - flexible', () async {
    final repo = _FakeWorksheetRepository();
    final vm = WorksheetViewModel(
      repo,
      nowProvider: () => DateTime(2026, 12, 16),
    );
    await vm.load();

    expect(vm.worksheet!.isBalanced, isTrue);
    expect(vm.worksheet!.balancePaise, 0);

    vm.updateFlexible('5000');
    expect(vm.worksheet!.isBalanced, isFalse);
    expect(vm.worksheet!.isOverBudget, isFalse);
    expect(vm.worksheet!.balancePaise, 100000); // ₹1,000 remaining

    vm.updateFlexible('7000');
    expect(vm.worksheet!.isOverBudget, isTrue);
    expect(vm.worksheet!.balancePaise, -100000); // ₹1,000 over
  });
}
