import 'dart:async';

import 'package:bizos/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:bizos/features/habits/presentation/bloc/habits_bloc.dart';
import 'package:bizos/features/habits/presentation/bloc/habits_event.dart';
import 'package:bizos/features/habits/presentation/bloc/habits_state.dart';
import 'package:bizos/features/personal_life/domain/entities/personal_time_greeting_entity.dart';
import 'package:bizos/features/personal_life/domain/usecases/resolve_personal_time_greeting_usecase.dart';
import 'package:bizos/features/personal_life/presentation/bloc/personal_life_bloc.dart';
import 'package:bizos/features/personal_life/presentation/bloc/personal_life_event.dart';
import 'package:bizos/features/personal_life/presentation/bloc/personal_life_state.dart';
import 'package:bizos/features/personal_life/presentation/pages/personal_diary_page.dart';
import 'package:bizos/features/personal_life/presentation/pages/personal_habits_page.dart';
import 'package:bizos/features/personal_life/presentation/pages/personal_life_overview_page.dart';
import 'package:bizos/features/personal_life/presentation/pages/personal_streak_page.dart';
import 'package:bizos/features/personal_life/presentation/pages/personal_time_mark_page.dart';
import 'package:bizos/features/personal_life/presentation/pages/personal_water_tracker_page.dart';
import 'package:bizos/features/personal_life/presentation/widgets/personal_dashboard_customize_sheet.dart';
import 'package:bizos/features/personal_life/presentation/widgets/personal_feature_grid.dart';
import 'package:bizos/features/personal_life/presentation/widgets/personal_floating_add_button.dart';
import 'package:bizos/features/personal_life/presentation/widgets/personal_sunrise_hills_banner.dart';
import 'package:bizos/features/personal_life/presentation/widgets/personal_todays_focus_section.dart';
import 'package:bizos/features/subscription/domain/enities/subscription_access.dart';
import 'package:bizos/features/subscription/presentation/bloc/subscription_bloc.dart';
import 'package:bizos/features/subscription/presentation/pages/compare_features_page.dart';
import 'package:bizos/features/subscription/presentation/pages/subscription_page.dart';
import 'package:bizos/features/task/data/models/task_model.dart';
import 'package:bizos/features/task/presentation/bloc/personal_task_bloc.dart';
import 'package:bizos/features/task/presentation/bloc/personal_task_event.dart';
import 'package:bizos/features/task/presentation/bloc/personal_task_state.dart';
import 'package:bizos/features/task/presentation/screens/personal_todo_screen.dart';
import 'package:bizos/features/task/presentation/widgets/personal_task_form_sheet.dart';
import 'package:bizos/features/task/presentation/widgets/personal_todo_locked_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class PersonalLifeDashboardPage extends StatefulWidget {
  final DateTime? overrideCurrentTime;

  const PersonalLifeDashboardPage({super.key, this.overrideCurrentTime});

  @override
  State<PersonalLifeDashboardPage> createState() =>
      PersonalLifeDashboardPageState();
}

