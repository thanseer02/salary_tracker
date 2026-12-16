import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../model/report_data.dart';
import '../repository/report_repository.dart';

enum ReportStatus { idle, generating, success, error }

class ReportViewModel extends ChangeNotifier {
  ReportViewModel(
    this._repository, {
    DateTime Function()? nowProvider,
  }) : _nowProvider = nowProvider ?? DateTime.now {
    _selectedMonthKey = DateFormat('yyyy-MM').format(_nowProvider());
  }

  final ReportRepository _repository;
  final DateTime Function() _nowProvider;

  late String _selectedMonthKey;
  ReportStatus _status = ReportStatus.idle;
  ReportData? _reportData;
  Uint8List? _pdfBytes;
  String? _savedFilePath;
  String? _errorMessage;

  String get selectedMonthKey => _selectedMonthKey;
  ReportStatus get status => _status;
  ReportData? get reportData => _reportData;
  Uint8List? get pdfBytes => _pdfBytes;
  String? get savedFilePath => _savedFilePath;
  String? get errorMessage => _errorMessage;

  Future<void> selectMonth(String monthKey) async {
    _selectedMonthKey = monthKey;
    _status = ReportStatus.idle;
    _pdfBytes = null;
    _savedFilePath = null;
    _errorMessage = null;
    await loadPreview();
  }

  Future<void> loadPreview() async {
    _errorMessage = null;
    final res = await _repository.buildReportData(_selectedMonthKey);
    res.when(
      success: (data) => _reportData = data,
      failure: (f) => _errorMessage = f.message,
    );
    notifyListeners();
  }

  Future<bool> generateReport() async {
    _status = ReportStatus.generating;
    _errorMessage = null;
    notifyListeners();

    final dataRes = await _repository.buildReportData(_selectedMonthKey);
    if (dataRes.isFailure) {
      dataRes.when(
        success: (_) {},
        failure: (f) => _errorMessage = f.message,
      );
      _status = ReportStatus.error;
      notifyListeners();
      return false;
    }

    ReportData? assembled;
    dataRes.when(success: (d) => assembled = d, failure: (_) {});
    _reportData = assembled;

    final pdfRes = await _repository.generatePdf(assembled!);
    var ok = false;
    pdfRes.when(
      success: (bytes) {
        _pdfBytes = bytes;
        _status = ReportStatus.success;
        ok = true;
      },
      failure: (f) {
        _errorMessage = f.message;
        _status = ReportStatus.error;
      },
    );

    notifyListeners();
    return ok;
  }

  Future<String?> savePdfToDevice() async {
    final bytes = _pdfBytes;
    if (bytes == null) return null;
    final res = await _repository.savePdf(_selectedMonthKey, bytes);
    res.when(
      success: (path) => _savedFilePath = path,
      failure: (f) => _errorMessage = f.message,
    );
    notifyListeners();
    return _savedFilePath;
  }
}
