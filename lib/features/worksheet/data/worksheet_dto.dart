import '../model/monthly_worksheet.dart';

class UpcomingBillDto {
  const UpcomingBillDto({
    this.id,
    required this.monthKey,
    required this.name,
    required this.amountPaise,
    required this.dueDate,
    required this.isPaid,
  });

  factory UpcomingBillDto.fromMap(Map<String, Object?> map) {
    return UpcomingBillDto(
      id: map['id'] as int?,
      monthKey: map['month_key'] as String,
      name: map['name'] as String,
      amountPaise: map['amount_paise'] as int,
      dueDate: map['due_date'] as String,
      isPaid: (map['is_paid'] as int) == 1,
    );
  }

  factory UpcomingBillDto.fromEntity(UpcomingBill entity) {
    return UpcomingBillDto(
      id: entity.id,
      monthKey: entity.monthKey,
      name: entity.name,
      amountPaise: entity.amountPaise,
      dueDate: entity.dueDate,
      isPaid: entity.isPaid,
    );
  }

  final int? id;
  final String monthKey;
  final String name;
  final int amountPaise;
  final String dueDate;
  final bool isPaid;

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'month_key': monthKey,
      'name': name,
      'amount_paise': amountPaise,
      'due_date': dueDate,
      'is_paid': isPaid ? 1 : 0,
    };
  }

  UpcomingBill toEntity() {
    return UpcomingBill(
      id: id,
      monthKey: monthKey,
      name: name,
      amountPaise: amountPaise,
      dueDate: dueDate,
      isPaid: isPaid,
    );
  }
}

class MonthlyWorksheetDto {
  const MonthlyWorksheetDto({
    required this.monthKey,
    required this.takeHomePaise,
    required this.essentialsPaise,
    required this.plannedSavingsPaise,
    required this.flexiblePaise,
    required this.spendingHabitNote,
    required this.checkTransactions,
    required this.updateSavings,
    required this.noteUpcomingBills,
    required this.bills,
    required this.updatedAt,
  });

  factory MonthlyWorksheetDto.fromMap(
    Map<String, Object?> map,
    List<UpcomingBillDto> bills,
  ) {
    return MonthlyWorksheetDto(
      monthKey: map['month_key'] as String,
      takeHomePaise: map['take_home_paise'] as int,
      essentialsPaise: map['essentials_paise'] as int,
      plannedSavingsPaise: map['planned_savings_paise'] as int,
      flexiblePaise: map['flexible_paise'] as int,
      spendingHabitNote: map['spending_habit_note'] as String,
      checkTransactions: (map['check_transactions'] as int) == 1,
      updateSavings: (map['update_savings'] as int) == 1,
      noteUpcomingBills: (map['note_upcoming_bills'] as int) == 1,
      bills: bills,
      updatedAt: map['updated_at'] as String,
    );
  }

  factory MonthlyWorksheetDto.fromEntity(MonthlyWorksheet entity) {
    return MonthlyWorksheetDto(
      monthKey: entity.monthKey,
      takeHomePaise: entity.takeHomePaise,
      essentialsPaise: entity.essentialsPaise,
      plannedSavingsPaise: entity.plannedSavingsPaise,
      flexiblePaise: entity.flexiblePaise,
      spendingHabitNote: entity.spendingHabitNote,
      checkTransactions: entity.checkTransactions,
      updateSavings: entity.updateSavings,
      noteUpcomingBills: entity.noteUpcomingBills,
      bills: entity.bills.map(UpcomingBillDto.fromEntity).toList(),
      updatedAt: entity.updatedAt.toIso8601String(),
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
  final List<UpcomingBillDto> bills;
  final String updatedAt;

  Map<String, Object?> toMap() {
    return {
      'month_key': monthKey,
      'take_home_paise': takeHomePaise,
      'essentials_paise': essentialsPaise,
      'planned_savings_paise': plannedSavingsPaise,
      'flexible_paise': flexiblePaise,
      'spending_habit_note': spendingHabitNote,
      'check_transactions': checkTransactions ? 1 : 0,
      'update_savings': updateSavings ? 1 : 0,
      'note_upcoming_bills': noteUpcomingBills ? 1 : 0,
      'updated_at': updatedAt,
    };
  }

  MonthlyWorksheet toEntity() {
    return MonthlyWorksheet(
      monthKey: monthKey,
      takeHomePaise: takeHomePaise,
      essentialsPaise: essentialsPaise,
      plannedSavingsPaise: plannedSavingsPaise,
      flexiblePaise: flexiblePaise,
      spendingHabitNote: spendingHabitNote,
      checkTransactions: checkTransactions,
      updateSavings: updateSavings,
      noteUpcomingBills: noteUpcomingBills,
      bills: bills.map((b) => b.toEntity()).toList(),
      updatedAt: DateTime.tryParse(updatedAt) ?? DateTime.now(),
    );
  }
}
