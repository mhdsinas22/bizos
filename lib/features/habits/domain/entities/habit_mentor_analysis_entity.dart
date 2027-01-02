import 'package:bizos/features/habits/domain/entities/personal_habit_entity.dart';
import 'package:equatable/equatable.dart';

enum HabitCoachStatus {
  anchor,
  onTrack,
  needsFocus,
  justStarted;

  String get label {
    switch (this) {
      case HabitCoachStatus.anchor:
        return 'Strong Anchor';
      case HabitCoachStatus.onTrack:
        return 'On Track';
      case HabitCoachStatus.needsFocus:
        return 'Needs Focus';
      case HabitCoachStatus.justStarted:
        return 'Starter';
    }
  }
}

class HabitMentorPoint extends Equatable {
  final String title;
  final String detail;
  final String metricTag;

  const HabitMentorPoint({
    required this.title,
    required this.detail,
    required this.metricTag,
  });

  @override
  List<Object?> get props => [title, detail, metricTag];
}

class HabitWeekdayDisciplineStat extends Equatable {
  final int weekday; // 1 = Mon .. 7 = Sun
  final String label;
  final int completedCount;
  final int scheduledCount;
  final double completionRate; // 0.0 .. 1.0

  const HabitWeekdayDisciplineStat({
    required this.weekday,
    required this.label,
    required this.completedCount,
    required this.scheduledCount,
    required this.completionRate,
  });

  int get completionPercent => (completionRate * 100).round().clamp(0, 100);

  @override
  List<Object?> get props => [
    weekday,
    label,
    completedCount,
    scheduledCount,
    completionRate,
  ];
}

class HabitCoachEvaluation extends Equatable {
  final HabitComputedStats stats;
  final double periodRate;
  final HabitCoachStatus status;
  final String mentorNote;

  const HabitCoachEvaluation({
    required this.stats,
    required this.periodRate,
    required this.status,
    required this.mentorNote,
  });

  int get periodPercent => (periodRate * 100).round().clamp(0, 100);

  @override
  List<Object?> get props => [stats, periodRate, status, mentorNote];
}

class HabitMentorAnalysis extends Equatable {
  final String disciplineGrade;
  final String verdictTitle;
  final String mentorSummary;
  final int totalFocusedMinutes;
  final List<HabitMentorPoint> whatYouBuilt;
  final List<HabitMentorPoint> areasToImprove;
  final List<String> next7DaysActionPlan;
  final List<HabitWeekdayDisciplineStat> weekdayStats;
  final List<HabitCoachEvaluation> habitEvaluations;

  const HabitMentorAnalysis({
    required this.disciplineGrade,
    required this.verdictTitle,
    required this.mentorSummary,
    required this.totalFocusedMinutes,
    required this.whatYouBuilt,
    required this.areasToImprove,
    required this.next7DaysActionPlan,
    required this.weekdayStats,
    required this.habitEvaluations,
  });

  String get formattedFocusedTime {
    if (totalFocusedMinutes <= 0) return '0 min';
    final hours = totalFocusedMinutes ~/ 60;
    final mins = totalFocusedMinutes % 60;
    if (hours == 0) return '$mins min';
    if (mins == 0) return '${hours}h';
    return '${hours}h ${mins}m';
  }

  @override
  List<Object?> get props => [
    disciplineGrade,
    verdictTitle,
    mentorSummary,
    totalFocusedMinutes,
    whatYouBuilt,
    areasToImprove,
    next7DaysActionPlan,
    weekdayStats,
    habitEvaluations,
  ];
}
