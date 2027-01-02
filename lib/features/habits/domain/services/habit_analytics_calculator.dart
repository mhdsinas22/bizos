import 'package:bizos/features/habits/domain/entities/habit_level_entity.dart';
import 'package:bizos/features/habits/domain/entities/personal_habit_entity.dart';
import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

enum HabitInsightsPeriod {
  thisWeek,
  thisMonth,
  last3Months,
  thisYear;

  String get label {
    switch (this) {
      case HabitInsightsPeriod.thisWeek:
        return 'This Week';
      case HabitInsightsPeriod.thisMonth:
        return 'This Month';
      case HabitInsightsPeriod.last3Months:
        return 'Last 3 Months';
      case HabitInsightsPeriod.thisYear:
        return 'This Year';
    }
  }
}

enum HabitProgressScale { week, month, year }

class HabitChartBarPoint extends Equatable {
  final String label;
  final double ratio; // 0.0 .. 1.0

  const HabitChartBarPoint({required this.label, required this.ratio});

  @override
  List<Object?> get props => [label, ratio];
}

class HabitInsightsReport extends Equatable {
  final HabitInsightsPeriod period;
  final double completionRate; // 0.0 .. 1.0
  final int completedSessions;
  final int scheduledSessions;
  final int trendDeltaPercent;
  final List<HabitChartBarPoint> trendPoints;
  final List<MapEntry<HabitComputedStats, double>> habitPerformances;
  final int longestStreak;
  final HabitComputedStats? mostConsistentHabit;
  final double mostConsistentRate;

  const HabitInsightsReport({
    required this.period,
    required this.completionRate,
    required this.completedSessions,
    required this.scheduledSessions,
    required this.trendDeltaPercent,
    required this.trendPoints,
    required this.habitPerformances,
    required this.longestStreak,
    required this.mostConsistentHabit,
    required this.mostConsistentRate,
  });

  int get completionPercent => (completionRate * 100).round().clamp(0, 100);
  int get mostConsistentPercent =>
      (mostConsistentRate * 100).round().clamp(0, 100);

  @override
  List<Object?> get props => [
    period,
    completionRate,
    completedSessions,
    scheduledSessions,
    trendDeltaPercent,
    trendPoints,
    longestStreak,
    mostConsistentHabit,
  ];
}

class HabitStreakRun extends Equatable {
  final DateTime startDate;
  final DateTime endDate;
  final int days;
  final bool isActive;

  const HabitStreakRun({
    required this.startDate,
    required this.endDate,
    required this.days,
    required this.isActive,
  });

  @override
  List<Object?> get props => [startDate, endDate, days, isActive];
}

class HabitPeriodRateBreakdown extends Equatable {
  final String label;
  final String windowHint;
  final int completed;
  final int scheduled;
  final double rate;

  const HabitPeriodRateBreakdown({
    required this.label,
    required this.windowHint,
    required this.completed,
    required this.scheduled,
    required this.rate,
  });

  int get percent => (rate * 100).round().clamp(0, 100);

  @override
  List<Object?> get props => [label, completed, scheduled, rate];
}

class HabitWeekdayBreakdown extends Equatable {
  final int weekday; // 1 = Mon .. 7 = Sun
  final String label;
  final bool isScheduledDay;
  final int completed;
  final int scheduled;
  final double rate;

  const HabitWeekdayBreakdown({
    required this.weekday,
    required this.label,
    required this.isScheduledDay,
    required this.completed,
    required this.scheduled,
    required this.rate,
  });

  int get percent => (rate * 100).round().clamp(0, 100);

  @override
  List<Object?> get props => [weekday, completed, scheduled, rate];
}

class SingleHabitInsightDetail extends Equatable {
  final HabitComputedStats stats;

  // Streak details
  final HabitStreakRun? bestStreakRun;
  final List<HabitStreakRun> topStreakRuns;
  final int daysToNewRecord;
  final bool isAtPersonalBest;

  // Completion rate details
  final List<HabitPeriodRateBreakdown> periodRates;
  final List<HabitWeekdayBreakdown> weekdayBreakdowns;
  final HabitWeekdayBreakdown? bestWeekday;

  // Sessions & time details
  final int averageMinutesPerSession;
  final double averageSessionsPerWeek;
  final DateTime? firstCompletedDate;
  final DateTime? lastCompletedDate;
  final List<PersonalHabitCompletionEntity> recentSessions;

  // XP & level details
  final int sessionXp;
  final int streakBonusXp;
  final int averageXpPerSession;
  final int xpToNextLevel;
  final int streakDaysToNextLevel;

  const SingleHabitInsightDetail({
    required this.stats,
    required this.bestStreakRun,
    required this.topStreakRuns,
    required this.daysToNewRecord,
    required this.isAtPersonalBest,
    required this.periodRates,
    required this.weekdayBreakdowns,
    required this.bestWeekday,
    required this.averageMinutesPerSession,
    required this.averageSessionsPerWeek,
    required this.firstCompletedDate,
    required this.lastCompletedDate,
    required this.recentSessions,
    required this.sessionXp,
    required this.streakBonusXp,
    required this.averageXpPerSession,
    required this.xpToNextLevel,
    required this.streakDaysToNextLevel,
  });

