import 'package:bizos/core/widgets/app_bottom_sheet_container.dart';
import 'package:bizos/core/widgets/segmented_pill_tabs.dart';
import 'package:bizos/features/habits/domain/entities/personal_habit_entity.dart';
import 'package:bizos/features/habits/domain/services/habit_analytics_calculator.dart';
import 'package:bizos/features/habits/presentation/bloc/habits_bloc.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_theme_constants.dart';
import 'package:bizos/features/habits/presentation/widgets/detail/habit_insight_detail_sections.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

enum HabitInsightDetailTab {
  longestStreak,
  completionRate,
  totalSessions,
  xpEarned,
}

void showHabitInsightDetailSheet(
  BuildContext context, {
  required String habitId,
  required HabitComputedStats fallbackStats,
  HabitInsightDetailTab initialTab = HabitInsightDetailTab.longestStreak,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) {
      HabitsBloc? bloc;
      try {
        bloc = context.read<HabitsBloc>();
      } catch (_) {}

      final sheet = HabitInsightDetailSheet(
        habitId: habitId,
        fallbackStats: fallbackStats,
        initialTab: initialTab,
      );

      if (bloc != null) {
        return BlocProvider.value(value: bloc, child: sheet);
      }
      return sheet;
    },
  );
}

class HabitInsightDetailSheet extends StatefulWidget {
  final String habitId;
  final HabitComputedStats fallbackStats;
  final HabitInsightDetailTab initialTab;

  const HabitInsightDetailSheet({
    super.key,
    required this.habitId,
    required this.fallbackStats,
    required this.initialTab,
  });

  @override
  State<HabitInsightDetailSheet> createState() =>
      _HabitInsightDetailSheetState();
}

class _HabitInsightDetailSheetState extends State<HabitInsightDetailSheet> {
  late HabitInsightDetailTab _selectedTab = widget.initialTab;

  String _titleForTab(HabitInsightDetailTab tab, HabitComputedStats stats) {
    switch (tab) {
      case HabitInsightDetailTab.longestStreak:
        return 'Streak Insights';
      case HabitInsightDetailTab.completionRate:
        return 'Completion Rate Insights';
      case HabitInsightDetailTab.totalSessions:
        return stats.totalMinutes > 0
            ? 'Time & Sessions Insights'
            : 'Session Insights';
      case HabitInsightDetailTab.xpEarned:
        return 'XP & Level Insights';
    }
  }

  @override
  Widget build(BuildContext context) {
    HabitsDashboardSnapshot? snapshot;
    try {
      snapshot = context.select<HabitsBloc, HabitsDashboardSnapshot?>(
        (b) => b.state.snapshot,
      );
    } catch (_) {}

    final liveStats = snapshot?.findHabit(widget.habitId) ?? widget.fallbackStats;
    final completions = snapshot?.completions ?? const [];

    final detail = HabitAnalyticsCalculator.buildSingleHabitInsightDetail(
      stats: liveStats,
      allCompletions: completions,
    );

    return AppBottomSheetContainer(
      title: _titleForTab(_selectedTab, liveStats),
      subtitle: '${liveStats.habit.name} · ${liveStats.habit.scheduleAndTargetSubtitle}',
      showCloseButton: true,
      maxHeightFactor: 0.86,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SegmentedPillTabs<HabitInsightDetailTab>(
            selectedValue: _selectedTab,
            onChanged: (next) => setState(() => _selectedTab = next),
            activeColor: kHabitGreen,
            verticalItemPadding: 8,
            fontSize: 12,
            options: [
              const SegmentedPillOption(
                value: HabitInsightDetailTab.longestStreak,
                label: 'Streak',
              ),
              const SegmentedPillOption(
                value: HabitInsightDetailTab.completionRate,
                label: 'Rate',
              ),
              SegmentedPillOption(
                value: HabitInsightDetailTab.totalSessions,
                label: liveStats.totalMinutes > 0 ? 'Time' : 'Sessions',
              ),
              const SegmentedPillOption(
                value: HabitInsightDetailTab.xpEarned,
                label: 'XP',
              ),
            ],
          ),
          const SizedBox(height: 14),
          Flexible(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: switch (_selectedTab) {
                HabitInsightDetailTab.longestStreak =>
                  HabitStreakInsightSection(detail: detail),
                HabitInsightDetailTab.completionRate =>
                  HabitCompletionRateInsightSection(detail: detail),
                HabitInsightDetailTab.totalSessions =>
                  HabitSessionsInsightSection(detail: detail),
                HabitInsightDetailTab.xpEarned =>
                  HabitXpInsightSection(detail: detail),
              },
            ),
          ),
        ],
      ),
    );
  }
}
