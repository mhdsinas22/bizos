import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/core/widgets/app_surface_card.dart';
import 'package:bizos/features/habits/domain/entities/personal_habit_entity.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_theme_constants.dart';
import 'package:material_ui/material_ui.dart';

class HabitDetailMetricsCard extends StatelessWidget {
  final HabitComputedStats stats;

  const HabitDetailMetricsCard({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dividerColor = isDark ? AppTheme.darkBorder : const Color(0xFFE8EEF5);

    return AppSurfaceCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: HabitDetailMetricColumn(
                icon: Icons.local_fire_department_rounded,
                iconColor: const Color(0xFFF97316),
                value:
                    '${stats.currentStreak} ${stats.currentStreak == 1 ? 'Day' : 'Days'}',
                label: 'Streak',
              ),
            ),
            VerticalDivider(width: 1, thickness: 1, color: dividerColor),
            Expanded(
              child: HabitDetailMetricColumn(
                icon: Icons.layers_rounded,
                iconColor: kHabitGreen,
                value: '${stats.totalCompletions}',
                label: 'Completions',
              ),
            ),
            VerticalDivider(width: 1, thickness: 1, color: dividerColor),
            Expanded(
              child: HabitDetailMetricColumn(
                icon: Icons.track_changes_rounded,
                iconColor: kHabitGreen,
                value: '${stats.thisMonthPercent}%',
                label: 'This Month',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HabitDetailMetricColumn extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const HabitDetailMetricColumn({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: iconColor, size: 24),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: isDark ? Colors.white : const Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
          ),
        ),
      ],
    );
  }
}
