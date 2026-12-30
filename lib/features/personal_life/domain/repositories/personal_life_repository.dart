import 'package:bizos/features/personal_life/domain/entities/diary_entry_entity.dart';
import 'package:bizos/features/personal_life/domain/entities/personal_life_overview_entity.dart';

abstract class PersonalLifeRepository {
  Future<PersonalLifeOverviewEntity> getOverview();

  Future<PersonalLifeOverviewEntity> toggleHabit(String habitId);

  Future<PersonalLifeOverviewEntity> addHabit({
    required String title,
    required String category,
    required String targetLabel,
  });

  Future<PersonalLifeOverviewEntity> deleteHabit(String habitId);

  Future<PersonalLifeOverviewEntity> addWaterIntake({
    required int amountMl,
    required String label,
  });

  Future<PersonalLifeOverviewEntity> removeWaterLog(String logId);

  Future<PersonalLifeOverviewEntity> updateWaterGoal(int goalMl);

  Future<PersonalLifeOverviewEntity> addDiaryEntry({
    required String title,
    required String content,
    required DiaryMood mood,
  });

  Future<PersonalLifeOverviewEntity> deleteDiaryEntry(String entryId);

  Future<PersonalLifeOverviewEntity> addTimeMark({
    required String title,
    required String category,
    required String note,
  });

  Future<PersonalLifeOverviewEntity> deleteTimeMark(String timeMarkId);

  Future<PersonalLifeOverviewEntity> checkInTodayStreak();

  Future<PersonalLifeOverviewEntity> updateFocusTaskLimit(int limit);
}
