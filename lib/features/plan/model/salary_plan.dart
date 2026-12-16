import '../../../core/constants.dart';

class SalaryPlan {
  const SalaryPlan({
    this.id = 1,
    required this.takeHomePaise,
    required this.essentialsPercent,
    required this.savingsPercent,
    required this.flexiblePercent,
    this.useRealisticSavings = false,
    this.realisticSavingsPaise = 0,
    required this.updatedAt,
  });

  factory SalaryPlan.initial() {
    return SalaryPlan(
      takeHomePaise: AppConstants.defaultTakeHomePaise,
      essentialsPercent: AppConstants.defaultEssentialsPercent,
      savingsPercent: AppConstants.defaultSavingsPercent,
      flexiblePercent: AppConstants.defaultFlexiblePercent,
      updatedAt: DateTime.now(),
    );
  }

  final int id;
  final int takeHomePaise;
  final int essentialsPercent;
  final int savingsPercent;
  final int flexiblePercent;
  final bool useRealisticSavings;
  final int realisticSavingsPaise;
  final DateTime updatedAt;

  int get totalPercent => essentialsPercent + savingsPercent + flexiblePercent;
  bool get isValidSplit => totalPercent == 100;

  int get essentialsPaise => (takeHomePaise * essentialsPercent) ~/ 100;
  int get plannedSavingsPaise => (takeHomePaise * savingsPercent) ~/ 100;

  int get effectiveSavingsPaise =>
      useRealisticSavings ? realisticSavingsPaise : plannedSavingsPaise;

  int get flexiblePaise {
    if (useRealisticSavings) {
      final remaining = takeHomePaise - essentialsPaise - effectiveSavingsPaise;
      return remaining < 0 ? 0 : remaining;
    }
    return (takeHomePaise * flexiblePercent) ~/ 100;
  }

  int get annualSavingsPaise => effectiveSavingsPaise * 12;

  int dailyFlexiblePaise(int daysInMonth) {
    if (daysInMonth <= 0) return 0;
    return flexiblePaise ~/ daysInMonth;
  }

  SalaryPlan copyWith({
    int? id,
    int? takeHomePaise,
    int? essentialsPercent,
    int? savingsPercent,
    int? flexiblePercent,
    bool? useRealisticSavings,
    int? realisticSavingsPaise,
    DateTime? updatedAt,
  }) {
    return SalaryPlan(
      id: id ?? this.id,
      takeHomePaise: takeHomePaise ?? this.takeHomePaise,
      essentialsPercent: essentialsPercent ?? this.essentialsPercent,
      savingsPercent: savingsPercent ?? this.savingsPercent,
      flexiblePercent: flexiblePercent ?? this.flexiblePercent,
      useRealisticSavings: useRealisticSavings ?? this.useRealisticSavings,
      realisticSavingsPaise: realisticSavingsPaise ?? this.realisticSavingsPaise,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
