import 'package:bizos/features/habits/domain/entities/personal_habit_entity.dart';
import 'package:bizos/features/habits/domain/services/habit_analytics_calculator.dart';
import 'package:bizos/features/habits/presentation/bloc/habits_bloc.dart';
import 'package:bizos/features/habits/presentation/bloc/habits_event.dart';
import 'package:bizos/features/habits/presentation/bloc/habits_state.dart';
import 'package:bizos/features/habits/presentation/pages/add_edit_habit_page.dart';
import 'package:bizos/features/habits/presentation/pages/habit_insights_page.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_insight_metric_tile.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_theme_constants.dart';
import 'package:bizos/features/habits/presentation/widgets/detail/delete_habit_confirm_dialog.dart';
import 'package:bizos/features/habits/presentation/widgets/detail/habit_delete_action_card.dart';
import 'package:bizos/features/habits/presentation/widgets/detail/habit_detail_app_bar_menu.dart';
import 'package:bizos/features/habits/presentation/widgets/detail/habit_detail_header_card.dart';
import 'package:bizos/features/habits/presentation/widgets/detail/habit_detail_metrics_card.dart';
import 'package:bizos/features/habits/presentation/widgets/detail/habit_insight_detail_sheet.dart';
import 'package:bizos/features/habits/presentation/widgets/detail/habit_level_xp_card.dart';
import 'package:bizos/features/habits/presentation/widgets/detail/habit_progress_chart_card.dart';
import 'package:bizos/features/habits/presentation/widgets/detail/habit_week_checkin_card.dart';
import 'package:bizos/features/habits/presentation/widgets/overview/habit_level_roadmap_sheet.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class HabitDetailPage extends StatefulWidget {
  final String habitId;

  const HabitDetailPage({super.key, required this.habitId});

  @override
  State<HabitDetailPage> createState() => _HabitDetailPageState();
}

class _HabitDetailPageState extends State<HabitDetailPage> {
  HabitProgressScale _scale = HabitProgressScale.week;
  bool _awaitingDeleteCompletion = false;

