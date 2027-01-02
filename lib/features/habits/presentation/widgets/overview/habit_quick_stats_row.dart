import 'package:bizos/core/widgets/app_surface_card.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_theme_constants.dart';
import 'package:material_ui/material_ui.dart';

class HabitQuickStatsRow extends StatelessWidget {
  final int streakDays;
  final int totalHabits;
  final int completionPercent;
  final int badgesCount;
  final VoidCallback onStreakTap;
  final VoidCallback onHabitsTap;
  final VoidCallback onCompletionTap;
  final VoidCallback onBadgesTap;

  const HabitQuickStatsRow({
    super.key,
    required this.streakDays,
    required this.totalHabits,
    required this.completionPercent,
    required this.badgesCount,
    required this.onStreakTap,
    required this.onHabitsTap,
    required this.onCompletionTap,
    required this.onBadgesTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: HabitQuickStatTile(
            iconWidget: const Icon(
              Icons.local_fire_department_rounded,
              color: Color(0xFFF97316),
              size: 26,
            ),
            value: '$streakDays ${streakDays == 1 ? 'Day' : 'Days'}',
            label: 'Streak',
            onTap: onStreakTap,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: HabitQuickStatTile(
            iconWidget: const Icon(
              Icons.layers_rounded,
              color: kHabitGreen,
              size: 26,
            ),
            value: '$totalHabits',
            label: 'Habits',
            onTap: onHabitsTap,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: HabitQuickStatTile(
            iconWidget: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                value: (completionPercent / 100).clamp(0.0, 1.0),
                strokeWidth: 3.4,
                backgroundColor: const Color(0xFFE2E8F0),
                valueColor: const AlwaysStoppedAnimation<Color>(kHabitGreen),
              ),
            ),
            value: '$completionPercent%',
            label: 'Completion',
            onTap: onCompletionTap,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: HabitQuickStatTile(
            iconWidget: const Icon(
              Icons.military_tech_rounded,
              color: Color(0xFFF59E0B),
              size: 26,
            ),
            value: '$badgesCount',
            label: 'Badges',
            onTap: onBadgesTap,
          ),
        ),
      ],
    );
  }
}

class HabitQuickStatTile extends StatelessWidget {
  final Widget iconWidget;
  final String value;
  final String label;
  final VoidCallback? onTap;

  const HabitQuickStatTile({
    super.key,
    required this.iconWidget,
    required this.value,
    required this.label,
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
          SizedBox(height: 26, child: Center(child: iconWidget)),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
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
