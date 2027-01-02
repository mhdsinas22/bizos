import 'package:bizos/core/widgets/app_surface_card.dart';
import 'package:bizos/core/widgets/empty_state.dart';
import 'package:bizos/core/widgets/error_state.dart';
import 'package:bizos/features/habits/domain/entities/habit_level_entity.dart';
import 'package:bizos/features/habits/presentation/bloc/habits_bloc.dart';
import 'package:bizos/features/habits/presentation/bloc/habits_event.dart';
import 'package:bizos/features/habits/presentation/bloc/habits_state.dart';
import 'package:bizos/features/habits/presentation/pages/add_edit_habit_page.dart';
import 'package:bizos/features/habits/presentation/pages/habit_detail_page.dart';
import 'package:bizos/features/habits/presentation/pages/habit_insights_page.dart';
import 'package:bizos/features/habits/presentation/pages/habits_all_list_page.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_theme_constants.dart';
import 'package:bizos/features/habits/presentation/widgets/overview/habit_badges_sheet.dart';
import 'package:bizos/features/habits/presentation/widgets/overview/habit_level_roadmap_sheet.dart';
import 'package:bizos/features/habits/presentation/widgets/overview/habit_levels_progression_strip.dart';
import 'package:bizos/features/habits/presentation/widgets/overview/habit_quick_stats_row.dart';
import 'package:bizos/features/habits/presentation/widgets/overview/my_habits_section_header.dart';
import 'package:bizos/features/habits/presentation/widgets/overview/overall_habit_level_hero_card.dart';
import 'package:bizos/features/habits/presentation/widgets/overview/overview_habit_card.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class HabitsOverviewPage extends StatefulWidget {
  const HabitsOverviewPage({super.key});

  @override
  State<HabitsOverviewPage> createState() => _HabitsOverviewPageState();
}

class _HabitsOverviewPageState extends State<HabitsOverviewPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final ownerId = readHabitOwnerId(context);
      if (ownerId != null && ownerId.isNotEmpty) {
        final bloc = context.read<HabitsBloc>();
        bloc.add(
          LoadHabitsDashboardEvent(
            ownerId: ownerId,
            silent: bloc.state.snapshot != null,
          ),
        );
      }
    });
  }

  void _openAddHabit() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const AddEditHabitPage()));
  }

  void _openAllHabits([HabitsListFilter filter = HabitsListFilter.all]) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => HabitsAllListPage(initialFilter: filter),
      ),
    );
  }

  void _openInsights() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const HabitInsightsPage()));
  }

  @override
  Widget build(BuildContext context) {
    final ownerId = watchHabitOwnerId(context);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Habits',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
        ),
        actions: [
          IconButton(
            tooltip: 'All Habits & Streak',
            onPressed: _openAllHabits,
            icon: const Icon(Icons.search_rounded, size: 22),
          ),
          IconButton(
            tooltip: 'Habit Insights',
            onPressed: _openInsights,
            icon: const Icon(Icons.bar_chart_rounded, size: 22),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: BlocConsumer<HabitsBloc, HabitsState>(
        listenWhen: (prev, curr) =>
            prev.errorMessage != curr.errorMessage && curr.errorMessage != null,
        listener: (context, state) {
          if (state.errorMessage != null && state.snapshot != null) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          }
        },
        builder: (context, state) {
          if (state.status == HabitsStatus.loading && state.snapshot == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == HabitsStatus.error && state.snapshot == null) {
            return ErrorStateWidget(
              title: 'Unable to Load Habits',
              message: state.errorMessage ?? 'Please check your connection.',
              onRetry: () {
                if (ownerId != null) {
                  context.read<HabitsBloc>().add(
                    LoadHabitsDashboardEvent(ownerId: ownerId),
                  );
                }
              },
            );
          }

          final snapshot = state.snapshot;
          final level =
              snapshot?.overallLevel ?? HabitLevelConfig.allLevels.first;
          final activeDays = snapshot?.activeConsistencyDays ?? 0;
          final habits = snapshot?.habits ?? const [];

          return RefreshIndicator(
            color: kHabitGreen,
            onRefresh: () async {
              if (ownerId != null) {
                context.read<HabitsBloc>().add(
                  LoadHabitsDashboardEvent(ownerId: ownerId, silent: true),
                );
              }
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 36),
              children: [
                OverallHabitLevelHeroCard(
                  level: level,
                  activeDays: activeDays,
                  onTap: () => showHabitLevelRoadmapSheet(
                    context,
                    currentLevel: level.level,
                    activeDays: activeDays,
                  ),
                ),
                const SizedBox(height: 14),
                HabitLevelsProgressionStrip(
                  currentLevel: level.level,
                  onLevelTap: (selectedLevel) => showHabitLevelRoadmapSheet(
                    context,
                    currentLevel: level.level,
                    activeDays: activeDays,
                    initialSelected: selectedLevel,
                  ),
                ),
                const SizedBox(height: 14),
                HabitQuickStatsRow(
                  streakDays: snapshot?.overallCurrentStreak ?? 0,
                  totalHabits: snapshot?.totalHabitsCount ?? 0,
                  completionPercent: snapshot?.overallCompletionPercent ?? 0,
                  badgesCount: snapshot?.unlockedBadgesCount ?? 0,
                  onStreakTap: _openAllHabits,
                  onHabitsTap: _openAllHabits,
                  onCompletionTap: _openInsights,
                  onBadgesTap: () => showHabitBadgesSheet(
                    context,
                    badges: snapshot?.badges ?? const [],
                  ),
                ),
                const SizedBox(height: 22),
                MyHabitsSectionHeader(
                  showViewAll: habits.isNotEmpty,
                  onViewAllTap: _openAllHabits,
                  onAddHabitTap: _openAddHabit,
                ),
                const SizedBox(height: 14),
                if (habits.isEmpty)
                  const AppSurfaceCard(
                    borderRadius: 22,
                    showShadow: false,
                    padding: EdgeInsets.symmetric(vertical: 28, horizontal: 16),
                    child: EmptyState(
                      icon: Icons.emoji_events_outlined,
                      title: 'Start Your First Habit',
                      message:
                          'Create a daily or weekly habit to earn XP, unlock Level 1–6 badges, and track insights.',
                    ),
                  )
                else
                  ...List.generate(habits.length, (index) {
                    final item = habits[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: OverviewHabitCard(
                        stats: item,
                        isToggling: state.togglingHabitIds.contains(
                          item.habit.id,
                        ),
                        onToggleToday: () {
                          if (ownerId == null) return;
                          HapticFeedback.lightImpact();
                          context.read<HabitsBloc>().add(
                            TogglePersonalHabitCompletionEvent(
                              habitId: item.habit.id,
                              ownerId: ownerId,
                            ),
                          );
                        },
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  HabitDetailPage(habitId: item.habit.id),
                            ),
                          );
                        },
                      ),
                    );
                  }),
              ],
            ),
          );
        },
      ),
    );
  }
}
