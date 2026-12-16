import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:salary_planner/core/result.dart';
import 'package:salary_planner/features/plan/model/salary_plan.dart';
import 'package:salary_planner/features/report/data/pdf_report_generator.dart';
import 'package:salary_planner/features/report/model/report_data.dart';
import 'package:salary_planner/features/report/repository/report_repository.dart';
import 'package:salary_planner/features/report/viewmodel/report_viewmodel.dart';
import 'package:salary_planner/features/tracker/model/savings_tracker.dart';
import 'package:salary_planner/features/worksheet/model/monthly_worksheet.dart';

class _FakeReportRepository implements ReportRepository {
  bool shouldFail = false;

  @override
  Future<Result<ReportData>> buildReportData(String monthKey) async {
    if (shouldFail) return const Failure(AppFailure('error'));
    return Success(
      ReportData(
        monthKey: monthKey,
        generatedAt: DateTime(2026, 12, 16),
        plan: SalaryPlan.initial(),
        tracker: SavingsTracker.initial(),
        worksheet: MonthlyWorksheet.initial(monthKey),
      ),
    );
  }

  @override
  Future<Result<Uint8List>> generatePdf(ReportData data) async {
    final bytes = await PdfReportGenerator.generate(data);
    return Success(bytes);
  }

  @override
  Future<Result<String>> savePdf(String monthKey, Uint8List bytes) async =>
      Success('/tmp/salary-report-$monthKey.pdf');
}

void main() {
  test('PdfReportGenerator returns non-empty bytes starting with %PDF', () async {
    final data = ReportData(
      monthKey: '2026-12',
      generatedAt: DateTime(2026, 12, 16),
      plan: SalaryPlan.initial(),
      tracker: SavingsTracker.initial(),
      worksheet: MonthlyWorksheet.initial('2026-12'),
    );

    final bytes = await PdfReportGenerator.generate(data);
    expect(bytes.isNotEmpty, isTrue);
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  test('ReportViewModel transitions idle -> generating -> success', () async {
    final repo = _FakeReportRepository();
    final vm = ReportViewModel(
      repo,
      nowProvider: () => DateTime(2026, 12, 16),
    );

    expect(vm.status, ReportStatus.idle);
    final ok = await vm.generateReport();
    expect(ok, isTrue);
    expect(vm.status, ReportStatus.success);
    expect(vm.pdfBytes, isNotNull);
  });
}
