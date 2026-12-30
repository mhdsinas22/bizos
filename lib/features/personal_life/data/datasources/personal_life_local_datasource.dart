import 'package:bizos/features/personal_life/data/models/diary_entry_model.dart';
import 'package:bizos/features/personal_life/data/models/habit_model.dart';
import 'package:bizos/features/personal_life/data/models/streak_summary_model.dart';
import 'package:bizos/features/personal_life/data/models/time_mark_model.dart';
import 'package:bizos/features/personal_life/data/models/water_intake_model.dart';
import 'package:bizos/features/personal_life/domain/entities/diary_entry_entity.dart';
import 'package:bizos/features/personal_life/domain/entities/personal_life_overview_entity.dart';
import 'package:bizos/features/personal_life/domain/entities/water_intake_entity.dart';
import 'package:uuid/uuid.dart';

abstract class PersonalLifeLocalDataSource {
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

class PersonalLifeLocalDataSourceImpl implements PersonalLifeLocalDataSource {
  final Uuid _uuid = const Uuid();
  late PersonalLifeOverviewEntity _state;

  PersonalLifeLocalDataSourceImpl() {
    final now = DateTime.now();
    final todayMorning = DateTime(now.year, now.month, now.day, 6, 30);
    final midMorning = DateTime(now.year, now.month, now.day, 9, 45);
    final noon = DateTime(now.year, now.month, now.day, 12, 15);

    final initialLogs = <WaterLogEntryEntity>[
      WaterLogEntryModel(
        id: 'water-1',
        amountMl: 400,
        loggedAt: todayMorning,
        label: 'Morning Hydration',
      ),
      WaterLogEntryModel(
        id: 'water-2',
        amountMl: 500,
        loggedAt: midMorning,
        label: 'Bottle Refill',
      ),
      WaterLogEntryModel(
        id: 'water-3',
        amountMl: 300,
        loggedAt: noon,
        label: 'Pre-Lunch Glass',
      ),
    ];

    _state = PersonalLifeOverviewEntity(
      habits: const [
        HabitModel(
          id: 'habit-1',
          title: 'Morning Prayer & Mindfulness',
          category: 'Spiritual',
          isCompletedToday: true,
          streakDays: 14,
          targetLabel: 'Daily · 5:30 AM',
        ),
        HabitModel(
          id: 'habit-2',
          title: 'Read 20 Pages',
          category: 'Growth',
          isCompletedToday: true,
          streakDays: 7,
          targetLabel: 'Daily · 30 mins',
        ),
        HabitModel(
          id: 'habit-3',
          title: 'Deep Work Block (No Distractions)',
          category: 'Productivity',
          isCompletedToday: true,
          streakDays: 9,
          targetLabel: 'Daily · 90 mins',
        ),
        HabitModel(
          id: 'habit-4',
          title: '45 Min Strength Workout',
          category: 'Fitness',
          isCompletedToday: false,
          streakDays: 5,
          targetLabel: 'Daily · Evening',
        ),
      ],
      waterIntake: WaterIntakeSummaryModel(
        currentMl: 1200,
        goalMl: 2500,
        logs: initialLogs,
      ),
      diaryEntries: [
        DiaryEntryModel(
          id: 'diary-1',
          title: 'Clear Focus & Steady Momentum',
          content:
              'Started the morning early with quiet focus. Prioritizing the top three tasks before checking messages made a huge difference in clarity.',
          mood: DiaryMood.focused,
          createdAt: now.subtract(const Duration(hours: 2)),
        ),
        DiaryEntryModel(
          id: 'diary-2',
          title: 'Grateful for Consistent Progress',
          content:
              'Wrapped up key milestones and stayed consistent with workouts and hydration all week.',
          mood: DiaryMood.grateful,
          createdAt: now.subtract(const Duration(days: 1, hours: 3)),
        ),
      ],
      timeMarks: [
        TimeMarkModel(
          id: 'tm-1',
          title: 'Started Morning Deep Work',
          category: 'Focus',
          timestamp: DateTime(now.year, now.month, now.day, 8, 30),
          note: 'UI architecture & clean design sprint',
        ),
        TimeMarkModel(
          id: 'tm-2',
          title: 'Midday Review Completed',
          category: 'Milestone',
          timestamp: DateTime(now.year, now.month, now.day, 11, 15),
          note: 'Cleared priority inbox & team sync',
        ),
      ],
      streak: const StreakSummaryModel(
        currentStreakDays: 7,
        longestStreakDays: 18,
        checkedInToday: true,
        currentWeekActivity: [true, true, true, true, true, true, true],
      ),
      focusTaskLimit: 3,
    );
  }

  @override
  Future<PersonalLifeOverviewEntity> getOverview() async {
    return _state;
  }

  @override
  Future<PersonalLifeOverviewEntity> toggleHabit(String habitId) async {
    final updatedHabits = _state.habits.map((habit) {
      if (habit.id != habitId) return habit;
      final nextCompleted = !habit.isCompletedToday;
      final nextStreak = nextCompleted
          ? habit.streakDays + 1
          : (habit.streakDays > 0 ? habit.streakDays - 1 : 0);
      return habit.copyWith(
        isCompletedToday: nextCompleted,
        streakDays: nextStreak,
      );
    }).toList();

    _state = _state.copyWith(habits: updatedHabits);
    return _state;
  }

