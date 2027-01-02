import 'package:bizos/features/habits/domain/entities/habit_level_entity.dart';
import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

enum HabitFrequencyType {
  daily,
  weekly,
  custom;

  String get dbValue => name;

  String get label {
    switch (this) {
      case HabitFrequencyType.daily:
        return 'Daily';
      case HabitFrequencyType.weekly:
        return 'Weekly';
      case HabitFrequencyType.custom:
        return 'Custom';
    }
  }

  static HabitFrequencyType fromDb(String? raw) {
    switch ((raw ?? '').trim().toLowerCase()) {
      case 'weekly':
        return HabitFrequencyType.weekly;
      case 'custom':
        return HabitFrequencyType.custom;
      case 'daily':
      default:
        return HabitFrequencyType.daily;
    }
  }
}

class PersonalHabitCompletionEntity extends Equatable {
  final String id;
  final String habitId;
  final String ownerId;
  final DateTime completedOn;
  final int durationMinutes;
  final int xpEarned;
  final DateTime createdAt;

  const PersonalHabitCompletionEntity({
    required this.id,
    required this.habitId,
    required this.ownerId,
    required this.completedOn,
    this.durationMinutes = 0,
    this.xpEarned = 50,
    required this.createdAt,
  });

  String get dateKey => DateFormat('yyyy-MM-dd').format(completedOn);

  @override
  List<Object?> get props => [
    id,
    habitId,
    ownerId,
    dateKey,
    durationMinutes,
    xpEarned,
  ];
}

class PersonalHabitEntity extends Equatable {
  final String id;
  final String ownerId;
  final String name;
  final String iconKey;
  final String colorHex;
  final HabitFrequencyType frequencyType;
  final List<int> scheduledDays; // ISO weekday: 1 = Mon .. 7 = Sun
  final String? targetLabel;
  final int? targetMinutes;
  final DateTime startDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  const PersonalHabitEntity({
    required this.id,
    required this.ownerId,
    required this.name,
    this.iconKey = 'book',
    this.colorHex = '#4CAF50',
    this.frequencyType = HabitFrequencyType.daily,
    this.scheduledDays = const [1, 2, 3, 4, 5, 6, 7],
    this.targetLabel,
    this.targetMinutes,
    required this.startDate,
    required this.createdAt,
    required this.updatedAt,
  });

  static const List<String> shortWeekdayNames = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  bool isScheduledOn(DateTime date) {
    final normalizedDate = DateTime(date.year, date.month, date.day);
    final normalizedStart = DateTime(
      startDate.year,
      startDate.month,
      startDate.day,
    );
    if (normalizedDate.isBefore(normalizedStart)) {
      return false;
    }
    if (frequencyType == HabitFrequencyType.daily) return true;
    return scheduledDays.contains(normalizedDate.weekday);
  }

  bool isScheduledOnWeekday(int weekday) {
    if (frequencyType == HabitFrequencyType.daily) return true;
    return scheduledDays.contains(weekday);
  }

  String get daysSummaryLabel {
    final sorted = [...scheduledDays]..sort();
    if (frequencyType == HabitFrequencyType.daily || sorted.length >= 7) {
      return 'Daily';
    }
    if (sorted.length == 5 &&
        sorted[0] == 1 &&
        sorted[1] == 2 &&
        sorted[2] == 3 &&
        sorted[3] == 4 &&
        sorted[4] == 5) {
      return 'Mon – Fri';
    }
    if (sorted.length == 2 && sorted[0] == 6 && sorted[1] == 7) {
      return 'Sat – Sun';
    }
    return sorted
        .where((d) => d >= 1 && d <= 7)
        .map((d) => shortWeekdayNames[d - 1])
        .join(', ');
  }

  String get compactScheduleLabel {
    final sorted = [...scheduledDays]..sort();
    if (frequencyType == HabitFrequencyType.daily || sorted.length >= 7) {
      return 'Daily';
    }
    return '${sorted.length} days/week';
  }

  String get scheduleAndTargetSubtitle {
    final base = daysSummaryLabel;
    final cleanTarget = targetLabel?.trim() ?? '';
    if (cleanTarget.isEmpty) return base;
    return '$base · $cleanTarget';
  }

  String get compactScheduleAndTargetSubtitle {
    final base = compactScheduleLabel;
    final cleanTarget = targetLabel?.trim() ?? '';
    if (cleanTarget.isEmpty) return base;
    return '$base · $cleanTarget';
  }

