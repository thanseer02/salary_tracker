import 'package:flutter/foundation.dart';

import '../../../core/currency_formatter.dart';
import '../model/savings_tracker.dart';
import '../repository/tracker_repository.dart';

class TrackerViewModel extends ChangeNotifier {
  TrackerViewModel(this._repository);

  final TrackerRepository _repository;

  SavingsTracker? _tracker;
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;

  SavingsTracker? get tracker => _tracker;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _repository.getTracker();
    result.when(
      success: (data) => _tracker = data,
      failure: (failure) => _errorMessage = failure.message,
    );

    _isLoading = false;
    notifyListeners();
  }

  void updateGoalName(String value) {
    if (_tracker == null) return;
    _tracker = _tracker!.copyWith(goalName: value, updatedAt: DateTime.now());
    notifyListeners();
  }

  void updateStartMonth(int month, int year) {
    if (_tracker == null) return;
    final actuals = _tracker!.entries.map((e) => e.actualPaise).toList();
    final rebuilt = SavingsTracker.buildEntries(
      startMonth: month,
      startYear: year,
      monthlyTargetPaise: _tracker!.monthlyTargetPaise,
      existingActuals: actuals,
    );
    _tracker = _tracker!.copyWith(
      startMonth: month,
      startYear: year,
      entries: rebuilt,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
  }

  void updateMonthlyTargetFromInput(String raw) {
    final paise = CurrencyFormatter.tryParseRupeesToPaise(raw);
    if (paise == null || _tracker == null) return;
    final updatedEntries = _tracker!.entries
        .map((e) => e.copyWith(targetPaise: paise))
        .toList();
    _tracker = _tracker!.copyWith(
      monthlyTargetPaise: paise,
      entries: updatedEntries,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
  }

  void updateActualForMonth(int index, String raw) {
    final paise = CurrencyFormatter.tryParseRupeesToPaise(raw);
    if (paise == null || _tracker == null) return;
    if (index < 0 || index >= _tracker!.entries.length) return;

    final updated = List<TrackerMonthEntry>.from(_tracker!.entries);
    updated[index] = updated[index].copyWith(actualPaise: paise);
    _tracker = _tracker!.copyWith(entries: updated, updatedAt: DateTime.now());
    notifyListeners();
  }

  Future<bool> save() async {
    final current = _tracker;
    if (current == null) return false;

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _repository.saveTracker(current);
    var ok = false;
    result.when(
      success: (_) => ok = true,
      failure: (failure) => _errorMessage = failure.message,
    );

    _isSaving = false;
    notifyListeners();
    return ok;
  }
}
