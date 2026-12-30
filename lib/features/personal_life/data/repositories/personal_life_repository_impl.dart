import 'package:bizos/features/personal_life/data/datasources/personal_life_local_datasource.dart';
import 'package:bizos/features/personal_life/domain/entities/diary_entry_entity.dart';
import 'package:bizos/features/personal_life/domain/entities/personal_life_overview_entity.dart';
import 'package:bizos/features/personal_life/domain/repositories/personal_life_repository.dart';

class PersonalLifeRepositoryImpl implements PersonalLifeRepository {
  final PersonalLifeLocalDataSource localDataSource;

  const PersonalLifeRepositoryImpl({required this.localDataSource});

  @override
  Future<PersonalLifeOverviewEntity> getOverview() {
    return localDataSource.getOverview();
  }

  @override
  Future<PersonalLifeOverviewEntity> toggleHabit(String habitId) {
    return localDataSource.toggleHabit(habitId);
  }

  @override
  Future<PersonalLifeOverviewEntity> addHabit({
    required String title,
    required String category,
    required String targetLabel,
  }) {
    return localDataSource.addHabit(
      title: title,
      category: category,
      targetLabel: targetLabel,
    );
  }

  @override
  Future<PersonalLifeOverviewEntity> deleteHabit(String habitId) {
    return localDataSource.deleteHabit(habitId);
  }

  @override
  Future<PersonalLifeOverviewEntity> addWaterIntake({
    required int amountMl,
    required String label,
  }) {
    return localDataSource.addWaterIntake(amountMl: amountMl, label: label);
  }

  @override
  Future<PersonalLifeOverviewEntity> removeWaterLog(String logId) {
    return localDataSource.removeWaterLog(logId);
  }

  @override
  Future<PersonalLifeOverviewEntity> updateWaterGoal(int goalMl) {
    return localDataSource.updateWaterGoal(goalMl);
  }

  @override
  Future<PersonalLifeOverviewEntity> addDiaryEntry({
    required String title,
    required String content,
    required DiaryMood mood,
  }) {
    return localDataSource.addDiaryEntry(
      title: title,
      content: content,
      mood: mood,
    );
  }

  @override
  Future<PersonalLifeOverviewEntity> deleteDiaryEntry(String entryId) {
    return localDataSource.deleteDiaryEntry(entryId);
  }

  @override
  Future<PersonalLifeOverviewEntity> addTimeMark({
    required String title,
    required String category,
    required String note,
  }) {
    return localDataSource.addTimeMark(
      title: title,
      category: category,
      note: note,
    );
  }

  @override
  Future<PersonalLifeOverviewEntity> deleteTimeMark(String timeMarkId) {
    return localDataSource.deleteTimeMark(timeMarkId);
  }

  @override
  Future<PersonalLifeOverviewEntity> checkInTodayStreak() {
    return localDataSource.checkInTodayStreak();
  }

  @override
  Future<PersonalLifeOverviewEntity> updateFocusTaskLimit(int limit) {
    return localDataSource.updateFocusTaskLimit(limit);
  }
}