  @override
  Future<PersonalLifeOverviewEntity> addHabit({
    required String title,
    required String category,
    required String targetLabel,
  }) async {
    final newHabit = HabitModel(
      id: _uuid.v4(),
      title: title.trim(),
      category: category,
      isCompletedToday: false,
      streakDays: 0,
      targetLabel: targetLabel.trim().isEmpty ? 'Daily' : targetLabel.trim(),
    );
    _state = _state.copyWith(habits: [..._state.habits, newHabit]);
    return _state;
  }

  @override
  Future<PersonalLifeOverviewEntity> deleteHabit(String habitId) async {
    _state = _state.copyWith(
      habits: _state.habits.where((h) => h.id != habitId).toList(),
    );
    return _state;
  }

  @override
  Future<PersonalLifeOverviewEntity> addWaterIntake({
    required int amountMl,
    required String label,
  }) async {
    final entry = WaterLogEntryModel(
      id: _uuid.v4(),
      amountMl: amountMl,
      loggedAt: DateTime.now(),
      label: label,
    );
    final updatedLogs = [entry, ..._state.waterIntake.logs];
    final nextMl = _state.waterIntake.currentMl + amountMl;
    _state = _state.copyWith(
      waterIntake: _state.waterIntake.copyWith(
        currentMl: nextMl,
        logs: updatedLogs,
      ),
    );
    return _state;
  }

  @override
  Future<PersonalLifeOverviewEntity> removeWaterLog(String logId) async {
    final target = _state.waterIntake.logs
        .where((log) => log.id == logId)
        .toList();
    if (target.isEmpty) return _state;

    final removedMl = target.first.amountMl;
    final remainingLogs = _state.waterIntake.logs
        .where((log) => log.id != logId)
        .toList();
    final nextMl = (_state.waterIntake.currentMl - removedMl).clamp(0, 20000);
    _state = _state.copyWith(
      waterIntake: _state.waterIntake.copyWith(
        currentMl: nextMl,
        logs: remainingLogs,
      ),
    );
    return _state;
  }

  @override
  Future<PersonalLifeOverviewEntity> updateWaterGoal(int goalMl) async {
    _state = _state.copyWith(
      waterIntake: _state.waterIntake.copyWith(goalMl: goalMl.clamp(500, 8000)),
    );
    return _state;
  }

  @override
  Future<PersonalLifeOverviewEntity> addDiaryEntry({
    required String title,
    required String content,
    required DiaryMood mood,
  }) async {
    final entry = DiaryEntryModel(
      id: _uuid.v4(),
      title: title.trim(),
      content: content.trim(),
      mood: mood,
      createdAt: DateTime.now(),
    );
    _state = _state.copyWith(diaryEntries: [entry, ..._state.diaryEntries]);
    return _state;
  }

  @override
  Future<PersonalLifeOverviewEntity> deleteDiaryEntry(String entryId) async {
    _state = _state.copyWith(
      diaryEntries: _state.diaryEntries.where((e) => e.id != entryId).toList(),
    );
    return _state;
  }

  @override
  Future<PersonalLifeOverviewEntity> addTimeMark({
    required String title,
    required String category,
    required String note,
  }) async {
    final mark = TimeMarkModel(
      id: _uuid.v4(),
      title: title.trim(),
      category: category,
      timestamp: DateTime.now(),
      note: note.trim(),
    );
    _state = _state.copyWith(timeMarks: [mark, ..._state.timeMarks]);
    return _state;
  }

  @override
  Future<PersonalLifeOverviewEntity> deleteTimeMark(String timeMarkId) async {
    _state = _state.copyWith(
      timeMarks: _state.timeMarks.where((m) => m.id != timeMarkId).toList(),
    );
    return _state;
  }

  @override
  Future<PersonalLifeOverviewEntity> checkInTodayStreak() async {
    if (_state.streak.checkedInToday) return _state;
    final nextCurrent = _state.streak.currentStreakDays + 1;
    final nextLongest = nextCurrent > _state.streak.longestStreakDays
        ? nextCurrent
        : _state.streak.longestStreakDays;
    final weekdayIndex = (DateTime.now().weekday - 1).clamp(0, 6);
    final updatedWeek = List<bool>.from(_state.streak.currentWeekActivity);
    if (updatedWeek.length == 7) {
      updatedWeek[weekdayIndex] = true;
    }

    _state = _state.copyWith(
      streak: _state.streak.copyWith(
        currentStreakDays: nextCurrent,
        longestStreakDays: nextLongest,
        checkedInToday: true,
        currentWeekActivity: updatedWeek,
      ),
    );
    return _state;
  }

  @override
  Future<PersonalLifeOverviewEntity> updateFocusTaskLimit(int limit) async {
    _state = _state.copyWith(focusTaskLimit: limit.clamp(2, 10));
    return _state;
  }
}