  static int? parseTargetMinutes(String? target) {
    if (target == null) return null;
    final raw = target.trim().toLowerCase();
    if (raw.isEmpty) return null;
    final hrMatch = RegExp(r'^(\d+(?:\.\d+)?)\s*(?:h|hr|hrs|hour|hours)\b')
        .firstMatch(raw);
    if (hrMatch != null) {
      final val = double.tryParse(hrMatch.group(1) ?? '');
      if (val != null) return (val * 60).round().clamp(0, 1440);
    }
    final minMatch = RegExp(r'^(\d+)\s*(?:m|min|mins|minute|minutes)\b')
        .firstMatch(raw);
    if (minMatch != null) {
      final val = int.tryParse(minMatch.group(1) ?? '');
      if (val != null) return val.clamp(0, 1440);
    }
    return null;
  }

  @override
  List<Object?> get props => [
    id,
    ownerId,
    name,
    iconKey,
    colorHex,
    frequencyType,
    scheduledDays,
    targetLabel,
    targetMinutes,
    startDate,
    updatedAt,
  ];
}

class HabitComputedStats extends Equatable {
  final PersonalHabitEntity habit;
  final bool isCompletedToday;
  final bool isScheduledToday;
  final int currentStreak;
  final int longestStreak;
  final int totalCompletions;
  final int totalMinutes;
  final int totalXp;
  final HabitLevelConfig levelConfig;
  final double completionRate; // 0.0 .. 1.0 (overall / 30d window)
  final int completedDaysWindow;
  final int scheduledDaysWindow;
  final double thisMonthRate; // 0.0 .. 1.0
  final int thisWeekCompleted;
  final int thisWeekScheduled;
  final List<bool> thisWeekDaysCompleted; // Mon..Sun (length 7)
  final Set<String> completedDateKeys; // yyyy-MM-dd

  const HabitComputedStats({
    required this.habit,
    required this.isCompletedToday,
    required this.isScheduledToday,
    required this.currentStreak,
    required this.longestStreak,
    required this.totalCompletions,
    required this.totalMinutes,
    required this.totalXp,
    required this.levelConfig,
    required this.completionRate,
    required this.completedDaysWindow,
    required this.scheduledDaysWindow,
    required this.thisMonthRate,
    required this.thisWeekCompleted,
    required this.thisWeekScheduled,
    required this.thisWeekDaysCompleted,
    required this.completedDateKeys,
  });

  int get completionPercent => (completionRate * 100).round().clamp(0, 100);
  int get thisMonthPercent => (thisMonthRate * 100).round().clamp(0, 100);

  /// Only Level 1 (Starter: < 300 XP and < 3 active streak days) habits can be deleted.
  bool get canDelete => levelConfig.level <= 1;

  @override
  List<Object?> get props => [
    habit,
    isCompletedToday,
    isScheduledToday,
    currentStreak,
    longestStreak,
    totalCompletions,
    totalMinutes,
    totalXp,
    levelConfig,
    completionRate,
    thisMonthRate,
    thisWeekCompleted,
    thisWeekScheduled,
    thisWeekDaysCompleted,
    completedDateKeys,
  ];
}

class HabitsDashboardSnapshot extends Equatable {
  final List<HabitComputedStats> habits;
  final List<PersonalHabitCompletionEntity> completions;
  final int overallCurrentStreak;
  final int overallLongestStreak;
  final int activeConsistencyDays;
  final int totalXp;
  final HabitLevelConfig overallLevel;
  final double overallCompletionRate; // 0.0 .. 1.0
  final int completedTodayCount;
  final int activeTodayCount;
  final List<HabitAchievementBadge> badges;

  const HabitsDashboardSnapshot({
    required this.habits,
    required this.completions,
    required this.overallCurrentStreak,
    required this.overallLongestStreak,
    required this.activeConsistencyDays,
    required this.totalXp,
    required this.overallLevel,
    required this.overallCompletionRate,
    required this.completedTodayCount,
    required this.activeTodayCount,
    required this.badges,
  });

  int get totalHabitsCount => habits.length;
  int get overallCompletionPercent =>
      (overallCompletionRate * 100).round().clamp(0, 100);
  int get unlockedBadgesCount => badges.where((b) => b.isUnlocked).length;

  HabitComputedStats? findHabit(String habitId) {
    for (final item in habits) {
      if (item.habit.id == habitId) return item;
    }
    return null;
  }

  @override
  List<Object?> get props => [
    habits,
    completions,
    overallCurrentStreak,
    overallLongestStreak,
    activeConsistencyDays,
    totalXp,
    overallLevel,
    overallCompletionRate,
    completedTodayCount,
    activeTodayCount,
    badges,
  ];
}
