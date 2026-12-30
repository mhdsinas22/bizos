import 'package:bizos/features/personal_life/domain/entities/water_intake_entity.dart';

class WaterLogEntryModel extends WaterLogEntryEntity {
  const WaterLogEntryModel({
    required super.id,
    required super.amountMl,
    required super.loggedAt,
    required super.label,
  });
}

class WaterIntakeSummaryModel extends WaterIntakeSummaryEntity {
  const WaterIntakeSummaryModel({
    required super.currentMl,
    required super.goalMl,
    required super.logs,
  });

  @override
  WaterIntakeSummaryModel copyWith({
    int? currentMl,
    int? goalMl,
    List<WaterLogEntryEntity>? logs,
  }) {
    return WaterIntakeSummaryModel(
      currentMl: currentMl ?? this.currentMl,
      goalMl: goalMl ?? this.goalMl,
      logs: logs ?? this.logs,
    );
  }
}