class PersonalLifeDashboardPageState extends State<PersonalLifeDashboardPage>
    with WidgetsBindingObserver {
  final ResolvePersonalTimeGreetingUseCase _resolveGreetingUseCase =
      const ResolvePersonalTimeGreetingUseCase();
  late DateTime _currentTime;
  late PersonalTimeGreetingEntity _greetingTheme;
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _currentTime = widget.overrideCurrentTime ?? DateTime.now();
    _greetingTheme = _resolveGreetingUseCase(_currentTime);

    if (widget.overrideCurrentTime == null) {
      _clockTimer = Timer.periodic(
        const Duration(seconds: 30),
        (_) => _refreshTimeGreeting(),
      );
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final user = context.read<AuthBloc>().state.user;
      final subscription = context.read<SubscriptionBloc>().state.subscription;
      final isPremium = SubscriptionAccess.canAccessPersonalTodo(subscription);

      if (context.read<PersonalLifeBloc>().state is PersonalLifeInitial) {
        context.read<PersonalLifeBloc>().add(const LoadPersonalLifeEvent());
      }

      if (user != null && isPremium) {
        final taskState = context.read<PersonalTaskBloc>().state;
        if (taskState is PersonalTaskInitial) {
          context.read<PersonalTaskBloc>().add(
            FetchPersonalTasksEvent(user.id),
          );
        }
        try {
          final habitsBloc = context.read<HabitsBloc>();
          if (habitsBloc.state.status == HabitsStatus.initial ||
              habitsBloc.state.ownerId != user.id) {
            habitsBloc.add(LoadHabitsDashboardEvent(ownerId: user.id));
          }
        } catch (_) {}
      }
    });
  }

  @override
  void didUpdateWidget(covariant PersonalLifeDashboardPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.overrideCurrentTime != oldWidget.overrideCurrentTime) {
      _refreshTimeGreeting();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshTimeGreeting();
    }
  }

  void _refreshTimeGreeting() {
    if (!mounted) return;
    final nextNow = widget.overrideCurrentTime ?? DateTime.now();
    final nextTheme = _resolveGreetingUseCase(nextNow);
    final dayChanged = !_isSameDay(nextNow, _currentTime);
    if (nextTheme != _greetingTheme || dayChanged) {
      setState(() {
        _currentTime = nextNow;
        _greetingTheme = nextTheme;
      });
    }
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  bool _isToday(DateTime date) {
    return _isSameDay(date, _currentTime);
  }

  void _openFullTasksPage() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const PersonalToDoScreen(showAppBar: true),
      ),
    );
  }

  void _openCreateTaskSheet(String userId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PersonalTaskFormSheet(
        userId: userId,
        initialDate: DateTime.now(),
        onSave: (task) {
          context.read<PersonalTaskBloc>().add(CreatePersonalTaskEvent(task));
        },
      ),
    );
  }

  void _openEditTaskSheet(String userId, TaskModel task) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PersonalTaskFormSheet(
        userId: userId,
        task: task,
        onSave: (updated) {
          context.read<PersonalTaskBloc>().add(
            UpdatePersonalTaskEvent(updated),
          );
        },
      ),
    );
  }

  void _openCustomizeSheet(int currentGoalMl, int currentFocusLimit) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PersonalDashboardCustomizeSheet(
        initialWaterGoalMl: currentGoalMl,
        initialFocusLimit: currentFocusLimit,
        onSave: (waterGoalMl, focusLimit) {
          context.read<PersonalLifeBloc>()
            ..add(UpdateWaterGoalEvent(waterGoalMl))
            ..add(UpdateFocusTaskLimitEvent(focusLimit));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final user = authState.user;
    if (user == null) return const SizedBox.shrink();

    final subscription = context.watch<SubscriptionBloc>().state.subscription;
    final isPremium = SubscriptionAccess.canAccessPersonalTodo(subscription);

    if (!isPremium) {
      return Scaffold(
        body: SafeArea(
          child: PersonalToDoLockedView(
            onUpgradePressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SubscriptionPage()),
              );
            },
            onComparePressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CompareFeaturesPage()),
              );
            },
          ),
        ),
      );
    }

    final taskState = context.watch<PersonalTaskBloc>().state;
    final List<TaskModel> todayTasks = taskState is PersonalTaskLoaded
        ? taskState.tasks.where((t) => _isToday(t.dueDate)).toList()
        : <TaskModel>[];

    todayTasks.sort((a, b) => a.dueDate.compareTo(b.dueDate));

    final completedTasksCount = todayTasks.where((t) => t.isCompleted).length;
    final totalTasksCount = todayTasks.length;

    return Scaffold(
      floatingActionButton: PersonalFloatingAddButton(
        onPressed: () => _openCreateTaskSheet(user.id),
      ),
      body: BlocBuilder<PersonalLifeBloc, PersonalLifeState>(
        builder: (context, personalState) {
          final overview = personalState is PersonalLifeLoaded
              ? personalState.overview
              : null;

          HabitsState? habitsState;
          try {
            habitsState = context.watch<HabitsBloc>().state;
          } catch (_) {
            habitsState = null;
          }
          final habitsSnapshot = habitsState?.snapshot;

          final completedHabits =
              habitsSnapshot?.completedTodayCount ??
              overview?.completedHabitsCount ??
              0;
          final totalHabits =
              habitsSnapshot?.totalHabitsCount ??
              overview?.totalHabitsCount ??
              0;
          final currentWaterLiters = overview?.waterIntake.currentLiters ?? 1.2;
          final goalWaterLiters = overview?.waterIntake.goalLiters ?? 2.5;
          final streakDays =
              habitsSnapshot?.overallCurrentStreak ??
              overview?.streak.currentStreakDays ??
              0;
          final focusLimit = overview?.focusTaskLimit ?? 3;
          final waterGoalMl = overview?.waterIntake.goalMl ?? 2500;

          final focusTasks = todayTasks.take(focusLimit).toList();

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 92),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PersonalSunriseHillsBanner(
                  greetingTheme: _greetingTheme,
                  currentTime: _currentTime,
                  onCustomizeTap: () =>
                      _openCustomizeSheet(waterGoalMl, focusLimit),
                  onPersonalLifeTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const PersonalLifeOverviewPage(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                PersonalFeatureGrid(
                  completedTasks: completedTasksCount,
                  totalTasks: totalTasksCount,
                  completedHabits: completedHabits,
                  totalHabits: totalHabits,
                  currentWaterLiters: currentWaterLiters,
                  goalWaterLiters: goalWaterLiters,
                  streakDays: streakDays,
                  onTasksTap: _openFullTasksPage,
                  onHabitsTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const PersonalHabitsPage(),
                      ),
                    );
                  },
                  onWaterTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const PersonalWaterTrackerPage(),
                      ),
                    );
                  },
                  onDiaryTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const PersonalDiaryPage(),
                      ),
                    );
                  },
                  onTimeMarkTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const PersonalTimeMarkPage(),
                      ),
                    );
                  },
                  onStreakTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const PersonalStreakPage(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 22),
                PersonalTodaysFocusSection(
                  focusTasks: focusTasks,
                  onViewAllTap: _openFullTasksPage,
                  onToggleTask: (task) {
                    context.read<PersonalTaskBloc>().add(
                      TogglePersonalTaskStatusEvent(task),
                    );
                  },
                  onTaskTap: (task) => _openEditTaskSheet(user.id, task),
                  onAddFirstTaskTap: () => _openCreateTaskSheet(user.id),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
