import 'package:bizos/core/widgets/app_surface_card.dart';
import 'package:bizos/features/habits/domain/services/habit_analytics_calculator.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_insight_metric_tile.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_theme_constants.dart';
import 'package:material_ui/material_ui.dart';

class HabitHighlightsCard extends StatelessWidget {
  final HabitInsightsReport report;
  final ValueChanged<String> onHabitTap;

  const HabitHighlightsCard({
    super.key,
    required this.report,
    required this.onHabitTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bestHabit = report.mostConsistentHabit;

    return AppSurfaceCard(
      showShadow: false,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.emoji_events_rounded,
                color: kHabitGreen,
                size: 20,
              ),
              const SizedBox(width: 7),
              Text(
                'Highlights',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          HabitInsightMetricTile(
            embeddedStyle: true,
            icon: Icons.workspace_premium_rounded,
            iconColor: const Color(0xFFF59E0B),
            iconBg: const Color(0xFFFEF3C7),
            title: 'Longest Streak',
            subtitle:
                '${report.longestStreak} ${report.longestStreak == 1 ? 'day' : 'days'}',
          ),
          const SizedBox(height: 10),
          HabitInsightMetricTile(
            embeddedStyle: true,
            icon: Icons.track_changes_rounded,
            iconColor: kHabitGreen,
            iconBg: kHabitGreenSoft,
            title: 'Most Consistent Habit',
            subtitle: bestHabit != null
                ? '${bestHabit.habit.name} (${report.mostConsistentPercent}%)'
                : 'Complete habits to unlock',
            onTap: bestHabit != null
                ? () => onHabitTap(bestHabit.habit.id)
                : null,
          ),
        ],
      ),
    );
  }
}
