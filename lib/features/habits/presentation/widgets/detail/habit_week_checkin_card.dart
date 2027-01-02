import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/core/widgets/app_surface_card.dart';
import 'package:bizos/features/habits/domain/entities/personal_habit_entity.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_theme_constants.dart';
import 'package:material_ui/material_ui.dart';

class HabitWeekCheckinCard extends StatelessWidget {
  final HabitComputedStats stats;
  final ValueChanged<DateTime>? onToggleDate;

  const HabitWeekCheckinCard({
    super.key,
    required this.stats,
    this.onToggleDate,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekMonday = today.subtract(Duration(days: today.weekday - 1));

    return AppSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'This Week',
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
              Text(
                '${stats.thisWeekCompleted} / ${stats.thisWeekScheduled} days',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF475569),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (index) {
              final dayDate = weekMonday.add(Duration(days: index));
              final done = stats.thisWeekDaysCompleted[index];
              final isFuture = dayDate.isAfter(today);
              final isToday = dayDate == today;
              final label = PersonalHabitEntity.shortWeekdayNames[index];

              return GestureDetector(
                onTap: isFuture || onToggleDate == null
                    ? null
                    : () => onToggleDate!(dayDate),
                child: Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: done
                            ? kHabitGreen
                            : (isDark
                                  ? Colors.white.withValues(alpha: 0.05)
                                  : const Color(0xFFF8FAFC)),
                        border: Border.all(
                          color: done
                              ? kHabitGreen
                              : (isToday
                                    ? kHabitGreen.withValues(alpha: 0.65)
                                    : (isDark
                                          ? AppTheme.darkBorder
                                          : const Color(0xFFCBD5E1))),
                          width: isToday && !done ? 1.8 : 1.3,
                        ),
                      ),
                      child: done
                          ? const Icon(
                              Icons.check_rounded,
                              size: 19,
                              color: Colors.white,
                            )
                          : null,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                        color: isToday
                            ? kHabitGreen
                            : (isDark
                                  ? const Color(0xFF94A3B8)
                                  : const Color(0xFF475569)),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
