import 'package:flutter/foundation.dart';

import '../../../core/currency_formatter.dart';
import '../model/salary_plan.dart';
import '../repository/salary_plan_repository.dart';

class SalaryPlanViewModel extends ChangeNotifier {
  SalaryPlanViewModel(
    this._repository, {
    DateTime Function()? nowProvider,
  }) : _nowProvider = nowProvider ?? DateTime.now;

  final SalaryPlanRepository _repository;
  final DateTime Function() _nowProvider;

  SalaryPlan? _plan;
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;

  SalaryPlan? get plan => _plan;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  int get daysInCurrentMonth {
    final now = _nowProvider();
    return DateTime(now.year, now.month + 1, 0).day;
  }

  int get dailyFlexiblePaise =>
      _plan?.dailyFlexiblePaise(daysInCurrentMonth) ?? 0;

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _repository.getPlan();
    result.when(
      success: (data) {
        _plan = data;
      },
      failure: (failure) {
        _errorMessage = failure.message;
      },
    );

    _isLoading = false;
    notifyListeners();
  }

  void updateTakeHomeFromInput(String raw) {
    final paise = CurrencyFormatter.tryParseRupeesToPaise(raw);
    if (paise == null || _plan == null) return;
    _plan = _plan!.copyWith(takeHomePaise: paise, updatedAt: _nowProvider());
    notifyListeners();
  }

  void updatePercentages({
    int? essentials,
    int? savings,
    int? flexible,
  }) {
    if (_plan == null) return;
    _plan = _plan!.copyWith(
      essentialsPercent: (essentials ?? _plan!.essentialsPercent).clamp(0, 100),
      savingsPercent: (savings ?? _plan!.savingsPercent).clamp(0, 100),
      flexiblePercent: (flexible ?? _plan!.flexiblePercent).clamp(0, 100),
      updatedAt: _nowProvider(),
    );
    notifyListeners();
  }

  void toggleRealisticSavings(bool enabled) {
    if (_plan == null) return;
    _plan = _plan!.copyWith(
      useRealisticSavings: enabled,
      realisticSavingsPaise: enabled && _plan!.realisticSavingsPaise == 0
          ? _plan!.plannedSavingsPaise
          : _plan!.realisticSavingsPaise,
      updatedAt: _nowProvider(),
    );
    notifyListeners();
  }

  void updateRealisticSavingsFromInput(String raw) {
    final paise = CurrencyFormatter.tryParseRupeesToPaise(raw);
    if (paise == null || _plan == null) return;
    _plan = _plan!.copyWith(
      realisticSavingsPaise: paise,
      updatedAt: _nowProvider(),
    );
    notifyListeners();
  }

  Future<bool> save() async {
    final current = _plan;
    if (current == null || !current.isValidSplit) return false;

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _repository.savePlan(current);
    var ok = false;
    result.when(
      success: (_) {
        ok = true;
      },
      failure: (failure) {
        _errorMessage = failure.message;
      },
    );

    _isSaving = false;
    notifyListeners();
    return ok;
  }
}
