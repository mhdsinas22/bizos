import 'package:bizos/features/habits/domain/entities/habit_mentor_analysis_entity.dart';
import 'package:bizos/features/habits/domain/entities/personal_habit_entity.dart';
import 'package:bizos/features/habits/domain/services/habit_analytics_calculator.dart';

class HabitMentorAnalyzer {
  const HabitMentorAnalyzer._();

  static HabitMentorAnalysis analyze({
    required HabitsDashboardSnapshot snapshot,
    required HabitInsightsReport report,
    DateTime? referenceDate,
  }) {
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final windowStart = _periodStart(report.period, today);

    final totalFocusedMinutes = snapshot.habits.fold<int>(
      0,
      (sum, h) => sum + h.totalMinutes,
    );

    final weekdayStats = _computeWeekdayStats(
      snapshot: snapshot,
      start: windowStart,
      end: today,
    );

    final habitEvaluations = _buildHabitEvaluations(report);
    final grade = _computeGrade(report.completionPercent);
    final verdict = _buildVerdict(
      snapshot: snapshot,
      report: report,
      grade: grade,
    );

    final whatYouBuilt = _buildWhatYouBuilt(
      snapshot: snapshot,
      report: report,
      evaluations: habitEvaluations,
      weekdayStats: weekdayStats,
      totalFocusedMinutes: totalFocusedMinutes,
    );

    final areasToImprove = _buildAreasToImprove(
      snapshot: snapshot,
      report: report,
      evaluations: habitEvaluations,
      weekdayStats: weekdayStats,
    );

    final actionPlan = _buildNext7DaysPlan(
      snapshot: snapshot,
      report: report,
      evaluations: habitEvaluations,
      weekdayStats: weekdayStats,
    );

    return HabitMentorAnalysis(
      disciplineGrade: grade,
      verdictTitle: verdict.$1,
      mentorSummary: verdict.$2,
      totalFocusedMinutes: totalFocusedMinutes,
      whatYouBuilt: whatYouBuilt,
      areasToImprove: areasToImprove,
      next7DaysActionPlan: actionPlan,
      weekdayStats: weekdayStats,
      habitEvaluations: habitEvaluations,
    );
  }

  static DateTime _periodStart(HabitInsightsPeriod period, DateTime today) {
    switch (period) {
      case HabitInsightsPeriod.thisWeek:
        return today.subtract(Duration(days: today.weekday - 1));
      case HabitInsightsPeriod.thisMonth:
        return DateTime(today.year, today.month, 1);
      case HabitInsightsPeriod.last3Months:
        return today.subtract(const Duration(days: 89));
      case HabitInsightsPeriod.thisYear:
        return DateTime(today.year, 1, 1);
    }
  }

  static String _computeGrade(int completionPercent) {
    if (completionPercent >= 85) return 'A+';
    if (completionPercent >= 75) return 'A';
    if (completionPercent >= 60) return 'B';
    if (completionPercent >= 40) return 'C';
    return 'D';
  }

  static (String, String) _buildVerdict({
    required HabitsDashboardSnapshot snapshot,
    required HabitInsightsReport report,
    required String grade,
  }) {
    final pct = report.completionPercent;
    final delta = report.trendDeltaPercent;
    final level = snapshot.overallLevel;

    if (snapshot.habits.isEmpty) {
      return (
        'Ready to Build Your First Routine',
        'Start with 1 or 2 keystone daily habits. Small, repeatable actions every day build unstoppable self-discipline.',
      );
    }

    if (pct >= 80) {
      return (
        'Elite Discipline Momentum (Grade $grade)',
        'You executed $pct% of scheduled sessions (${report.completedSessions}/${report.scheduledSessions}) at Level ${level.level} (${level.title}). Your consistency is compounding into automatic identity-based habits.',
      );
    }

    if (pct >= 60) {
      final trendNote = delta >= 0
          ? 'Your trend is up +$delta%, showing strong upward momentum.'
          : 'Your trend dipped $delta% recently — tighten your daily trigger times.';
      return (
        'Solid Routine Foundation (Grade $grade)',
        'You completed $pct% of planned habits (${report.completedSessions}/${report.scheduledSessions}). $trendNote Closing missed-day gaps will push you into elite 80%+ mastery.',
      );
    }

    return (
      'Rebuild & Simplify Phase (Grade $grade)',
      'You are currently at $pct% completion (${report.completedSessions}/${report.scheduledSessions} sessions). Focus on protecting one non-negotiable anchor habit daily and shrink targets on hard days instead of skipping.',
    );
  }

