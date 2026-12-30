import 'package:bizos/core/widgets/empty_state.dart';
import 'package:bizos/features/personal_life/presentation/bloc/personal_life_bloc.dart';
import 'package:bizos/features/personal_life/presentation/bloc/personal_life_event.dart';
import 'package:bizos/features/personal_life/presentation/bloc/personal_life_state.dart';
import 'package:bizos/features/personal_life/presentation/widgets/habit_item_card.dart';
import 'package:bizos/features/personal_life/presentation/widgets/personal_floating_add_button.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class PersonalHabitsPage extends StatelessWidget {
  const PersonalHabitsPage({super.key});

  void _openAddHabitSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddHabitSheet(
        onSave: (title, category, targetLabel) {
          context.read<PersonalLifeBloc>().add(
            AddHabitEvent(
              title: title,
              category: category,
              targetLabel: targetLabel,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Daily Habits')),
      floatingActionButton: PersonalFloatingAddButton(
        onPressed: () => _openAddHabitSheet(context),
      ),
      body: BlocBuilder<PersonalLifeBloc, PersonalLifeState>(
        builder: (context, state) {
          if (state is! PersonalLifeLoaded) {
            return const Center(child: CircularProgressIndicator());
          }

          final habits = state.overview.habits;
          final completed = state.overview.completedHabitsCount;
          final total = state.overview.totalHabitsCount;
          final progress = total > 0 ? completed / total : 0.0;

          return Column(
            children: [
              Container(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [const Color(0xFF2C1616), const Color(0xFF1A1215)]
                        : [const Color(0xFFFEF2F2), const Color(0xFFFFF5F5)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF7F1D1D)
                        : const Color(0xFFFECACA),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '$completed of $total habits completed today',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? Colors.white
                                : const Color(0xFF7F1D1D),
                          ),
                        ),
                        Text(
                          '${(progress * 100).round()}%',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFFDC2626),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: isDark
                            ? Colors.white.withValues(alpha: 0.1)
                            : Colors.white,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFFEF4444),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: habits.isEmpty
                    ? const EmptyState(
                        icon: Icons.track_changes_rounded,
                        title: 'No Habits Yet',
                        message:
                            'Tap + to build positive daily routines and track streaks.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                        physics: const BouncingScrollPhysics(),
                        itemCount: habits.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final habit = habits[index];
                          return HabitItemCard(
                            habit: habit,
                            onToggle: () {
                              context.read<PersonalLifeBloc>().add(
                                ToggleHabitEvent(habit.id),
                              );
                            },
                            onDelete: () {
                              context.read<PersonalLifeBloc>().add(
                                DeleteHabitEvent(habit.id),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
