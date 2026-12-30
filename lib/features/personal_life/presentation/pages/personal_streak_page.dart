import 'package:bizos/features/personal_life/presentation/bloc/personal_life_bloc.dart';
import 'package:bizos/features/personal_life/presentation/bloc/personal_life_event.dart';
import 'package:bizos/features/personal_life/presentation/bloc/personal_life_state.dart';
import 'package:bizos/features/personal_life/presentation/widgets/streak_widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class PersonalStreakPage extends StatelessWidget {
  const PersonalStreakPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Consistency Streak')),
      body: BlocBuilder<PersonalLifeBloc, PersonalLifeState>(
        builder: (context, state) {
          if (state is! PersonalLifeLoaded) {
            return const Center(child: CircularProgressIndicator());
          }

          final streak = state.overview.streak;
          final best = streak.longestStreakDays > streak.currentStreakDays
              ? streak.longestStreakDays
              : streak.currentStreakDays;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            physics: const BouncingScrollPhysics(),
            children: [
              StreakHeroBannerCard(
                streak: streak,
                onCheckIn: () {
                  context.read<PersonalLifeBloc>().add(
                    const CheckInStreakEvent(),
                  );
                },
              ),
              const SizedBox(height: 18),
              StreakWeekStripCard(weekActivity: streak.currentWeekActivity),
              const SizedBox(height: 22),
              Text(
                'Milestones',
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 12),
              StreakMilestoneCard(
                targetDays: 3,
                title: 'Momentum Starter',
                unlocked: best >= 3,
              ),
              const SizedBox(height: 10),
              StreakMilestoneCard(
                targetDays: 7,
                title: 'Full Week Warrior',
                unlocked: best >= 7,
              ),
              const SizedBox(height: 10),
              StreakMilestoneCard(
                targetDays: 14,
                title: 'Two-Week Discipline',
                unlocked: best >= 14,
              ),
              const SizedBox(height: 10),
              StreakMilestoneCard(
                targetDays: 30,
                title: 'Unstoppable Monthly Habit',
                unlocked: best >= 30,
              ),
            ],
          );
        },
      ),
    );
  }
}
