import 'package:bizos/features/personal_life/domain/entities/habit_entity.dart';

class HabitModel extends HabitEntity {
  const HabitModel({
    required super.id,
    required super.title,
    required super.category,
    required super.isCompletedToday,
    required super.streakDays,
    super.targetLabel,
  });

  factory HabitModel.fromEntity(HabitEntity entity) {
    return HabitModel(
      id: entity.id,
      title: entity.title,
      category: entity.category,
      isCompletedToday: entity.isCompletedToday,
      streakDays: entity.streakDays,
      targetLabel: entity.targetLabel,
    );
  }

  @override
  HabitModel copyWith({
    String? id,
    String? title,
    String? category,
    bool? isCompletedToday,
    int? streakDays,
    String? targetLabel,
  }) {
    return HabitModel(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      isCompletedToday: isCompletedToday ?? this.isCompletedToday,
      streakDays: streakDays ?? this.streakDays,
      targetLabel: targetLabel ?? this.targetLabel,
    );
  }
}
