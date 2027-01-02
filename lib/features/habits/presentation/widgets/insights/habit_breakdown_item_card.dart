import 'package:bizos/core/widgets/app_surface_card.dart';
import 'package:bizos/core/widgets/rounded_image_card.dart';
import 'package:bizos/features/habits/domain/entities/personal_habit_entity.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_icon_catalog.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_theme_constants.dart';
import 'package:material_ui/material_ui.dart';

class HabitBreakdownItemCard extends StatelessWidget {
  final HabitComputedStats stats;
  final double completionRatio;
  final VoidCallback onTap;

  const HabitBreakdownItemCard({
    super.key,
    required this.stats,
    required this.completionRatio,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ratePct = (completionRatio * 100).round().clamp(0, 100);

    return AppSurfaceCard(
      showShadow: false,
      padding: const EdgeInsets.all(15),
      onTap: onTap,
      child: Column(
        children: [
          Row(
            children: [
              HabitIconBadge(
                iconKey: stats.habit.iconKey,
                size: 46,
                iconSize: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stats.habit.name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${stats.totalCompletions} completions · ${stats.totalXp} XP',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              RoundedImageContainer(
                imageAsset: stats.levelConfig.badgeAsset,
                size: 36,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.local_fire_department_rounded,
                size: 16,
                color: Color(0xFFF97316),
              ),
              const SizedBox(width: 4),
              Text(
                '${stats.currentStreak}d streak',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: completionRatio,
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
              Text(
                '$ratePct%',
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
