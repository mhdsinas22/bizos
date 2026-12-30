import 'package:bizos/features/personal_life/domain/entities/diary_entry_entity.dart';
import 'package:bizos/features/personal_life/domain/entities/habit_entity.dart';
import 'package:bizos/features/personal_life/domain/entities/streak_summary_entity.dart';
import 'package:bizos/features/personal_life/domain/entities/time_mark_entity.dart';
import 'package:bizos/features/personal_life/domain/entities/water_intake_entity.dart';
import 'package:equatable/equatable.dart';

class PersonalLifeOverviewEntity extends Equatable {
  final List<HabitEntity> habits;
  final WaterIntakeSummaryEntity waterIntake;
  final List<DiaryEntryEntity> diaryEntries;
  final List<TimeMarkEntity> timeMarks;
  final StreakSummaryEntity streak;
  final int focusTaskLimit;

  const PersonalLifeOverviewEntity({
    required this.habits,
    required this.waterIntake,
    required this.diaryEntries,
    required this.timeMarks,
    required this.streak,
    this.focusTaskLimit = 3,
  });

  int get completedHabitsCount =>
      habits.where((habit) => habit.isCompletedToday).length;

  int get totalHabitsCount => habits.length;

  PersonalLifeOverviewEntity copyWith({
    List<HabitEntity>? habits,
    WaterIntakeSummaryEntity? waterIntake,
    List<DiaryEntryEntity>? diaryEntries,
    List<TimeMarkEntity>? timeMarks,
    StreakSummaryEntity? streak,
    int? focusTaskLimit,
  }) {
    return PersonalLifeOverviewEntity(
      habits: habits ?? this.habits,
      waterIntake: waterIntake ?? this.waterIntake,
      diaryEntries: diaryEntries ?? this.diaryEntries,
      timeMarks: timeMarks ?? this.timeMarks,
      streak: streak ?? this.streak,
      focusTaskLimit: focusTaskLimit ?? this.focusTaskLimit,
    );
  }

  @override
  List<Object?> get props => [
    habits,
    waterIntake,
    diaryEntries,
    timeMarks,
    streak,
    focusTaskLimit,
  ];
}
