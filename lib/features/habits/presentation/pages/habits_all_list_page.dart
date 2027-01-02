import 'package:bizos/core/widgets/empty_state.dart';
import 'package:bizos/core/widgets/gradient_cta_button.dart';
import 'package:bizos/core/widgets/segmented_pill_tabs.dart';
import 'package:bizos/features/habits/domain/entities/personal_habit_entity.dart';
import 'package:bizos/features/habits/presentation/bloc/habits_bloc.dart';
import 'package:bizos/features/habits/presentation/bloc/habits_event.dart';
import 'package:bizos/features/habits/presentation/bloc/habits_state.dart';
import 'package:bizos/features/habits/presentation/pages/add_edit_habit_page.dart';
import 'package:bizos/features/habits/presentation/pages/habit_detail_page.dart';
import 'package:bizos/features/habits/presentation/pages/habit_insights_page.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_theme_constants.dart';
import 'package:bizos/features/habits/presentation/widgets/list/detailed_habit_row_card.dart';
import 'package:bizos/features/habits/presentation/widgets/list/overall_streak_hero_banner.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

enum HabitsListFilter { all, active, completed }

/// Habits / Overall Streak list screen.
/// Intentionally has NO bottomNavigationBar because the parent dashboard owns
/// the single application bottom navigation bar.
class HabitsAllListPage extends StatefulWidget {
  final HabitsListFilter initialFilter;

  const HabitsAllListPage({
    super.key,
    this.initialFilter = HabitsListFilter.all,
  });

  @override
  State<HabitsAllListPage> createState() => _HabitsAllListPageState();
}

class _HabitsAllListPageState extends State<HabitsAllListPage> {
  late HabitsListFilter _filter;
  bool _showSearch = false;
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _filter = widget.initialFilter;
    _searchController.addListener(() {
      setState(() => _query = _searchController.text.trim().toLowerCase());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
            tooltip: 'Search Habits',
            onPressed: () {
              setState(() {
                _showSearch = !_showSearch;
                if (!_showSearch) {
                  _searchController.clear();
                }
              });
            },
            icon: Icon(
              _showSearch ? Icons.close_rounded : Icons.search_rounded,
              size: 23,
            ),
          ),
          IconButton(
            tooltip: 'Habit Insights',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const HabitInsightsPage()),
              );
            },
            icon: const Icon(Icons.bar_chart_rounded, size: 22),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<HabitsBloc, HabitsState>(
          builder: (context, state) {
            final snapshot = state.snapshot;
            if (state.status == HabitsStatus.loading && snapshot == null) {
              return const Center(child: CircularProgressIndicator());
            }

            final allHabits = snapshot?.habits ?? const <HabitComputedStats>[];
            final activeCount = allHabits
                .where((h) => !h.isCompletedToday)
                .length;
            final completedCount = allHabits
                .where((h) => h.isCompletedToday)
                .length;
            final overallStreak = snapshot?.overallCurrentStreak ?? 0;

            final filtered = allHabits.where((h) {
              if (_filter == HabitsListFilter.active && h.isCompletedToday) {
                return false;
              }
              if (_filter == HabitsListFilter.completed &&
                  !h.isCompletedToday) {
                return false;
              }
              if (_query.isNotEmpty &&
                  !h.habit.name.toLowerCase().contains(_query)) {
                return false;
              }
              return true;
            }).toList();

            return Column(
              children: [
                if (_showSearch)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    child: TextField(
                      controller: _searchController,
                      autofocus: true,
                      decoration: const InputDecoration(
                        hintText: 'Search habits by name...',
                        prefixIcon: Icon(Icons.search_rounded, size: 20),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                  child: SegmentedPillTabs<HabitsListFilter>(
                    selectedValue: _filter,
                    onChanged: (next) => setState(() => _filter = next),
                    activeColor: kHabitGreen,
                    fontSize: 12.5,
                    options: [
                      SegmentedPillOption(
                        value: HabitsListFilter.all,
                        label: 'All (${allHabits.length})',
                      ),
                      SegmentedPillOption(
                        value: HabitsListFilter.active,
                        label: 'Active ($activeCount)',
                      ),
                      SegmentedPillOption(
                        value: HabitsListFilter.completed,
                        label: 'Completed ($completedCount)',
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 16),
                    children: [
                      OverallStreakHeroBanner(streakDays: overallStreak),
                      const SizedBox(height: 16),
                      if (filtered.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 32),
                          child: EmptyState(
                            icon: Icons.track_changes_rounded,
                            title: allHabits.isEmpty
                                ? 'No Habits Created Yet'
                                : 'No Matching Habits',
                            message: allHabits.isEmpty
                                ? 'Tap "+ Add Habit" below to start building consistent routines.'
                                : 'Try switching filter tabs or clearing your search.',
                          ),
                        )
                      else
                        ...List.generate(filtered.length, (index) {
                          final item = filtered[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: DetailedHabitRowCard(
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
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                  child: GradientCtaButton(
                    label: 'Add Habit',
                    icon: Icons.add_rounded,
                    height: 52,
                    borderRadius: 26,
                    gradientColors: kHabitGradientColors,
                    shadowColor: kHabitGreen,
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AddEditHabitPage(),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
