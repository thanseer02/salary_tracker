import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/result.dart';
import '../../plan/repository/salary_plan_repository.dart';
import '../../tracker/repository/tracker_repository.dart';
import '../../worksheet/repository/worksheet_repository.dart';
import '../data/pdf_report_generator.dart';
import '../model/report_data.dart';

abstract class ReportRepository {
  Future<Result<ReportData>> buildReportData(String monthKey);
  Future<Result<Uint8List>> generatePdf(ReportData data);
  Future<Result<String>> savePdf(String monthKey, Uint8List bytes);
}

class ReportRepositoryImpl implements ReportRepository {
  ReportRepositoryImpl({
    required SalaryPlanRepository planRepository,
    required TrackerRepository trackerRepository,
    required WorksheetRepository worksheetRepository,
  })  : _planRepo = planRepository,
        _trackerRepo = trackerRepository,
        _worksheetRepo = worksheetRepository;

  final SalaryPlanRepository _planRepo;
  final TrackerRepository _trackerRepo;
  final WorksheetRepository _worksheetRepo;

  @override
  Future<Result<ReportData>> buildReportData(String monthKey) async {
    try {
      final planRes = await _planRepo.getPlan();
      final trackerRes = await _trackerRepo.getTracker();
      final wsRes = await _worksheetRepo.getWorksheet(monthKey);

      if (planRes is Failure) {
        return Failure((planRes as Failure).error);
      }
      if (trackerRes is Failure) {
        return Failure((trackerRes as Failure).error);
      }
      if (wsRes is Failure) {
        return Failure((wsRes as Failure).error);
      }

      return Success(
        ReportData(
          monthKey: monthKey,
          generatedAt: DateTime.now(),
          plan: (planRes as Success).data,
          tracker: (trackerRes as Success).data,
          worksheet: (wsRes as Success).data,
        ),
      );
    } catch (e) {
      return Failure(AppFailure('Failed to assemble report data', cause: e));
    }
  }

  @override
  Future<Result<Uint8List>> generatePdf(ReportData data) async {
    try {
      final bytes = await PdfReportGenerator.generate(data);
      return Success(bytes);
    } catch (e) {
      return Failure(AppFailure('Failed to generate PDF report', cause: e));
    }
  }

  @override
  Future<Result<String>> savePdf(String monthKey, Uint8List bytes) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final filePath = p.join(dir.path, 'salary-report-$monthKey.pdf');
      final file = File(filePath);
      await file.writeAsBytes(bytes, flush: true);
      return Success(filePath);
    } catch (e) {
      return Failure(AppFailure('Failed to save PDF file', cause: e));
    }
  }
}