  static List<HabitWeekdayDisciplineStat> _computeWeekdayStats({
    required HabitsDashboardSnapshot snapshot,
    required DateTime start,
    required DateTime end,
  }) {
    final scheduledByDay = List<int>.filled(8, 0);
    final completedByDay = List<int>.filled(8, 0);

    if (!start.isAfter(end) && snapshot.habits.isNotEmpty) {
      for (
        DateTime cursor = start;
        !cursor.isAfter(end);
        cursor = cursor.add(const Duration(days: 1))
      ) {
        final wd = cursor.weekday;
        final dateKey =
            '${cursor.year.toString().padLeft(4, '0')}-${cursor.month.toString().padLeft(2, '0')}-${cursor.day.toString().padLeft(2, '0')}';

        for (final hStats in snapshot.habits) {
          final isSched = hStats.habit.isScheduledOn(cursor);
          final isDone = hStats.completedDateKeys.contains(dateKey);
          if (isSched) {
            scheduledByDay[wd]++;
            if (isDone) completedByDay[wd]++;
          } else if (isDone) {
            scheduledByDay[wd]++;
            completedByDay[wd]++;
          }
        }
      }
    }

    return List.generate(7, (idx) {
      final wd = idx + 1;
      final sched = scheduledByDay[wd];
      final comp = completedByDay[wd];
      final rate = sched > 0 ? (comp / sched).clamp(0.0, 1.0) : 0.0;
      return HabitWeekdayDisciplineStat(
        weekday: wd,
        label: PersonalHabitEntity.shortWeekdayNames[idx],
        completedCount: comp,
        scheduledCount: sched,
        completionRate: rate,
      );
    });
  }

  static List<HabitCoachEvaluation> _buildHabitEvaluations(
    HabitInsightsReport report,
  ) {
    return report.habitPerformances.map((entry) {
      final stats = entry.key;
      final rate = entry.value.clamp(0.0, 1.0);
      final pct = (rate * 100).round();

      if (stats.totalCompletions == 0 && stats.scheduledDaysWindow <= 2) {
        return HabitCoachEvaluation(
          stats: stats,
          periodRate: rate,
          status: HabitCoachStatus.justStarted,
          mentorNote:
              'Newly created — lock in your first 3 consecutive check-ins to reach Level 2.',
        );
      }

      if (pct >= 75) {
        return HabitCoachEvaluation(
          stats: stats,
          periodRate: rate,
          status: HabitCoachStatus.anchor,
          mentorNote: stats.currentStreak >= 5
              ? 'Keystone anchor (${stats.currentStreak}d streak). Stack newer habits right after this.'
              : 'High consistency ($pct%). Keep protecting your fixed daily cue.',
        );
      }

      if (pct >= 50) {
        return HabitCoachEvaluation(
          stats: stats,
          periodRate: rate,
          status: HabitCoachStatus.onTrack,
          mentorNote:
              'Moderate consistency ($pct%). Apply the "never miss twice" rule to avoid 2-day gaps.',
        );
      }

      return HabitCoachEvaluation(
        stats: stats,
        periodRate: rate,
        status: HabitCoachStatus.needsFocus,
        mentorNote:
            'Low execution ($pct%). Cut the target to a 2-minute minimum version on busy days.',
      );
    }).toList();
  }

