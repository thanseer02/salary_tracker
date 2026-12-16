import 'package:intl/intl.dart';

import '../../../core/constants.dart';

class TrackerMonthEntry {
  const TrackerMonthEntry({
    required this.monthIndex,
    required this.monthLabel,
    required this.targetPaise,
    required this.actualPaise,
  });

  final int monthIndex;
  final String monthLabel;
  final int targetPaise;
  final int actualPaise;

  bool get isMissed => actualPaise < targetPaise;

  TrackerMonthEntry copyWith({
    int? monthIndex,
    String? monthLabel,
    int? targetPaise,
    int? actualPaise,
  }) {
    return TrackerMonthEntry(
      monthIndex: monthIndex ?? this.monthIndex,
      monthLabel: monthLabel ?? this.monthLabel,
      targetPaise: targetPaise ?? this.targetPaise,
      actualPaise: actualPaise ?? this.actualPaise,
    );
  }
}

class SavingsTracker {
  const SavingsTracker({
    this.id = 1,
    required this.goalName,
    required this.startMonth,
    required this.startYear,
    required this.monthlyTargetPaise,
    required this.entries,
    required this.updatedAt,
  });

  factory SavingsTracker.initial({
    int monthlyTargetPaise = 600000, // ₹6,000
    DateTime? now,
  }) {
    final date = now ?? DateTime.now();
    return SavingsTracker(
      goalName: 'Emergency & Savings Fund',
      startMonth: date.month,
      startYear: date.year,
      monthlyTargetPaise: monthlyTargetPaise,
      entries: buildEntries(
        startMonth: date.month,
        startYear: date.year,
        monthlyTargetPaise: monthlyTargetPaise,
      ),
      updatedAt: date,
    );
  }

  static List<TrackerMonthEntry> buildEntries({
    required int startMonth,
    required int startYear,
    required int monthlyTargetPaise,
    List<int>? existingActuals,
  }) {
    final formatter = DateFormat('MMM yyyy');
    return List.generate(AppConstants.trackerMonthCount, (index) {
      final date = DateTime(startYear, startMonth + index, 1);
      final actual = (existingActuals != null && index < existingActuals.length)
          ? existingActuals[index]
          : 0;
      return TrackerMonthEntry(
        monthIndex: index,
        monthLabel: formatter.format(date),
        targetPaise: monthlyTargetPaise,
        actualPaise: actual,
      );
    });
  }

  final int id;
  final String goalName;
  final int startMonth;
  final int startYear;
  final int monthlyTargetPaise;
  final List<TrackerMonthEntry> entries;
  final DateTime updatedAt;

  int get annualTargetPaise => monthlyTargetPaise * AppConstants.trackerMonthCount;

  /// Auto-calculated running totals: previous total + this month's actual.
  List<int> get runningTotalsPaise {
    final totals = <int>[];
    var sum = 0;
    for (final entry in entries) {
      sum += entry.actualPaise;
      totals.add(sum);
    }
    return totals;
  }

  int get totalSavedPaise =>
      entries.fold<int>(0, (sum, entry) => sum + entry.actualPaise);

  double get progressRatio {
    if (annualTargetPaise <= 0) return 0;
    return (totalSavedPaise / annualTargetPaise).clamp(0.0, 1.0);
  }

  SavingsTracker copyWith({
    int? id,
    String? goalName,
    int? startMonth,
    int? startYear,
    int? monthlyTargetPaise,
    List<TrackerMonthEntry>? entries,
    DateTime? updatedAt,
  }) {
    return SavingsTracker(
      id: id ?? this.id,
      goalName: goalName ?? this.goalName,
      startMonth: startMonth ?? this.startMonth,
      startYear: startYear ?? this.startYear,
      monthlyTargetPaise: monthlyTargetPaise ?? this.monthlyTargetPaise,
      entries: entries ?? this.entries,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
