import 'package:bizos/features/habits/data/datasources/habits_remote_datasource.dart';
import 'package:bizos/features/habits/data/models/personal_habit_model.dart';
import 'package:bizos/features/habits/domain/entities/personal_habit_entity.dart';
import 'package:bizos/features/habits/domain/repositories/habits_repository.dart';
import 'package:bizos/features/habits/domain/services/habit_analytics_calculator.dart';

class HabitsRepositoryImpl implements HabitsRepository {
  final HabitsRemoteDataSource remoteDataSource;

  const HabitsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<HabitsDashboardSnapshot> loadDashboard(String ownerId) async {
    final results = await Future.wait([
      remoteDataSource.fetchHabits(ownerId),
      remoteDataSource.fetchCompletions(ownerId),
    ]);

    final habits = results[0] as List<PersonalHabitModel>;
    final completions = results[1] as List<PersonalHabitCompletionModel>;

    return HabitAnalyticsCalculator.buildSnapshot(
      habits: habits,
      completions: completions,
    );
  }

  @override
  Future<PersonalHabitEntity> createHabit({
    required String ownerId,
    required String name,
    required String iconKey,
    required String colorHex,
    required HabitFrequencyType frequencyType,
    required List<int> scheduledDays,
    String? targetLabel,
    required DateTime startDate,
  }) {
    final now = DateTime.now();
    final draft = PersonalHabitModel(
      id: '',
      ownerId: ownerId,
      name: name.trim(),
      iconKey: iconKey,
      colorHex: colorHex,
      frequencyType: frequencyType,
      scheduledDays: scheduledDays,
      targetLabel: targetLabel,
      targetMinutes: PersonalHabitEntity.parseTargetMinutes(targetLabel),
      startDate: DateTime(startDate.year, startDate.month, startDate.day),
      createdAt: now,
      updatedAt: now,
    );
    return remoteDataSource.createHabit(draft);
  }

  @override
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
  }) {
    final now = DateTime.now();
    final model = PersonalHabitModel(
      id: habitId,
      ownerId: ownerId,
      name: name.trim(),
      iconKey: iconKey,
      colorHex: colorHex,
      frequencyType: frequencyType,
      scheduledDays: scheduledDays,
      targetLabel: targetLabel,
      targetMinutes: PersonalHabitEntity.parseTargetMinutes(targetLabel),
      startDate: DateTime(startDate.year, startDate.month, startDate.day),
      createdAt: now,
      updatedAt: now,
    );
    return remoteDataSource.updateHabit(model);
  }

  @override
  Future<bool> toggleCompletion({
    required String habitId,
    required String ownerId,
    DateTime? date,
  }) {
    final targetDate = date ?? DateTime.now();
    final normalized = DateTime(
      targetDate.year,
      targetDate.month,
      targetDate.day,
    );
    return remoteDataSource.toggleCompletion(
      habitId: habitId,
      ownerId: ownerId,
      completedOn: normalized,
    );
  }

  @override
  Future<void> deleteHabit({
    required String habitId,
    required String ownerId,
  }) {
    return remoteDataSource.deleteHabit(habitId: habitId, ownerId: ownerId);
  }
}