  static List<HabitMentorPoint> _buildWhatYouBuilt({
    required HabitsDashboardSnapshot snapshot,
    required HabitInsightsReport report,
    required List<HabitCoachEvaluation> evaluations,
    required List<HabitWeekdayDisciplineStat> weekdayStats,
    required int totalFocusedMinutes,
  }) {
    final points = <HabitMentorPoint>[];
    final level = snapshot.overallLevel;

    // 1. Level & Identity Progression
    points.add(
      HabitMentorPoint(
        title: 'Level ${level.level} (${level.title}) Identity Built',
        detail:
            'You have logged ${snapshot.activeConsistencyDays} active consistency days and earned ${snapshot.totalXp} total XP across ${snapshot.totalHabitsCount} personal ${snapshot.totalHabitsCount == 1 ? 'habit' : 'habits'}.',
        metricTag: 'Lv.${level.level} · ${snapshot.totalXp} XP',
      ),
    );

    // 2. Strong Anchor Habits
    final anchors = evaluations
        .where((e) => e.status == HabitCoachStatus.anchor)
        .toList();
    if (anchors.isNotEmpty) {
      final names = anchors
          .take(3)
          .map((e) => '${e.stats.habit.name} (${e.periodPercent}%)')
          .join(', ');
      points.add(
        HabitMentorPoint(
          title:
              '${anchors.length} Strong Anchor ${anchors.length == 1 ? 'Habit' : 'Habits'} Established',
          detail:
              'You maintained 75%+ discipline on $names. These routines now act as reliable pillars in your daily schedule.',
          metricTag: '${anchors.first.periodPercent}% Top Rate',
        ),
      );
    } else if (report.mostConsistentHabit != null &&
        report.mostConsistentPercent > 0) {
      final best = report.mostConsistentHabit!;
      points.add(
        HabitMentorPoint(
          title: 'Leading Habit: ${best.habit.name}',
          detail:
              '${best.habit.name} leads your routine at ${report.mostConsistentPercent}% completion with ${best.totalCompletions} total sessions.',
          metricTag: '${report.mostConsistentPercent}% Consistent',
        ),
      );
    }

    // 3. Time & Effort Compounded
    if (totalFocusedMinutes > 0 || report.completedSessions > 0) {
      final hours = (totalFocusedMinutes / 60).toStringAsFixed(1);
      final timePhrase = totalFocusedMinutes >= 60
          ? '$hours hours ($totalFocusedMinutes minutes) of focused effort'
          : (totalFocusedMinutes > 0
                ? '$totalFocusedMinutes focused minutes'
                : '${report.completedSessions} disciplined check-ins');
      points.add(
        HabitMentorPoint(
          title: 'Compounded Effort & Streak Proof',
          detail:
              'You invested $timePhrase and proved you can hold a ${snapshot.overallLongestStreak}-day peak streak (current streak: ${snapshot.overallCurrentStreak} ${snapshot.overallCurrentStreak == 1 ? 'day' : 'days'}).',
          metricTag: '${snapshot.overallLongestStreak}d Peak Streak',
        ),
      );
    }

    // 4. Strongest Weekday of Discipline
    final activeWeekdays =
        weekdayStats.where((w) => w.scheduledCount > 0).toList()..sort(
          (a, b) => b.completionRate.compareTo(a.completionRate),
        );
    if (activeWeekdays.isNotEmpty && activeWeekdays.first.completionPercent > 0) {
      final bestDay = activeWeekdays.first;
      points.add(
        HabitMentorPoint(
          title: 'Peak Execution Day: ${bestDay.label}',
          detail:
              'Your strongest rhythm happens on ${bestDay.label} with a ${bestDay.completionPercent}% completion rate (${bestDay.completedCount}/${bestDay.scheduledCount} tasks).',
          metricTag: '${bestDay.label} · ${bestDay.completionPercent}%',
        ),
      );
    }

    // 5. Unlocked Badges
    if (snapshot.unlockedBadgesCount > 0) {
      final unlockedNames = snapshot.badges
          .where((b) => b.isUnlocked)
          .take(3)
          .map((b) => b.title)
          .join(', ');
      points.add(
        HabitMentorPoint(
          title: '${snapshot.unlockedBadgesCount} Discipline Milestones Unlocked',
          detail: 'Earned achievements include: $unlockedNames.',
          metricTag:
              '${snapshot.unlockedBadgesCount}/${snapshot.badges.length} Badges',
        ),
      );
    }

    return points;
  }

