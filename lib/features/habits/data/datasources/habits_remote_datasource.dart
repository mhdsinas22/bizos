import 'package:bizos/features/habits/data/models/personal_habit_model.dart';

abstract class HabitsRemoteDataSource {
  Future<List<PersonalHabitModel>> fetchHabits(String ownerId);

  Future<List<PersonalHabitCompletionModel>> fetchCompletions(String ownerId);

  Future<PersonalHabitModel> createHabit(PersonalHabitModel draft);

  Future<PersonalHabitModel> updateHabit(PersonalHabitModel habit);

  Future<bool> toggleCompletion({
    required String habitId,
    required String ownerId,
    required DateTime completedOn,
  });

  Future<void> deleteHabit({
    required String habitId,
    required String ownerId,
  });
}
