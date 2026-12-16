import '../model/salary_plan.dart';

class SalaryPlanDto {
  const SalaryPlanDto({
    required this.id,
    required this.takeHomePaise,
    required this.essentialsPercent,
    required this.savingsPercent,
    required this.flexiblePercent,
    required this.useRealisticSavings,
    required this.realisticSavingsPaise,
    required this.updatedAt,
  });

  factory SalaryPlanDto.fromMap(Map<String, Object?> map) {
    return SalaryPlanDto(
      id: map['id'] as int,
      takeHomePaise: map['take_home_paise'] as int,
      essentialsPercent: map['essentials_percent'] as int,
      savingsPercent: map['savings_percent'] as int,
      flexiblePercent: map['flexible_percent'] as int,
      useRealisticSavings: (map['use_realistic_savings'] as int) == 1,
      realisticSavingsPaise: map['realistic_savings_paise'] as int,
      updatedAt: map['updated_at'] as String,
    );
  }

  factory SalaryPlanDto.fromEntity(SalaryPlan entity) {
    return SalaryPlanDto(
      id: entity.id,
      takeHomePaise: entity.takeHomePaise,
      essentialsPercent: entity.essentialsPercent,
      savingsPercent: entity.savingsPercent,
      flexiblePercent: entity.flexiblePercent,
      useRealisticSavings: entity.useRealisticSavings,
      realisticSavingsPaise: entity.realisticSavingsPaise,
      updatedAt: entity.updatedAt.toIso8601String(),
    );
  }

  final int id;
  final int takeHomePaise;
  final int essentialsPercent;
  final int savingsPercent;
  final int flexiblePercent;
  final bool useRealisticSavings;
  final int realisticSavingsPaise;
  final String updatedAt;

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'take_home_paise': takeHomePaise,
      'essentials_percent': essentialsPercent,
      'savings_percent': savingsPercent,
      'flexible_percent': flexiblePercent,
      'use_realistic_savings': useRealisticSavings ? 1 : 0,
      'realistic_savings_paise': realisticSavingsPaise,
      'updated_at': updatedAt,
    };
  }

  SalaryPlan toEntity() {
    return SalaryPlan(
      id: id,
      takeHomePaise: takeHomePaise,
      essentialsPercent: essentialsPercent,
      savingsPercent: savingsPercent,
      flexiblePercent: flexiblePercent,
      useRealisticSavings: useRealisticSavings,
      realisticSavingsPaise: realisticSavingsPaise,
      updatedAt: DateTime.tryParse(updatedAt) ?? DateTime.now(),
    );
  }
}
