import 'package:bizos/features/habits/domain/entities/personal_habit_entity.dart';

abstract class HabitsRepository {
  Future<HabitsDashboardSnapshot> loadDashboard(String ownerId);

  Future<PersonalHabitEntity> createHabit({
    required String ownerId,
    required String name,
    required String iconKey,
    required String colorHex,
    required HabitFrequencyType frequencyType,
    required List<int> scheduledDays,
    String? targetLabel,
    required DateTime startDate,
  });

  Future<PersonalHabitEntity> updateHabit({
    required String habitId,
    required String ownerId,
    required String name,
    required String iconKey,
    required String colorHex,
    required HabitFrequencyType frequencyType,
    required List<int> scheduledDays,
    String? targetLabel,
    required DateTime startDate,
  });

  Future<bool> toggleCompletion({
    required String habitId,
    required String ownerId,
    DateTime? date,
  });

  Future<void> deleteHabit({
    required String habitId,
    required String ownerId,
  });
}