  void _openEdit(PersonalHabitEntity habit) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AddEditHabitPage(existingHabit: habit)),
    );
  }

  void _openInsights() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const HabitInsightsPage()),
    );
  }

  Future<void> _confirmAndDelete(PersonalHabitEntity habit) async {
    final ownerId = readHabitOwnerId(context);
    if (ownerId == null || ownerId.isEmpty) return;

    final confirmed = await showDeleteHabitConfirmDialog(
      context: context,
      habitName: habit.name,
    );
    if (!confirmed || !mounted) return;

    HapticFeedback.mediumImpact();
    setState(() => _awaitingDeleteCompletion = true);
    context.read<HabitsBloc>().add(
      DeletePersonalHabitEvent(habitId: habit.id, ownerId: ownerId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ownerId = watchHabitOwnerId(context);
    final xpFormatter = NumberFormat.decimalPattern();

    return BlocConsumer<HabitsBloc, HabitsState>(
      listener: (context, state) {
        if (!_awaitingDeleteCompletion) return;

        final stillExists = state.snapshot?.findHabit(widget.habitId) != null;
        if (state.status == HabitsStatus.loaded && !stillExists) {
          _awaitingDeleteCompletion = false;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.actionSuccessMessage ?? 'Habit deleted successfully.',
              ),
            ),
          );
          Navigator.of(context).pop(true);
        } else if (state.errorMessage != null &&
            state.status != HabitsStatus.submitting) {
          setState(() => _awaitingDeleteCompletion = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!)),
          );
        }
      },
      builder: (context, state) {
        final stats = state.snapshot?.findHabit(widget.habitId);
        if (stats == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Habit Details')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final habit = stats.habit;
        final level = stats.levelConfig;
        final canDelete = stats.canDelete;
        final isDeleting =
            _awaitingDeleteCompletion &&
            state.status == HabitsStatus.submitting;

        final progressBars = HabitAnalyticsCalculator.buildHabitProgressBars(
          stats: stats,
          scale: _scale,
        );

        void openRoadmap() {
          showHabitLevelRoadmapSheet(
            context,
            currentLevel: level.level,
            activeDays: stats.currentStreak,
          );
        }

        return Scaffold(
          appBar: AppBar(
            centerTitle: true,
            title: Text(
              habit.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
            ),
            actions: [
              IconButton(
                tooltip: 'Edit Habit',
                onPressed: isDeleting ? null : () => _openEdit(habit),
                icon: const Icon(Icons.edit_outlined, size: 21),
              ),
              if (canDelete)
                IconButton(
                  tooltip: 'Delete Habit',
                  onPressed: isDeleting ? null : () => _confirmAndDelete(habit),
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    size: 21,
                    color: Color(0xFFEF4444),
                  ),
                ),
              HabitDetailPopupMenu(
                onEditTap: () => _openEdit(habit),
                onLevelsTap: openRoadmap,
                onInsightsTap: _openInsights,
                canDelete: canDelete,
                onDeleteTap: () => _confirmAndDelete(habit),
              ),
            ],
          ),
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HabitDetailHeaderCard(habit: habit),
                const SizedBox(height: 12),
                HabitLevelXpCard(
                  level: level,
                  currentXp: stats.totalXp,
                  onInfoTap: openRoadmap,
                ),
                const SizedBox(height: 12),
                HabitDetailMetricsCard(stats: stats),
                const SizedBox(height: 12),
                HabitWeekCheckinCard(
                  stats: stats,
                  onToggleDate: ownerId == null || isDeleting
                      ? null
                      : (dayDate) {
                          HapticFeedback.lightImpact();
                          context.read<HabitsBloc>().add(
                            TogglePersonalHabitCompletionEvent(
                              habitId: habit.id,
                              ownerId: ownerId,
                              date: dayDate,
                            ),
                          );
                        },
                ),
                const SizedBox(height: 12),
                HabitProgressChartCard(
                  selectedScale: _scale,
                  onScaleChanged: (next) => setState(() => _scale = next),
                  points: progressBars,
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.only(left: 2, bottom: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Insights',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: isDark ? Colors.white : const Color(0xFF0F172A),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => showHabitInsightDetailSheet(
                          context,
                          habitId: habit.id,
                          fallbackStats: stats,
                        ),
                        behavior: HitTestBehavior.opaque,
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          child: Text(
                            'View Details',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: kHabitGreen,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                HabitInsightMetricTile(
                  icon: Icons.emoji_events_rounded,
                  iconColor: const Color(0xFFF59E0B),
                  iconBg: const Color(0xFFFEF3C7),
                  title: 'Longest Streak',
                  subtitle:
                      '${stats.longestStreak} ${stats.longestStreak == 1 ? 'day' : 'days'}',
                  onTap: () => showHabitInsightDetailSheet(
                    context,
                    habitId: habit.id,
                    fallbackStats: stats,
                    initialTab: HabitInsightDetailTab.longestStreak,
                  ),
                ),
                const SizedBox(height: 10),
                HabitInsightMetricTile(
                  icon: Icons.bar_chart_rounded,
                  iconColor: kHabitGreen,
                  iconBg: kHabitGreenSoft,
                  title: 'Completion Rate',
                  subtitle:
                      '${stats.completionPercent}% (${stats.completedDaysWindow} / ${stats.scheduledDaysWindow} days)',
                  onTap: () => showHabitInsightDetailSheet(
                    context,
                    habitId: habit.id,
                    fallbackStats: stats,
                    initialTab: HabitInsightDetailTab.completionRate,
                  ),
                ),
                const SizedBox(height: 10),
                HabitInsightMetricTile(
                  icon: Icons.access_time_filled_rounded,
                  iconColor: kHabitGreen,
                  iconBg: kHabitGreenSoft,
                  title: stats.totalMinutes > 0
                      ? 'Total Time'
                      : 'Total Sessions',
                  subtitle: stats.totalMinutes > 0
                      ? '${xpFormatter.format(stats.totalMinutes)} minutes'
                      : '${stats.totalCompletions} completed sessions',
                  onTap: () => showHabitInsightDetailSheet(
                    context,
                    habitId: habit.id,
                    fallbackStats: stats,
                    initialTab: HabitInsightDetailTab.totalSessions,
                  ),
                ),
                const SizedBox(height: 10),
                HabitInsightMetricTile(
                  icon: Icons.trending_up_rounded,
                  iconColor: kHabitGreen,
                  iconBg: kHabitGreenSoft,
                  title: 'XP Earned',
                  subtitle: '${xpFormatter.format(stats.totalXp)} XP',
                  onTap: () => showHabitInsightDetailSheet(
                    context,
                    habitId: habit.id,
                    fallbackStats: stats,
                    initialTab: HabitInsightDetailTab.xpEarned,
                  ),
                ),
                if (canDelete) ...[
                  const SizedBox(height: 18),
                  HabitDeleteActionCard(
                    isDeleting: isDeleting,
                    onTap: () => _confirmAndDelete(habit),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
