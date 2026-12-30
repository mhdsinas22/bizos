import 'package:equatable/equatable.dart';

class StreakSummaryEntity extends Equatable {
  final int currentStreakDays;
  final int longestStreakDays;
  final bool checkedInToday;
  final List<bool> currentWeekActivity; // Monday..Sunday (7 items)

  const StreakSummaryEntity({
    required this.currentStreakDays,
    required this.longestStreakDays,
    required this.checkedInToday,
    required this.currentWeekActivity,
  });

  StreakSummaryEntity copyWith({
    int? currentStreakDays,
    int? longestStreakDays,
    bool? checkedInToday,
    List<bool>? currentWeekActivity,
  }) {
    return StreakSummaryEntity(
      currentStreakDays: currentStreakDays ?? this.currentStreakDays,
      longestStreakDays: longestStreakDays ?? this.longestStreakDays,
      checkedInToday: checkedInToday ?? this.checkedInToday,
      currentWeekActivity: currentWeekActivity ?? this.currentWeekActivity,
    );
  }

  @override
  List<Object?> get props => [
    currentStreakDays,
    longestStreakDays,
    checkedInToday,
    currentWeekActivity,
  ];
}
