import 'package:bizos/features/habits/presentation/bloc/habits_bloc.dart';
import 'package:bizos/features/habits/presentation/bloc/habits_state.dart';
import 'package:bizos/features/personal_life/presentation/bloc/personal_life_bloc.dart';
import 'package:bizos/features/personal_life/presentation/bloc/personal_life_state.dart';
import 'package:bizos/features/personal_life/presentation/pages/personal_diary_page.dart';
import 'package:bizos/features/personal_life/presentation/pages/personal_habits_page.dart';
import 'package:bizos/features/personal_life/presentation/pages/personal_streak_page.dart';
import 'package:bizos/features/personal_life/presentation/pages/personal_time_mark_page.dart';
import 'package:bizos/features/personal_life/presentation/pages/personal_water_tracker_page.dart';
import 'package:bizos/features/personal_life/presentation/widgets/personal_feature_icons.dart';
import 'package:bizos/features/personal_life/presentation/widgets/personal_overview_summary_card.dart';
import 'package:bizos/features/task/data/models/task_model.dart';
import 'package:bizos/features/task/presentation/bloc/personal_task_bloc.dart';
import 'package:bizos/features/task/presentation/bloc/personal_task_state.dart';
import 'package:bizos/features/task/presentation/screens/personal_todo_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class PersonalLifeOverviewPage extends StatelessWidget {
  const PersonalLifeOverviewPage({super.key});

  bool _isToday(DateTime d) {
    final now = DateTime.now();
    return d.year == now.year && d.month == now.month && d.day == now.day;
  }

  @override
  Widget build(BuildContext context) {
    final taskState = context.watch<PersonalTaskBloc>().state;
    final List<TaskModel> todayTasks = taskState is PersonalTaskLoaded
        ? taskState.tasks.where((t) => _isToday(t.dueDate)).toList()
        : const [];
    final completedTasks = todayTasks.where((t) => t.isCompleted).length;
    final totalTasks = todayTasks.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Personal Life')),
      body: BlocBuilder<PersonalLifeBloc, PersonalLifeState>(
        builder: (context, state) {
          if (state is! PersonalLifeLoaded) {
            return const Center(child: CircularProgressIndicator());
          }

          final overview = state.overview;
          HabitsState? habitsState;
          try {
            habitsState = context.watch<HabitsBloc>().state;
          } catch (_) {
            habitsState = null;
          }
          final habitsSnapshot = habitsState?.snapshot;
          final completedHabits =
              habitsSnapshot?.completedTodayCount ??
              overview.completedHabitsCount;
          final totalHabits =
              habitsSnapshot?.totalHabitsCount ?? overview.totalHabitsCount;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            physics: const BouncingScrollPhysics(),
            children: [
              PersonalOverviewSummaryCard(
                completedTasks: completedTasks,
                totalTasks: totalTasks,
                completedHabits: completedHabits,
                totalHabits: totalHabits,
                waterProgress: overview.waterIntake.progress,
                streakDays:
                    habitsSnapshot?.overallCurrentStreak ??
                    overview.streak.currentStreakDays,
              ),
              const SizedBox(height: 20),
              PersonalModuleLinkTile(
                icon: const PersonalTasksBadgeIcon(size: 40),
                title: 'Personal Tasks',
                subtitle: '$completedTasks of $totalTasks tasks completed today',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          const PersonalToDoScreen(showAppBar: true),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              PersonalModuleLinkTile(
                icon: const PersonalHabitsTargetIcon(size: 40),
                title: 'Habits',
                subtitle:
                    '$completedHabits of $totalHabits habits completed today',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const PersonalHabitsPage(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              PersonalModuleLinkTile(
                icon: const PersonalWaterDropIcon(size: 40),
                title: 'Hydration Tracker',
                subtitle:
                    '${overview.waterIntake.currentLiters.toStringAsFixed(1)} L / ${overview.waterIntake.goalLiters.toStringAsFixed(1)} L logged today',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const PersonalWaterTrackerPage(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              PersonalModuleLinkTile(
                icon: const PersonalDiaryBookIcon(size: 40),
                title: 'Personal Diary',
                subtitle: '${overview.diaryEntries.length} reflections saved',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const PersonalDiaryPage(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              PersonalModuleLinkTile(
                icon: const PersonalTimeMarkClockIcon(size: 40),
                title: 'Time Marks',
                subtitle: '${overview.timeMarks.length} milestones stamped today',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const PersonalTimeMarkPage(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              PersonalModuleLinkTile(
                icon: const PersonalStreakFlameIcon(size: 40),
                title: 'Consistency Streak',
                subtitle:
                    '${overview.streak.currentStreakDays} days active · Best ${overview.streak.longestStreakDays} days',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const PersonalStreakPage(),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