  @override
  List<Object?> get props => [
    stats,
    bestStreakRun,
    topStreakRuns,
    daysToNewRecord,
    isAtPersonalBest,
    periodRates,
    weekdayBreakdowns,
    recentSessions,
    sessionXp,
    streakBonusXp,
  ];
}

class HabitAnalyticsCalculator {
  const HabitAnalyticsCalculator._();

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static String _key(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  static HabitsDashboardSnapshot buildSnapshot({
    required List<PersonalHabitEntity> habits,
    required List<PersonalHabitCompletionEntity> completions,
    DateTime? referenceDate,
  }) {
    final today = _dateOnly(referenceDate ?? DateTime.now());
    final todayKey = _key(today);
    final weekMonday = today.subtract(Duration(days: today.weekday - 1));
    final monthStart = DateTime(today.year, today.month, 1);

    final byHabit = <String, List<PersonalHabitCompletionEntity>>{};
    final allActiveDates = <DateTime>{};

    for (final c in completions) {
      final d = _dateOnly(c.completedOn);
      if (!d.isAfter(today)) {
        allActiveDates.add(d);
      }
      byHabit.putIfAbsent(c.habitId, () => []).add(c);
    }

    final habitStats = <HabitComputedStats>[];
    int totalCompletedWindow = 0;
    int totalScheduledWindow = 0;
    int sumHabitXp = 0;

    for (final habit in habits) {
      final habitLogs = byHabit[habit.id] ?? const [];
      final completedDates = <DateTime>{};
      final completedKeys = <String>{};
      int totalMinutes = 0;
      int rawXp = 0;

      DateTime effectiveStart = _dateOnly(habit.startDate);
      for (final log in habitLogs) {
        final d = _dateOnly(log.completedOn);
        completedDates.add(d);
        completedKeys.add(_key(d));
        if (d.isBefore(effectiveStart)) {
          effectiveStart = d;
        }
        final mins = log.durationMinutes > 0
            ? log.durationMinutes
            : (habit.targetMinutes ?? 0);
        totalMinutes += mins;
        rawXp += log.xpEarned > 0 ? log.xpEarned : 50;
      }

      final isCompletedToday = completedKeys.contains(todayKey);
      final isScheduledToday =
          habit.frequencyType == HabitFrequencyType.daily ||
          habit.scheduledDays.contains(today.weekday);

      // Compute current & longest streak across scheduled days (plus bonus check-ins)
      final streaks = _computeHabitStreaks(
        habit: habit,
        effectiveStart: effectiveStart,
        today: today,
        completedDates: completedDates,
      );
      final currentStreak = streaks.$1;
      final longestStreak = streaks.$2;

      // 30-day rolling window (from max(effectiveStart, today - 29 days) .. today)
      final windowStartCandidate = today.subtract(const Duration(days: 29));
      final windowStart = effectiveStart.isAfter(windowStartCandidate)
          ? effectiveStart
          : windowStartCandidate;

      int schedWindow = 0;
      int compWindow = 0;
      if (!windowStart.isAfter(today)) {
        for (
          DateTime cursor = windowStart;
          !cursor.isAfter(today);
          cursor = cursor.add(const Duration(days: 1))
        ) {
          final scheduled =
              habit.frequencyType == HabitFrequencyType.daily ||
              habit.scheduledDays.contains(cursor.weekday);
          final done = completedDates.contains(cursor);
          if (scheduled) {
            schedWindow++;
            if (done) compWindow++;
          } else if (done) {
            compWindow++;
            schedWindow++;
          }
        }
      }
      final rate = schedWindow > 0
          ? (compWindow / schedWindow).clamp(0.0, 1.0)
          : (completedDates.isNotEmpty ? 1.0 : 0.0);

      totalCompletedWindow += compWindow;
      totalScheduledWindow += schedWindow;

      // This month rate
      final mStart = effectiveStart.isAfter(monthStart)
          ? effectiveStart
          : monthStart;
      int mSched = 0;
      int mComp = 0;
      if (!mStart.isAfter(today)) {
        for (
          DateTime cursor = mStart;
          !cursor.isAfter(today);
          cursor = cursor.add(const Duration(days: 1))
        ) {
          final scheduled =
              habit.frequencyType == HabitFrequencyType.daily ||
              habit.scheduledDays.contains(cursor.weekday);
          final done = completedDates.contains(cursor);
          if (scheduled) {
            mSched++;
            if (done) mComp++;
          } else if (done) {
            mSched++;
            mComp++;
          }
        }
      }
      final monthRate = mSched > 0 ? (mComp / mSched).clamp(0.0, 1.0) : 0.0;

      // This week strip (Mon..Sun)
      final weekCompletedFlags = List<bool>.filled(7, false);
      int weekComp = 0;
      int weekSched = 0;
      for (int i = 0; i < 7; i++) {
        final day = weekMonday.add(Duration(days: i));
        final done = completedDates.contains(day);
        weekCompletedFlags[i] = done;
        final scheduled =
            habit.frequencyType == HabitFrequencyType.daily ||
            habit.scheduledDays.contains(day.weekday);
        if (scheduled) {
          weekSched++;
          if (done) weekComp++;
        } else if (done) {
          weekComp++;
        }
      }
      if (weekSched == 0) {
        weekSched = habit.scheduledDays.length.clamp(1, 7);
      }

      final habitXp = rawXp + (currentStreak * 25);
      sumHabitXp += habitXp;

      final levelByXp = HabitLevelConfig.fromXp(habitXp);
      final levelByStreak = HabitLevelConfig.fromActiveDays(currentStreak);
      final habitLevel = levelByStreak.level > levelByXp.level
          ? levelByStreak
          : levelByXp;

      habitStats.add(
        HabitComputedStats(
          habit: habit,
          isCompletedToday: isCompletedToday,
          isScheduledToday: isScheduledToday,
          currentStreak: currentStreak,
          longestStreak: longestStreak,
          totalCompletions: habitLogs.length,
          totalMinutes: totalMinutes,
          totalXp: habitXp,
          levelConfig: habitLevel,
          completionRate: rate,
          completedDaysWindow: compWindow,
          scheduledDaysWindow: schedWindow,
          thisMonthRate: monthRate,
          thisWeekCompleted: weekComp,
          thisWeekScheduled: weekSched,
          thisWeekDaysCompleted: weekCompletedFlags,
          completedDateKeys: completedKeys,
        ),
      );
    }

    final overallStreaks = _computeOverallStreaks(
      activeDates: allActiveDates,
      today: today,
    );
    final overallCurrentStreak = overallStreaks.$1;
    final overallLongestStreak = overallStreaks.$2;

    final activeDays = allActiveDates.length > overallCurrentStreak
        ? allActiveDates.length
        : overallCurrentStreak;
    final overallLevel = HabitLevelConfig.fromActiveDays(activeDays);
    final overallCompletionRate = totalScheduledWindow > 0
        ? (totalCompletedWindow / totalScheduledWindow).clamp(0.0, 1.0)
        : 0.0;

    final completedTodayCount = habitStats
        .where((h) => h.isCompletedToday)
        .length;
    final activeTodayCount = habitStats
        .where((h) => !h.isCompletedToday)
        .length;

    final totalCompletionsCount = completions.length;
    final hasPerfectDay =
        habitStats.isNotEmpty &&
        habitStats
            .where((h) => h.isScheduledToday)
            .every((h) => h.isCompletedToday) &&
        habitStats.any((h) => h.isScheduledToday);

    final badges = _buildAchievementBadges(
      habitsCount: habitStats.length,
      totalCompletions: totalCompletionsCount,
      overallLongestStreak: overallLongestStreak,
      overallLevel: overallLevel.level,
      hasPerfectDay: hasPerfectDay,
    );

    return HabitsDashboardSnapshot(
      habits: habitStats,
      completions: completions,
      overallCurrentStreak: overallCurrentStreak,
      overallLongestStreak: overallLongestStreak,
      activeConsistencyDays: activeDays,
      totalXp: sumHabitXp,
      overallLevel: overallLevel,
      overallCompletionRate: overallCompletionRate,
      completedTodayCount: completedTodayCount,
      activeTodayCount: activeTodayCount,
      badges: badges,
    );
  }

  static (int, int) _computeHabitStreaks({
    required PersonalHabitEntity habit,
    required DateTime effectiveStart,
    required DateTime today,
    required Set<DateTime> completedDates,
  }) {
    if (completedDates.isEmpty) return (0, 0);

    bool isSched(DateTime d) =>
        habit.frequencyType == HabitFrequencyType.daily ||
        habit.scheduledDays.contains(d.weekday);

    // Longest streak across history
    int running = 0;
    int longest = 0;
    final earliest = completedDates.reduce((a, b) => a.isBefore(b) ? a : b);
    final startScan = earliest.isBefore(effectiveStart)
        ? earliest
        : effectiveStart;

    for (
      DateTime cursor = startScan;
      !cursor.isAfter(today);
      cursor = cursor.add(const Duration(days: 1))
    ) {
      final done = completedDates.contains(cursor);
      final scheduled = isSched(cursor);
      if (done) {
        running++;
        if (running > longest) longest = running;
      } else if (scheduled && cursor.isBefore(today)) {
        running = 0;
      }
    }

    // Current streak scanning backwards from today
    int current = 0;
    for (
      DateTime cursor = today;
      !cursor.isBefore(startScan);
      cursor = cursor.subtract(const Duration(days: 1))
    ) {
      final done = completedDates.contains(cursor);
      final scheduled = isSched(cursor);
      if (done) {
        current++;
      } else if (cursor == today) {
        // Not completed yet today — keep scanning from yesterday
        continue;
      } else if (scheduled) {
        break;
      }
    }

    if (current > longest) longest = current;
    return (current, longest);
  }

  static (int, int) _computeOverallStreaks({
    required Set<DateTime> activeDates,
    required DateTime today,
  }) {
    if (activeDates.isEmpty) return (0, 0);

    final sorted = activeDates.toList()..sort();
    int longest = 1;
    int running = 1;
    for (int i = 1; i < sorted.length; i++) {
      final diff = sorted[i].difference(sorted[i - 1]).inDays;
      if (diff == 1) {
        running++;
        if (running > longest) longest = running;
      } else if (diff > 1) {
        running = 1;
      }
    }

    int current = 0;
    DateTime cursor = activeDates.contains(today)
        ? today
        : today.subtract(const Duration(days: 1));
    while (activeDates.contains(cursor)) {
      current++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    if (current > longest) longest = current;
    return (current, longest);
  }

  static List<HabitAchievementBadge> _buildAchievementBadges({
    required int habitsCount,
    required int totalCompletions,
    required int overallLongestStreak,
    required int overallLevel,
    required bool hasPerfectDay,
  }) {
    return [
      HabitAchievementBadge(
        id: 'first_habit',
        title: 'Habit Architect',
        description: 'Created your very first habit.',
        icon: Icons.flag_rounded,
        color: const Color(0xFF4CAF50),
        isUnlocked: habitsCount >= 1,
      ),
      HabitAchievementBadge(
        id: 'first_checkin',
        title: 'First Check-In',
        description: 'Completed your first habit session.',
        icon: Icons.check_circle_rounded,
        color: const Color(0xFF10B981),
        isUnlocked: totalCompletions >= 1,
      ),
      HabitAchievementBadge(
        id: 'streak_3',
        title: '3-Day Spark',
        description: 'Maintained a 3-day consistency streak.',
        icon: Icons.bolt_rounded,
        color: const Color(0xFFF59E0B),
        isUnlocked: overallLongestStreak >= 3,
      ),
      HabitAchievementBadge(
        id: 'routine_builder',
        title: 'Routine Builder',
        description: 'Built 3 or more active habits.',
        icon: Icons.layers_rounded,
        color: const Color(0xFF0EA5E9),
        isUnlocked: habitsCount >= 3,
      ),
      HabitAchievementBadge(
        id: 'streak_7',
        title: '7-Day Warrior',
        description: 'Reached a full 7-day habit streak.',
        icon: Icons.local_fire_department_rounded,
        color: const Color(0xFFF97316),
        isUnlocked: overallLongestStreak >= 7,
      ),
      HabitAchievementBadge(
        id: 'perfect_day',
        title: 'Perfect Day',
        description: 'Completed all scheduled habits today.',
        icon: Icons.stars_rounded,
        color: const Color(0xFF8B5CF6),
        isUnlocked: hasPerfectDay,
      ),
      HabitAchievementBadge(
        id: 'streak_14',
        title: 'Two-Week Focus',
        description: 'Maintained a 14-day overall streak.',
        icon: Icons.workspace_premium_rounded,
        color: const Color(0xFF6366F1),
        isUnlocked: overallLongestStreak >= 14,
      ),
      HabitAchievementBadge(
        id: 'completions_25',
        title: '25 Milestones',
        description: 'Logged 25 total habit completions.',
        icon: Icons.emoji_events_rounded,
        color: const Color(0xFFEAB308),
        isUnlocked: totalCompletions >= 25,
      ),
      HabitAchievementBadge(
        id: 'level_4',
        title: 'Disciplined Mind',
        description: 'Unlocked Habit Level 4 (Disciplined).',
        icon: Icons.military_tech_rounded,
        color: const Color(0xFFA855F7),
        isUnlocked: overallLevel >= 4,
      ),
      HabitAchievementBadge(
        id: 'streak_30',
        title: '30-Day Unstoppable',
        description: 'Maintained a 30-day habit streak.',
        icon: Icons.diamond_rounded,
        color: const Color(0xFFEC4899),
        isUnlocked: overallLongestStreak >= 30,
      ),
    ];
  }

  /// Builds bar chart points for an individual habit (Week / Month / Year).
  static List<HabitChartBarPoint> buildHabitProgressBars({
    required HabitComputedStats stats,
    required HabitProgressScale scale,
    DateTime? referenceDate,
  }) {
    final today = _dateOnly(referenceDate ?? DateTime.now());
    final habit = stats.habit;
    final keys = stats.completedDateKeys;

    bool isSched(DateTime d) =>
        habit.frequencyType == HabitFrequencyType.daily ||
        habit.scheduledDays.contains(d.weekday);

    switch (scale) {
      case HabitProgressScale.week:
        final monday = today.subtract(Duration(days: today.weekday - 1));
        return List.generate(7, (index) {
          final d = monday.add(Duration(days: index));
          final done = keys.contains(_key(d));
          final scheduled = isSched(d);
          final ratio = done ? 1.0 : (scheduled ? 0.08 : 0.0);
          return HabitChartBarPoint(
            label: PersonalHabitEntity.shortWeekdayNames[index],
            ratio: ratio,
          );
        });

      case HabitProgressScale.month:
        final firstOfMonth = DateTime(today.year, today.month, 1);
        final daysInMonth = DateTime(today.year, today.month + 1, 0).day;
        final buckets = <(int, int, String)>[
          (1, 7, 'W1'),
          (8, 14, 'W2'),
          (15, 21, 'W3'),
          (22, daysInMonth, 'W4'),
        ];
        return buckets.map((b) {
          int sched = 0;
          int comp = 0;
          for (int dayNum = b.$1; dayNum <= b.$2; dayNum++) {
            final d = DateTime(firstOfMonth.year, firstOfMonth.month, dayNum);
            if (d.isAfter(today)) break;
            final done = keys.contains(_key(d));
            if (isSched(d)) {
              sched++;
              if (done) comp++;
            } else if (done) {
              sched++;
              comp++;
            }
          }
          final ratio = sched > 0 ? (comp / sched).clamp(0.0, 1.0) : 0.0;
          return HabitChartBarPoint(label: b.$3, ratio: ratio);
        }).toList();

      case HabitProgressScale.year:
        const months = [
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
          'Sep',
          'Oct',
          'Nov',
          'Dec',
        ];
        // Show 6 recent/current year months ending at current month (or Jan..Jun if early in year)
        final endMonth = today.month < 6 ? 6 : today.month;
        final startMonth = endMonth - 5;
        final points = <HabitChartBarPoint>[];
        for (int m = startMonth; m <= endMonth; m++) {
          final daysInM = DateTime(today.year, m + 1, 0).day;
          int sched = 0;
          int comp = 0;
          for (int dayNum = 1; dayNum <= daysInM; dayNum++) {
            final d = DateTime(today.year, m, dayNum);
            if (d.isAfter(today)) break;
            final done = keys.contains(_key(d));
            if (isSched(d)) {
              sched++;
              if (done) comp++;
            } else if (done) {
              sched++;
              comp++;
            }
          }
          final ratio = sched > 0 ? (comp / sched).clamp(0.0, 1.0) : 0.0;
          points.add(HabitChartBarPoint(label: months[m - 1], ratio: ratio));
        }
        return points;
    }
  }

  /// Builds dynamic Insights screen report for the selected time range.
  static HabitInsightsReport buildInsightsReport({
    required HabitsDashboardSnapshot snapshot,
    required HabitInsightsPeriod period,
    DateTime? referenceDate,
  }) {
    final today = _dateOnly(referenceDate ?? DateTime.now());
    late DateTime rangeStart;
    late DateTime prevStart;
    late DateTime prevEnd;

    switch (period) {
      case HabitInsightsPeriod.thisWeek:
        rangeStart = today.subtract(Duration(days: today.weekday - 1));
        prevEnd = rangeStart.subtract(const Duration(days: 1));
        prevStart = prevEnd.subtract(const Duration(days: 6));
        break;
      case HabitInsightsPeriod.thisMonth:
        rangeStart = DateTime(today.year, today.month, 1);
        prevEnd = rangeStart.subtract(const Duration(days: 1));
        prevStart = DateTime(prevEnd.year, prevEnd.month, 1);
        break;
      case HabitInsightsPeriod.last3Months:
        rangeStart = DateTime(today.year, today.month - 2, 1);
        prevEnd = rangeStart.subtract(const Duration(days: 1));
        prevStart = DateTime(prevEnd.year, prevEnd.month - 2, 1);
        break;
      case HabitInsightsPeriod.thisYear:
        rangeStart = DateTime(today.year, 1, 1);
        prevEnd = DateTime(today.year - 1, 12, 31);
        prevStart = DateTime(today.year - 1, 1, 1);
        break;
    }

    int totalComp = 0;
    int totalSched = 0;
    final perHabitRates = <MapEntry<HabitComputedStats, double>>[];
    HabitComputedStats? bestHabit;
    double bestHabitRate = -1.0;

    for (final hStats in snapshot.habits) {
      final res = _countHabitRange(
        stats: hStats,
        start: rangeStart,
        end: today,
      );
      totalComp += res.$1;
      totalSched += res.$2;
      final hRate = res.$2 > 0
          ? (res.$1 / res.$2).clamp(0.0, 1.0)
          : hStats.completionRate;
      perHabitRates.add(MapEntry(hStats, hRate));
      if (hRate > bestHabitRate) {
        bestHabitRate = hRate;
        bestHabit = hStats;
      }
    }

    final currentRate = totalSched > 0
        ? (totalComp / totalSched).clamp(0.0, 1.0)
        : 0.0;

    // Previous period comparison for trend badge
    int prevComp = 0;
    int prevSched = 0;
    for (final hStats in snapshot.habits) {
      final res = _countHabitRange(
        stats: hStats,
        start: prevStart,
        end: prevEnd,
      );
      prevComp += res.$1;
      prevSched += res.$2;
    }
    final prevRate = prevSched > 0 ? (prevComp / prevSched).clamp(0.0, 1.0) : 0.0;
    final deltaPercent = prevSched > 0
        ? ((currentRate - prevRate) * 100).round()
        : (currentRate * 100).round();

    // Build 7 smooth trend points across [rangeStart .. endOfPeriod]
    final trendPoints = _buildTrendPoints(
      snapshot: snapshot,
      period: period,
      rangeStart: rangeStart,
      today: today,
    );

    int maxHabitLongest = snapshot.overallLongestStreak;
    for (final h in snapshot.habits) {
      if (h.longestStreak > maxHabitLongest) {
        maxHabitLongest = h.longestStreak;
      }
    }

    return HabitInsightsReport(
      period: period,
      completionRate: currentRate,
      completedSessions: totalComp,
      scheduledSessions: totalSched,
      trendDeltaPercent: deltaPercent,
      trendPoints: trendPoints,
      habitPerformances: perHabitRates,
      longestStreak: maxHabitLongest,
      mostConsistentHabit: bestHabit,
      mostConsistentRate: bestHabitRate < 0 ? 0.0 : bestHabitRate,
    );
  }

  static (int, int) _countHabitRange({
    required HabitComputedStats stats,
    required DateTime start,
    required DateTime end,
  }) {
    if (start.isAfter(end)) return (0, 0);
    final habit = stats.habit;
    final habitStart = _dateOnly(habit.startDate);
    DateTime effectiveStart = habitStart;
    for (final key in stats.completedDateKeys) {
      final parsed = DateTime.tryParse(key);
      if (parsed != null && parsed.isBefore(effectiveStart)) {
        effectiveStart = _dateOnly(parsed);
      }
    }
    final actualStart = effectiveStart.isAfter(start) ? effectiveStart : start;
    if (actualStart.isAfter(end)) return (0, 0);

    int comp = 0;
    int sched = 0;
    for (
      DateTime d = actualStart;
      !d.isAfter(end);
      d = d.add(const Duration(days: 1))
    ) {
      final done = stats.completedDateKeys.contains(_key(d));
      final scheduled =
          habit.frequencyType == HabitFrequencyType.daily ||
          habit.scheduledDays.contains(d.weekday);
      if (scheduled) {
        sched++;
        if (done) comp++;
      } else if (done) {
        sched++;
        comp++;
      }
    }
    return (comp, sched);
  }

  static List<HabitChartBarPoint> _buildTrendPoints({
    required HabitsDashboardSnapshot snapshot,
    required HabitInsightsPeriod period,
    required DateTime rangeStart,
    required DateTime today,
  }) {
    if (period == HabitInsightsPeriod.thisWeek) {
      return List.generate(7, (i) {
        final d = rangeStart.add(Duration(days: i));
        final ratio = d.isAfter(today)
            ? 0.0
            : _dailyOverallRate(snapshot, d, d);
        return HabitChartBarPoint(
          label: PersonalHabitEntity.shortWeekdayNames[i],
          ratio: ratio,
        );
      });
    }

    if (period == HabitInsightsPeriod.thisMonth) {
      final monthAbbr = DateFormat('MMM').format(today);
      final daysInMonth = DateTime(today.year, today.month + 1, 0).day;
      final anchors = [1, 5, 10, 15, 20, 25, daysInMonth];
      final points = <HabitChartBarPoint>[];
      int prevDay = 1;
      for (int idx = 0; idx < anchors.length; idx++) {
        final dayNum = anchors[idx];
        final bucketStart = DateTime(today.year, today.month, prevDay);
        final bucketEnd = DateTime(today.year, today.month, dayNum);
        final clampedEnd = bucketEnd.isAfter(today) ? today : bucketEnd;
        final ratio = bucketStart.isAfter(today)
            ? 0.0
            : _dailyOverallRate(snapshot, bucketStart, clampedEnd);
        points.add(
          HabitChartBarPoint(
            label: idx == 0 ? '$monthAbbr 1' : '$dayNum',
            ratio: ratio,
          ),
        );
        prevDay = (dayNum + 1).clamp(1, daysInMonth);
      }
      return points;
    }

    // Last 3 Months or This Year: 6 equal time buckets
    final totalDays = today.difference(rangeStart).inDays + 1;
    final bucketCount = 6;
    final step = (totalDays / bucketCount).ceil().clamp(1, 366);
    final points = <HabitChartBarPoint>[];
    for (int i = 0; i < bucketCount; i++) {
      final bStart = rangeStart.add(Duration(days: i * step));
      if (bStart.isAfter(today)) break;
      final bEndCandidate = bStart.add(Duration(days: step - 1));
      final bEnd = bEndCandidate.isAfter(today) ? today : bEndCandidate;
      points.add(
        HabitChartBarPoint(
          label: DateFormat('MMM d').format(bEnd),
          ratio: _dailyOverallRate(snapshot, bStart, bEnd),
        ),
      );
    }
    return points;
  }

  static double _dailyOverallRate(
    HabitsDashboardSnapshot snapshot,
    DateTime start,
    DateTime end,
  ) {
    if (snapshot.habits.isEmpty || start.isAfter(end)) return 0.0;
    int comp = 0;
    int sched = 0;
    for (final h in snapshot.habits) {
      final r = _countHabitRange(stats: h, start: start, end: end);
      comp += r.$1;
      sched += r.$2;
    }
    if (sched == 0) return 0.0;
    return (comp / sched).clamp(0.0, 1.0);
  }

  /// Builds detailed breakdown metrics for a single habit's Insights drill-down
  /// (Longest Streak, Completion Rate, Total Sessions / Time, and XP Earned).
  static SingleHabitInsightDetail buildSingleHabitInsightDetail({
    required HabitComputedStats stats,
    required List<PersonalHabitCompletionEntity> allCompletions,
    DateTime? referenceDate,
  }) {
    final today = _dateOnly(referenceDate ?? DateTime.now());
    final habit = stats.habit;

    final habitLogs = allCompletions
        .where((c) => c.habitId == habit.id)
        .toList()
      ..sort((a, b) {
        final cmp = b.completedOn.compareTo(a.completedOn);
        if (cmp != 0) return cmp;
        return b.createdAt.compareTo(a.createdAt);
      });

    final completedDates = <DateTime>{};
    DateTime effectiveStart = _dateOnly(habit.startDate);
    DateTime? firstCompleted;
    DateTime? lastCompleted;
    int sessionXp = 0;

    for (final log in habitLogs) {
      final d = _dateOnly(log.completedOn);
      completedDates.add(d);
      if (d.isBefore(effectiveStart)) {
        effectiveStart = d;
      }
      if (firstCompleted == null || d.isBefore(firstCompleted)) {
        firstCompleted = d;
      }
      if (lastCompleted == null || d.isAfter(lastCompleted)) {
        lastCompleted = d;
      }
      sessionXp += log.xpEarned > 0 ? log.xpEarned : 50;
    }

    bool isSched(DateTime d) =>
        habit.frequencyType == HabitFrequencyType.daily ||
        habit.scheduledDays.contains(d.weekday);

    // 1. Streak runs across history
    final streakRuns = <HabitStreakRun>[];
    if (completedDates.isNotEmpty) {
      int running = 0;
      DateTime? runStart;
      DateTime? lastDone;

      for (
        DateTime cursor = effectiveStart;
        !cursor.isAfter(today);
        cursor = cursor.add(const Duration(days: 1))
      ) {
        final done = completedDates.contains(cursor);
        final scheduled = isSched(cursor);
        if (done) {
          runStart ??= cursor;
          running++;
          lastDone = cursor;
        } else if (scheduled && cursor.isBefore(today)) {
          if (running > 0 && runStart != null && lastDone != null) {
            streakRuns.add(
              HabitStreakRun(
                startDate: runStart,
                endDate: lastDone,
                days: running,
                isActive: false,
              ),
            );
          }
          running = 0;
          runStart = null;
          lastDone = null;
        }
      }

      if (running > 0 && runStart != null && lastDone != null) {
        streakRuns.add(
          HabitStreakRun(
            startDate: runStart,
            endDate: lastDone,
            days: running,
            isActive: stats.currentStreak > 0,
          ),
        );
      }
    }

    streakRuns.sort((a, b) {
      final lenCmp = b.days.compareTo(a.days);
      if (lenCmp != 0) return lenCmp;
      return b.endDate.compareTo(a.endDate);
    });

    final bestStreakRun = streakRuns.isNotEmpty ? streakRuns.first : null;
    final topStreakRuns = streakRuns.take(5).toList();
    final isAtPersonalBest =
        stats.longestStreak > 0 && stats.currentStreak >= stats.longestStreak;
    final daysToNewRecord = stats.longestStreak == 0
        ? 1
        : (isAtPersonalBest
              ? 1
              : (stats.longestStreak - stats.currentStreak + 1));

    // 2. Completion Rate period comparisons + weekday consistency
    final weekMonday = today.subtract(Duration(days: today.weekday - 1));
    final monthStart = DateTime(today.year, today.month, 1);

    final weekRange = _countHabitRange(
      stats: stats,
      start: weekMonday,
      end: today,
    );
    final monthRange = _countHabitRange(
      stats: stats,
      start: monthStart,
      end: today,
    );
    final allTimeRange = _countHabitRange(
      stats: stats,
      start: effectiveStart,
      end: today,
    );

    double safeRate((int, int) pair) =>
        pair.$2 > 0 ? (pair.$1 / pair.$2).clamp(0.0, 1.0) : 0.0;

    final periodRates = <HabitPeriodRateBreakdown>[
      HabitPeriodRateBreakdown(
        label: 'This Week',
        windowHint: 'Mon – Today',
        completed: weekRange.$1,
        scheduled: weekRange.$2,
        rate: safeRate(weekRange),
      ),
      HabitPeriodRateBreakdown(
        label: 'This Month',
        windowHint: DateFormat('MMMM yyyy').format(today),
        completed: monthRange.$1,
        scheduled: monthRange.$2,
        rate: safeRate(monthRange),
      ),
      HabitPeriodRateBreakdown(
        label: 'Last 30 Days',
        windowHint: 'Rolling 30-day window',
        completed: stats.completedDaysWindow,
        scheduled: stats.scheduledDaysWindow,
        rate: stats.completionRate,
      ),
      HabitPeriodRateBreakdown(
        label: 'All-Time',
        windowHint: 'Since ${DateFormat('MMM d, yyyy').format(effectiveStart)}',
        completed: allTimeRange.$1,
        scheduled: allTimeRange.$2,
        rate: safeRate(allTimeRange),
      ),
    ];

    final weekdayComp = List<int>.filled(7, 0);
    final weekdaySched = List<int>.filled(7, 0);
    if (!effectiveStart.isAfter(today)) {
      for (
        DateTime cursor = effectiveStart;
        !cursor.isAfter(today);
        cursor = cursor.add(const Duration(days: 1))
      ) {
        final idx = cursor.weekday - 1;
        final done = completedDates.contains(cursor);
        final scheduled = isSched(cursor);
        if (scheduled) {
          weekdaySched[idx]++;
          if (done) weekdayComp[idx]++;
        } else if (done) {
          weekdaySched[idx]++;
          weekdayComp[idx]++;
        }
      }
    }

    final weekdayBreakdowns = List.generate(7, (idx) {
      final comp = weekdayComp[idx];
      final sched = weekdaySched[idx];
      final rate = sched > 0 ? (comp / sched).clamp(0.0, 1.0) : 0.0;
      return HabitWeekdayBreakdown(
        weekday: idx + 1,
        label: PersonalHabitEntity.shortWeekdayNames[idx],
        isScheduledDay: habit.isScheduledOnWeekday(idx + 1),
        completed: comp,
        scheduled: sched,
        rate: rate,
      );
    });

    HabitWeekdayBreakdown? bestWeekday;
    for (final wb in weekdayBreakdowns) {
      if (wb.completed <= 0) continue;
      if (bestWeekday == null ||
          wb.rate > bestWeekday.rate ||
          (wb.rate == bestWeekday.rate &&
              wb.completed > bestWeekday.completed)) {
        bestWeekday = wb;
      }
    }

    // 3. Sessions & Time metrics
    final avgMinsPerSession = stats.totalCompletions > 0
        ? (stats.totalMinutes / stats.totalCompletions).round()
        : (habit.targetMinutes ?? 0);
    final elapsedDays = today.difference(effectiveStart).inDays + 1;
    final elapsedWeeks = (elapsedDays / 7.0) < 1.0 ? 1.0 : (elapsedDays / 7.0);
    final avgSessionsPerWeek = stats.totalCompletions / elapsedWeeks;

    // 4. XP & Level metrics
    final streakBonusXp = stats.currentStreak * 25;
    final avgXpPerSession = stats.totalCompletions > 0
        ? (sessionXp / stats.totalCompletions).round()
        : 50;
    final levelCfg = stats.levelConfig;
    final xpToNext = levelCfg.isMaxLevel
        ? 0
        : (levelCfg.nextLevelXp - stats.totalXp).clamp(0, 1000000);
    final daysToNext = levelCfg.daysRemaining(stats.currentStreak);

    return SingleHabitInsightDetail(
      stats: stats,
      bestStreakRun: bestStreakRun,
      topStreakRuns: topStreakRuns,
      daysToNewRecord: daysToNewRecord,
      isAtPersonalBest: isAtPersonalBest,
      periodRates: periodRates,
      weekdayBreakdowns: weekdayBreakdowns,
      bestWeekday: bestWeekday,
      averageMinutesPerSession: avgMinsPerSession,
      averageSessionsPerWeek: avgSessionsPerWeek,
      firstCompletedDate: firstCompleted,
      lastCompletedDate: lastCompleted,
      recentSessions: habitLogs.take(20).toList(),
      sessionXp: sessionXp,
      streakBonusXp: streakBonusXp,
      averageXpPerSession: avgXpPerSession,
      xpToNextLevel: xpToNext,
      streakDaysToNextLevel: daysToNext,
    );
  }
}
