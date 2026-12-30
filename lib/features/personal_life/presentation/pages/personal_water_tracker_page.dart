import 'package:bizos/features/personal_life/presentation/bloc/personal_life_bloc.dart';
import 'package:bizos/features/personal_life/presentation/bloc/personal_life_event.dart';
import 'package:bizos/features/personal_life/presentation/bloc/personal_life_state.dart';
import 'package:bizos/features/personal_life/presentation/widgets/personal_dashboard_customize_sheet.dart';
import 'package:bizos/features/personal_life/presentation/widgets/water_tracker_widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class PersonalWaterTrackerPage extends StatelessWidget {
  const PersonalWaterTrackerPage({super.key});

  void _openGoalSheet(
    BuildContext context,
    int currentGoalMl,
    int currentFocusLimit,
  ) {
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Water Tracker')),
      body: BlocBuilder<PersonalLifeBloc, PersonalLifeState>(
        builder: (context, state) {
          if (state is! PersonalLifeLoaded) {
            return const Center(child: CircularProgressIndicator());
          }

          final water = state.overview.waterIntake;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            physics: const BouncingScrollPhysics(),
            children: [
              WaterProgressHeroCard(
                summary: water,
                onEditGoal: () => _openGoalSheet(
                  context,
                  water.goalMl,
                  state.overview.focusTaskLimit,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Quick Hydration Add',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  WaterQuickAddChip(
                    amountMl: 200,
                    label: 'Small Cup',
                    onTap: () {
                      context.read<PersonalLifeBloc>().add(
                        const AddWaterIntakeEvent(
                          amountMl: 200,
                          label: 'Small Cup',
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 10),
                  WaterQuickAddChip(
                    amountMl: 300,
                    label: 'Glass',
                    onTap: () {
                      context.read<PersonalLifeBloc>().add(
                        const AddWaterIntakeEvent(
                          amountMl: 300,
                          label: 'Water Glass',
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 10),
                  WaterQuickAddChip(
                    amountMl: 500,
                    label: 'Bottle',
                    onTap: () {
                      context.read<PersonalLifeBloc>().add(
                        const AddWaterIntakeEvent(
                          amountMl: 500,
                          label: 'Water Bottle',
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                "Today's Intake Log",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 12),
              if (water.logs.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Center(
                    child: Text(
                      'Tap any quick button above to log water intake.',
                      style: TextStyle(
                        color: isDark
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF64748B),
                      ),
                    ),
                  ),
                )
              else
                for (final log in water.logs) ...[
                  WaterLogItemTile(
                    log: log,
                    onRemove: () {
                      context.read<PersonalLifeBloc>().add(
                        RemoveWaterLogEvent(log.id),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                ],
            ],
          );
        },
      ),
    );
  }
}
