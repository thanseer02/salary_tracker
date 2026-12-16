import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../../../core/currency_formatter.dart';
import '../model/monthly_worksheet.dart';
import '../repository/worksheet_repository.dart';

class WorksheetViewModel extends ChangeNotifier {
  WorksheetViewModel(
    this._repository, {
    DateTime Function()? nowProvider,
  }) : _nowProvider = nowProvider ?? DateTime.now {
    final now = _nowProvider();
    _selectedMonthKey = DateFormat('yyyy-MM').format(now);
  }

  final WorksheetRepository _repository;
  final DateTime Function() _nowProvider;

  late String _selectedMonthKey;
  MonthlyWorksheet? _worksheet;
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;

  String get selectedMonthKey => _selectedMonthKey;
  MonthlyWorksheet? get worksheet => _worksheet;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  Future<void> load([String? monthKey]) async {
    if (monthKey != null) {
      _selectedMonthKey = monthKey;
    }
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _repository.getWorksheet(_selectedMonthKey);
    result.when(
      success: (data) => _worksheet = data,
      failure: (failure) => _errorMessage = failure.message,
    );

    _isLoading = false;
    notifyListeners();
  }

  void updateTakeHome(String raw) {
    final paise = CurrencyFormatter.tryParseRupeesToPaise(raw);
    if (paise == null || _worksheet == null) return;
    _worksheet = _worksheet!.copyWith(
      takeHomePaise: paise,
      updatedAt: _nowProvider(),
    );
    notifyListeners();
  }

  void updateEssentials(String raw) {
    final paise = CurrencyFormatter.tryParseRupeesToPaise(raw);
    if (paise == null || _worksheet == null) return;
    _worksheet = _worksheet!.copyWith(
      essentialsPaise: paise,
      updatedAt: _nowProvider(),
    );
    notifyListeners();
  }

  void updatePlannedSavings(String raw) {
    final paise = CurrencyFormatter.tryParseRupeesToPaise(raw);
    if (paise == null || _worksheet == null) return;
    _worksheet = _worksheet!.copyWith(
      plannedSavingsPaise: paise,
      updatedAt: _nowProvider(),
    );
    notifyListeners();
  }

  void updateFlexible(String raw) {
    final paise = CurrencyFormatter.tryParseRupeesToPaise(raw);
    if (paise == null || _worksheet == null) return;
    _worksheet = _worksheet!.copyWith(
      flexiblePaise: paise,
      updatedAt: _nowProvider(),
    );
    notifyListeners();
  }

  void updateSpendingHabit(String note) {
    if (_worksheet == null) return;
    _worksheet = _worksheet!.copyWith(
      spendingHabitNote: note,
      updatedAt: _nowProvider(),
    );
    notifyListeners();
  }

  void toggleChecklist({
    bool? checkTransactions,
    bool? updateSavings,
    bool? noteUpcomingBills,
  }) {
    if (_worksheet == null) return;
    _worksheet = _worksheet!.copyWith(
      checkTransactions: checkTransactions ?? _worksheet!.checkTransactions,
      updateSavings: updateSavings ?? _worksheet!.updateSavings,
      noteUpcomingBills: noteUpcomingBills ?? _worksheet!.noteUpcomingBills,
      updatedAt: _nowProvider(),
    );
    notifyListeners();
  }

  void addBill({
    required String name,
    required int amountPaise,
    required String dueDate,
  }) {
    if (_worksheet == null) return;
    final bills = List<UpcomingBill>.from(_worksheet!.bills)
      ..add(
        UpcomingBill(
          monthKey: _selectedMonthKey,
          name: name,
          amountPaise: amountPaise,
          dueDate: dueDate,
        ),
      );
    _worksheet = _worksheet!.copyWith(
      bills: bills,
      updatedAt: _nowProvider(),
    );
    notifyListeners();
  }

  void updateBill(int index, UpcomingBill updatedBill) {
    if (_worksheet == null) return;
    if (index < 0 || index >= _worksheet!.bills.length) return;
    final bills = List<UpcomingBill>.from(_worksheet!.bills);
    bills[index] = updatedBill;
    _worksheet = _worksheet!.copyWith(
      bills: bills,
      updatedAt: _nowProvider(),
    );
    notifyListeners();
  }

  void toggleBillPaid(int index) {
    if (_worksheet == null) return;
    if (index < 0 || index >= _worksheet!.bills.length) return;
    final bill = _worksheet!.bills[index];
    updateBill(index, bill.copyWith(isPaid: !bill.isPaid));
  }

  void deleteBill(int index) {
    if (_worksheet == null) return;
    if (index < 0 || index >= _worksheet!.bills.length) return;
    final bills = List<UpcomingBill>.from(_worksheet!.bills)..removeAt(index);
    _worksheet = _worksheet!.copyWith(
      bills: bills,
      updatedAt: _nowProvider(),
    );
    notifyListeners();
  }

  Future<bool> save() async {
    final current = _worksheet;
    if (current == null) return false;

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _repository.saveWorksheet(current);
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
