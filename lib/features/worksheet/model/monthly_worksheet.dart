class UpcomingBill {
  const UpcomingBill({
    this.id,
    required this.monthKey,
    required this.name,
    required this.amountPaise,
    required this.dueDate,
    this.isPaid = false,
  });

  final int? id;
  final String monthKey;
  final String name;
  final int amountPaise;
  final String dueDate;
  final bool isPaid;

  UpcomingBill copyWith({
    int? id,
    String? monthKey,
    String? name,
    int? amountPaise,
    String? dueDate,
    bool? isPaid,
  }) {
    return UpcomingBill(
      id: id ?? this.id,
      monthKey: monthKey ?? this.monthKey,
      name: name ?? this.name,
      amountPaise: amountPaise ?? this.amountPaise,
      dueDate: dueDate ?? this.dueDate,
      isPaid: isPaid ?? this.isPaid,
    );
  }
}

class MonthlyWorksheet {
  const MonthlyWorksheet({
    required this.monthKey,
    required this.takeHomePaise,
    required this.essentialsPaise,
    required this.plannedSavingsPaise,
    required this.flexiblePaise,
    this.spendingHabitNote = '',
    this.checkTransactions = false,
    this.updateSavings = false,
    this.noteUpcomingBills = false,
    this.bills = const [],
    required this.updatedAt,
  });

  factory MonthlyWorksheet.initial(String monthKey) {
    return MonthlyWorksheet(
      monthKey: monthKey,
      takeHomePaise: 2500000,
      essentialsPaise: 1300000,
      plannedSavingsPaise: 600000,
      flexiblePaise: 600000,
      updatedAt: DateTime.now(),
    );
  }

  final String monthKey;
  final int takeHomePaise;
  final int essentialsPaise;
  final int plannedSavingsPaise;
  final int flexiblePaise;
  final String spendingHabitNote;
  final bool checkTransactions;
  final bool updateSavings;
  final bool noteUpcomingBills;
  final List<UpcomingBill> bills;
  final DateTime updatedAt;

  /// Live balance check: income - essentials - savings - flexible.
  int get balancePaise =>
      takeHomePaise - essentialsPaise - plannedSavingsPaise - flexiblePaise;

  bool get isBalanced => balancePaise == 0;
  bool get isOverBudget => balancePaise < 0;

  MonthlyWorksheet copyWith({
    String? monthKey,
    int? takeHomePaise,
    int? essentialsPaise,
    int? plannedSavingsPaise,
    int? flexiblePaise,
    String? spendingHabitNote,
    bool? checkTransactions,
    bool? updateSavings,
    bool? noteUpcomingBills,
    List<UpcomingBill>? bills,
    DateTime? updatedAt,
  }) {
    return MonthlyWorksheet(
      monthKey: monthKey ?? this.monthKey,
      takeHomePaise: takeHomePaise ?? this.takeHomePaise,
      essentialsPaise: essentialsPaise ?? this.essentialsPaise,
      plannedSavingsPaise: plannedSavingsPaise ?? this.plannedSavingsPaise,
      flexiblePaise: flexiblePaise ?? this.flexiblePaise,
      spendingHabitNote: spendingHabitNote ?? this.spendingHabitNote,
      checkTransactions: checkTransactions ?? this.checkTransactions,
      updateSavings: updateSavings ?? this.updateSavings,
      noteUpcomingBills: noteUpcomingBills ?? this.noteUpcomingBills,
      bills: bills ?? this.bills,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
