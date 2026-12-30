import 'package:equatable/equatable.dart';

class WaterLogEntryEntity extends Equatable {
  final String id;
  final int amountMl;
  final DateTime loggedAt;
  final String label;

  const WaterLogEntryEntity({
    required this.id,
    required this.amountMl,
    required this.loggedAt,
    required this.label,
  });

  @override
  List<Object?> get props => [id, amountMl, loggedAt, label];
}

class WaterIntakeSummaryEntity extends Equatable {
  final int currentMl;
  final int goalMl;
  final List<WaterLogEntryEntity> logs;

  const WaterIntakeSummaryEntity({
    required this.currentMl,
    required this.goalMl,
    required this.logs,
  });

  double get currentLiters => currentMl / 1000.0;
  double get goalLiters => goalMl / 1000.0;
  double get progress =>
      goalMl <= 0 ? 0.0 : (currentMl / goalMl).clamp(0.0, 1.0);

  WaterIntakeSummaryEntity copyWith({
    int? currentMl,
    int? goalMl,
    List<WaterLogEntryEntity>? logs,
  }) {
    return WaterIntakeSummaryEntity(
      currentMl: currentMl ?? this.currentMl,
      goalMl: goalMl ?? this.goalMl,
      logs: logs ?? this.logs,
    );
  }

  @override
  List<Object?> get props => [currentMl, goalMl, logs];
}
