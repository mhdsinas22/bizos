import 'package:bizos/core/widgets/app_surface_card.dart';
import 'package:bizos/features/habits/domain/services/habit_analytics_calculator.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_icon_catalog.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_theme_constants.dart';
import 'package:material_ui/material_ui.dart';

class HabitPerformanceCard extends StatelessWidget {
  final HabitInsightsReport report;
  final ValueChanged<String> onHabitTap;

  const HabitPerformanceCard({
    super.key,
    required this.report,
    required this.onHabitTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppSurfaceCard(
      showShadow: false,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Habit Performance',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 12),
          if (report.habitPerformances.isEmpty)
            Text(
              'No habits created yet.',
              style: TextStyle(
                fontSize: 13,
                color: isDark
                    ? const Color(0xFF94A3B8)
                    : const Color(0xFF64748B),
              ),
            )
          else
            ...report.habitPerformances.map((entry) {
              final hStats = entry.key;
              final pct = (entry.value * 100).round().clamp(0, 100);
              return Padding(
                padding: const EdgeInsets.only(bottom: 11),
                child: InkWell(
                  onTap: () => onHabitTap(hStats.habit.id),
                  borderRadius: BorderRadius.circular(12),
                  child: Row(
                    children: [
                      HabitIconBadge(
                        iconKey: hStats.habit.iconKey,
                        size: 34,
                        iconSize: 18,
                        borderRadius: 10,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 4,
                        child: Text(
                          hStats.habit.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? Colors.white
                                : const Color(0xFF0F172A),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 4,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: entry.value,
                            minHeight: 8,
                            backgroundColor: isDark
                                ? Colors.white12
                                : const Color(0xFFE8EEF5),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              kHabitGreen,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 38,
                        child: Text(
                          '$pct%',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? Colors.white
                                : const Color(0xFF0F172A),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
