import 'package:bizos/core/widgets/app_surface_card.dart';
import 'package:bizos/features/habits/domain/entities/personal_habit_entity.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_icon_catalog.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_theme_constants.dart';
import 'package:material_ui/material_ui.dart';

class DetailedHabitRowCard extends StatelessWidget {
  final HabitComputedStats stats;
  final bool isToggling;
  final VoidCallback onToggleToday;
  final VoidCallback onTap;

  const DetailedHabitRowCard({
    super.key,
    required this.stats,
    required this.isToggling,
    required this.onToggleToday,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final habit = stats.habit;
    final completed = stats.isCompletedToday;

    return AppSurfaceCard(
      borderRadius: 20,
      padding: const EdgeInsets.all(15),
      onTap: onTap,
      child: Column(
        children: [
          Row(
            children: [
              HabitIconBadge(
                iconKey: habit.iconKey,
                size: 46,
                iconSize: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 13,
                          color: isDark
                              ? const Color(0xFF94A3B8)
                              : const Color(0xFF64748B),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            habit.scheduleAndTargetSubtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: isDark
                                  ? const Color(0xFF94A3B8)
                                  : const Color(0xFF64748B),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: isToggling ? null : onToggleToday,
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: completed ? kHabitGreen : Colors.transparent,
                    border: Border.all(
                      color: completed ? kHabitGreen : const Color(0xFF94A3B8),
                      width: 2,
                    ),
                  ),
                  child: completed
                      ? const Icon(
                          Icons.check_rounded,
                          size: 18,
                          color: Colors.white,
                        )
                      : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              const Icon(
                Icons.local_fire_department_rounded,
                size: 18,
                color: Color(0xFFF97316),
              ),
              const SizedBox(width: 4),
              Text(
                '${stats.currentStreak} ${stats.currentStreak == 1 ? 'Day' : 'Days'}',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: stats.completionRate,
                    minHeight: 8,
                    backgroundColor: isDark
                        ? Colors.white.withValues(alpha: 0.10)
                        : const Color(0xFFE8EEF5),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      kHabitGreen,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${stats.completionPercent}%',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
