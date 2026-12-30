import 'package:bizos/features/personal_life/domain/entities/streak_summary_entity.dart';

class StreakSummaryModel extends StreakSummaryEntity {
  const StreakSummaryModel({
    required super.currentStreakDays,
    required super.longestStreakDays,
    required super.checkedInToday,
    required super.currentWeekActivity,
  });

  @override
  StreakSummaryModel copyWith({
    int? currentStreakDays,
    int? longestStreakDays,
    bool? checkedInToday,
    List<bool>? currentWeekActivity,
  }) {
    return StreakSummaryModel(
      currentStreakDays: currentStreakDays ?? this.currentStreakDays,
      longestStreakDays: longestStreakDays ?? this.longestStreakDays,
      checkedInToday: checkedInToday ?? this.checkedInToday,
      currentWeekActivity: currentWeekActivity ?? this.currentWeekActivity,
    );
  }
}
