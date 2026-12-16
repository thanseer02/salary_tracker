import '../../plan/model/salary_plan.dart';
import '../../tracker/model/savings_tracker.dart';
import '../../worksheet/model/monthly_worksheet.dart';

class ReportData {
  const ReportData({
    required this.monthKey,
    required this.generatedAt,
    required this.plan,
    required this.tracker,
    required this.worksheet,
  });

  final String monthKey;
  final DateTime generatedAt;
  final SalaryPlan plan;
  final SavingsTracker tracker;
  final MonthlyWorksheet worksheet;

  int get paidBillsPaise => worksheet.bills
      .where((b) => b.isPaid)
      .fold<int>(0, (sum, b) => sum + b.amountPaise);

  int get pendingBillsPaise => worksheet.bills
      .where((b) => !b.isPaid)
      .fold<int>(0, (sum, b) => sum + b.amountPaise);

  int get daysInReportMonth {
    final parts = monthKey.split('-');
    if (parts.length != 2) return 30;
    final year = int.tryParse(parts[0]) ?? generatedAt.year;
    final month = int.tryParse(parts[1]) ?? generatedAt.month;
    return DateTime(year, month + 1, 0).day;
  }
}