  static List<HabitMentorPoint> _buildAreasToImprove({
    required HabitsDashboardSnapshot snapshot,
    required HabitInsightsReport report,
    required List<HabitCoachEvaluation> evaluations,
    required List<HabitWeekdayDisciplineStat> weekdayStats,
  }) {
    final improvements = <HabitMentorPoint>[];

    // 1. Habits needing focus (< 60%)
    final struggling = evaluations
        .where((e) => e.periodPercent < 60 && e.status != HabitCoachStatus.justStarted)
        .toList()
      ..sort((a, b) => a.periodRate.compareTo(b.periodRate));

    if (struggling.isNotEmpty) {
      final weakest = struggling.first;
      final othersCount = struggling.length - 1;
      final extraText = othersCount > 0
          ? ' (plus $othersCount other ${othersCount == 1 ? 'habit' : 'habits'} under 60%)'
          : '';
      improvements.add(
        HabitMentorPoint(
          title: 'Friction Alert on "${weakest.stats.habit.name}"',
          detail:
              '${weakest.stats.habit.name} is at ${weakest.periodPercent}%$extraText. Reduce the daily target to a 2-minute starter version or attach it immediately after an existing anchor habit.',
          metricTag: '${weakest.periodPercent}% Rate',
        ),
      );
    }

    // 2. Broken streaks on previously proven habits
    final brokenStreaks = snapshot.habits
        .where((h) => h.longestStreak >= 3 && h.currentStreak == 0)
        .toList();
    if (brokenStreaks.isNotEmpty) {
      final h = brokenStreaks.first;
      improvements.add(
        HabitMentorPoint(
          title: 'Restart Broken Chain on "${h.habit.name}"',
          detail:
              'You previously hit a ${h.longestStreak}-day streak on ${h.habit.name}, but current streak is 0. Complete one quick session today to restart momentum.',
          metricTag: '0d vs ${h.longestStreak}d Best',
        ),
      );
    }

    // 3. Weakest Weekday Drop-off
    final activeWeekdays =
        weekdayStats.where((w) => w.scheduledCount > 0).toList()..sort(
          (a, b) => a.completionRate.compareTo(b.completionRate),
        );
    if (activeWeekdays.length >= 2) {
      final worstDay = activeWeekdays.first;
      final bestDay = activeWeekdays.last;
      if (bestDay.completionPercent - worstDay.completionPercent >= 15 &&
          worstDay.completionPercent < 80) {
        final isWeekend = worstDay.weekday >= 6;
        improvements.add(
          HabitMentorPoint(
            title:
                '${isWeekend ? 'Weekend' : 'Mid-Week'} Dip on ${worstDay.label}',
            detail:
                'Completion drops to ${worstDay.completionPercent}% on ${worstDay.label} (compared to ${bestDay.completionPercent}% on ${bestDay.label}). Set an earlier morning cue on ${worstDay.label} before distractions build up.',
            metricTag: '${worstDay.label} · ${worstDay.completionPercent}%',
          ),
        );
      }
    }

    // 4. Negative Trend Delta or Missed Sessions Gap
    final missedSessions =
        (report.scheduledSessions - report.completedSessions).clamp(0, 99999);
    if (report.trendDeltaPercent < 0) {
      improvements.add(
        HabitMentorPoint(
          title: 'Reverse Recent ${report.trendDeltaPercent}% Trend Dip',
          detail:
              'Consistency slipped in the second half of ${report.period.label.toLowerCase()} ($missedSessions missed sessions). Never allow two missed days in a row.',
          metricTag: '${report.trendDeltaPercent}% Trend',
        ),
      );
    } else if (missedSessions > 0) {
      improvements.add(
        HabitMentorPoint(
          title: 'Close the $missedSessions-Session Execution Gap',
          detail:
              'Converting just half of your $missedSessions missed check-ins in ${report.period.label.toLowerCase()} would push your completion rate to ${(((report.completedSessions + (missedSessions / 2)) / (report.scheduledSessions == 0 ? 1 : report.scheduledSessions)) * 100).round().clamp(0, 100)}%.',
          metricTag: '$missedSessions Missed',
        ),
      );
    }

    // Fallback when user is at 100% perfection!
    if (improvements.isEmpty) {
      improvements.add(
        const HabitMentorPoint(
          title: 'Progressive Overload Opportunity',
          detail:
              'Your execution is spotless! Consider gradually increasing the duration target by 10–15% on your easiest anchor habit while protecting your 85%+ floor.',
          metricTag: 'Next Level Stretch',
        ),
      );
    }

    return improvements;
  }

  static List<String> _buildNext7DaysPlan({
    required HabitsDashboardSnapshot snapshot,
    required HabitInsightsReport report,
    required List<HabitCoachEvaluation> evaluations,
    required List<HabitWeekdayDisciplineStat> weekdayStats,
  }) {
    final plan = <String>[];
    final level = snapshot.overallLevel;
    final next = level.nextLevel;

    if (next != null) {
      final daysLeft = level.daysRemaining(snapshot.activeConsistencyDays);
      plan.add(
        'Level-Up Target: Complete at least 1 habit daily for the next $daysLeft active ${daysLeft == 1 ? 'day' : 'days'} to unlock Level ${next.level} (${next.title}).',
      );
    } else {
      plan.add(
        'Mastery Maintenance: Defend your Level 6 Master status by keeping weekly completion above 85%.',
      );
    }

    final weakestHabit = evaluations
        .where((e) => e.periodPercent < 75)
        .toList()
      ..sort((a, b) => a.periodRate.compareTo(b.periodRate));
    if (weakestHabit.isNotEmpty) {
      final target = weakestHabit.first;
      final anchor = evaluations
          .where((e) => e.status == HabitCoachStatus.anchor)
          .firstOrNull;
      if (anchor != null) {
        plan.add(
          'Habit Stack: Perform "${target.stats.habit.name}" immediately after completing "${anchor.stats.habit.name}" so it borrows an established trigger.',
        );
      } else {
        plan.add(
          'Priority Fix: Do "${target.stats.habit.name}" as your very first scheduled win of the day before checking messages.',
        );
      }
    }

    final activeWeekdays =
        weekdayStats.where((w) => w.scheduledCount > 0).toList()..sort(
          (a, b) => a.completionRate.compareTo(b.completionRate),
        );
    if (activeWeekdays.isNotEmpty && activeWeekdays.first.completionPercent < 80) {
      final weakDay = activeWeekdays.first;
      plan.add(
        '${weakDay.label} Safeguard: Prepare your environment the night before ${weakDay.label} and use a 50% minimum target if short on time.',
      );
    }

    plan.add(
      'Never Miss Twice Rule: If an emergency forces a missed check-in, make the very next scheduled session non-negotiable.',
    );

    return plan;
  }
}
