import 'package:bizos/features/personal_life/presentation/widgets/personal_feature_icons.dart';
import 'package:bizos/features/personal_life/presentation/widgets/personal_feature_tile_card.dart';
import 'package:material_ui/material_ui.dart';

class PersonalFeatureGrid extends StatelessWidget {
  final int completedTasks;
  final int totalTasks;
  final int completedHabits;
  final int totalHabits;
  final double currentWaterLiters;
  final double goalWaterLiters;
  final int streakDays;
  final VoidCallback onTasksTap;
  final VoidCallback onHabitsTap;
  final VoidCallback onWaterTap;
  final VoidCallback onDiaryTap;
  final VoidCallback onTimeMarkTap;
  final VoidCallback onStreakTap;

  const PersonalFeatureGrid({
    super.key,
    required this.completedTasks,
    required this.totalTasks,
    required this.completedHabits,
    required this.totalHabits,
    required this.currentWaterLiters,
    required this.goalWaterLiters,
    required this.streakDays,
    required this.onTasksTap,
    required this.onHabitsTap,
    required this.onWaterTap,
    required this.onDiaryTap,
    required this.onTimeMarkTap,
    required this.onStreakTap,
  });

  String _formatLiters(double liters) {
    if (liters == liters.roundToDouble()) {
      return '${liters.toStringAsFixed(1)} L';
    }
    return '${liters.toStringAsFixed(1)} L';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: PersonalFeatureTileCard(
                  icon: const PersonalTasksBadgeIcon(),
                  title: 'Tasks',
                  subtitle: '$completedTasks / $totalTasks',
                  onTap: onTasksTap,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PersonalFeatureTileCard(
                  icon: const PersonalHabitsTargetIcon(),
                  title: 'Habits',
                  subtitle: '$completedHabits / $totalHabits',
                  onTap: onHabitsTap,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PersonalFeatureTileCard(
                  icon: const PersonalWaterDropIcon(),
                  title: 'Water',
                  subtitleWidget: RichText(
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF64748B),
                      ),
                      children: [
                        TextSpan(
                          text: _formatLiters(currentWaterLiters),
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? Colors.white
                                : const Color(0xFF0F172A),
                          ),
                        ),
                        TextSpan(
                          text: ' / ${_formatLiters(goalWaterLiters)}',
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                  onTap: onWaterTap,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: PersonalFeatureTileCard(
                  icon: const PersonalDiaryBookIcon(),
                  title: 'Diary',
                  onTap: onDiaryTap,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PersonalFeatureTileCard(
                  icon: const PersonalTimeMarkClockIcon(),
                  title: 'Time Mark',
                  onTap: onTimeMarkTap,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PersonalFeatureTileCard(
                  icon: const PersonalStreakFlameIcon(),
                  title: 'Streak',
                  subtitle: '$streakDays ${streakDays == 1 ? 'Day' : 'Days'}',
                  onTap: onStreakTap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
