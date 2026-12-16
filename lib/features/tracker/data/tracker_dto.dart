import '../model/savings_tracker.dart';

class TrackerEntryDto {
  const TrackerEntryDto({
    required this.trackerId,
    required this.monthIndex,
    required this.monthLabel,
    required this.targetPaise,
    required this.actualPaise,
  });

  factory TrackerEntryDto.fromMap(Map<String, Object?> map) {
    return TrackerEntryDto(
      trackerId: map['tracker_id'] as int,
      monthIndex: map['month_index'] as int,
      monthLabel: map['month_label'] as String,
      targetPaise: map['target_paise'] as int,
      actualPaise: map['actual_paise'] as int,
    );
  }

  factory TrackerEntryDto.fromEntity(int trackerId, TrackerMonthEntry entity) {
    return TrackerEntryDto(
      trackerId: trackerId,
      monthIndex: entity.monthIndex,
      monthLabel: entity.monthLabel,
      targetPaise: entity.targetPaise,
      actualPaise: entity.actualPaise,
    );
  }

  final int trackerId;
  final int monthIndex;
  final String monthLabel;
  final int targetPaise;
  final int actualPaise;

  Map<String, Object?> toMap() {
    return {
      'tracker_id': trackerId,
      'month_index': monthIndex,
      'month_label': monthLabel,
      'target_paise': targetPaise,
      'actual_paise': actualPaise,
    };
  }

  TrackerMonthEntry toEntity() {
    return TrackerMonthEntry(
      monthIndex: monthIndex,
      monthLabel: monthLabel,
      targetPaise: targetPaise,
      actualPaise: actualPaise,
    );
  }
}

class SavingsTrackerDto {
  const SavingsTrackerDto({
    required this.id,
    required this.goalName,
    required this.startMonth,
    required this.startYear,
    required this.monthlyTargetPaise,
    required this.entries,
    required this.updatedAt,
  });

  factory SavingsTrackerDto.fromMap(
    Map<String, Object?> map,
    List<TrackerEntryDto> entries,
  ) {
    return SavingsTrackerDto(
      id: map['id'] as int,
      goalName: map['goal_name'] as String,
      startMonth: map['start_month'] as int,
      startYear: map['start_year'] as int,
      monthlyTargetPaise: map['monthly_target_paise'] as int,
      entries: entries,
      updatedAt: map['updated_at'] as String,
    );
  }

  factory SavingsTrackerDto.fromEntity(SavingsTracker entity) {
    return SavingsTrackerDto(
      id: entity.id,
      goalName: entity.goalName,
      startMonth: entity.startMonth,
      startYear: entity.startYear,
      monthlyTargetPaise: entity.monthlyTargetPaise,
      entries: entity.entries
          .map((e) => TrackerEntryDto.fromEntity(entity.id, e))
          .toList(),
      updatedAt: entity.updatedAt.toIso8601String(),
    );
  }

  final int id;
  final String goalName;
  final int startMonth;
  final int startYear;
  final int monthlyTargetPaise;
  final List<TrackerEntryDto> entries;
  final String updatedAt;

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'goal_name': goalName,
      'start_month': startMonth,
      'start_year': startYear,
      'monthly_target_paise': monthlyTargetPaise,
      'updated_at': updatedAt,
    };
  }

  SavingsTracker toEntity() {
    return SavingsTracker(
      id: id,
      goalName: goalName,
      startMonth: startMonth,
      startYear: startYear,
      monthlyTargetPaise: monthlyTargetPaise,
      entries: entries.map((e) => e.toEntity()).toList(),
      updatedAt: DateTime.tryParse(updatedAt) ?? DateTime.now(),
    );
  }
}
