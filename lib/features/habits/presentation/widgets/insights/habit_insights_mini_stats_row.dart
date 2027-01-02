import 'package:bizos/core/widgets/app_surface_card.dart';
import 'package:bizos/core/widgets/rounded_image_card.dart';
import 'package:bizos/features/habits/domain/entities/personal_habit_entity.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_theme_constants.dart';
import 'package:material_ui/material_ui.dart';

class HabitInsightsMiniStatsRow extends StatelessWidget {
  final HabitsDashboardSnapshot snapshot;
  final VoidCallback onBadgesTap;
  final VoidCallback onLevelTap;

  const HabitInsightsMiniStatsRow({
    super.key,
    required this.snapshot,
    required this.onBadgesTap,
    required this.onLevelTap,
  });

  @override
  Widget build(BuildContext context) {
    final overallLevel = snapshot.overallLevel;

    return Row(
      children: [
        Expanded(
          child: HabitInsightsMiniStatCard(
            icon: const Icon(
              Icons.local_fire_department_rounded,
              color: Color(0xFFF97316),
              size: 24,
            ),
            value: '${snapshot.overallCurrentStreak}',
            line1: 'Current',
            line2: 'Streak',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: HabitInsightsMiniStatCard(
            icon: const Icon(
              Icons.layers_rounded,
              color: kHabitGreen,
              size: 24,
            ),
            value: '${snapshot.totalHabitsCount}',
            line1: 'Total',
            line2: 'Habits',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: HabitInsightsMiniStatCard(
            icon: const Icon(
              Icons.military_tech_rounded,
              color: Color(0xFFF59E0B),
              size: 24,
            ),
            value: '${snapshot.unlockedBadgesCount}',
            line1: 'Badges',
            line2: 'Earned',
            onTap: onBadgesTap,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: HabitInsightsMiniStatCard(
            icon: RoundedImageContainer(
              imageAsset: overallLevel.badgeAsset,
              size: 24,
            ),
            value: 'Level ${overallLevel.level}',
            line1: overallLevel.title,
            line2: '',
            onTap: onLevelTap,
          ),
        ),
      ],
    );
  }
}

class HabitInsightsMiniStatCard extends StatelessWidget {
  final Widget icon;
  final String value;
  final String line1;
  final String line2;
  final VoidCallback? onTap;

  const HabitInsightsMiniStatCard({
    super.key,
    required this.icon,
    required this.value,
    required this.line1,
    required this.line2,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppSurfaceCard(
      borderRadius: 18,
      showShadow: false,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 24, child: Center(child: icon)),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w900,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            line2.isEmpty ? line1 : '$line1\n$line2',
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              height: 1.2,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? const Color(0xFF94A3B8)
                  : const Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }
}
