import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/features/personal_life/presentation/widgets/personal_feature_icons.dart';
import 'package:material_ui/material_ui.dart';

class PersonalOverviewSummaryCard extends StatelessWidget {
  final int completedTasks;
  final int totalTasks;
  final int completedHabits;
  final int totalHabits;
  final double waterProgress;
  final int streakDays;

  const PersonalOverviewSummaryCard({
    super.key,
    required this.completedTasks,
    required this.totalTasks,
    required this.completedHabits,
    required this.totalHabits,
    required this.waterProgress,
    required this.streakDays,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final taskRatio = totalTasks > 0 ? completedTasks / totalTasks : 0.0;
    final habitRatio = totalHabits > 0 ? completedHabits / totalHabits : 0.0;
    final overallScore =
        (((taskRatio + habitRatio + waterProgress) / 3) * 100).round();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF1A2F16), const Color(0xFF132211)]
              : [const Color(0xFFECF8E0), const Color(0xFFF6FCEF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? const Color(0xFF2D4F25) : const Color(0xFFCBE8AE),
        ),
      ),
      child: Row(
        children: [
          const PersonalLeafBadgeIcon(size: 60),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Daily Wellness Score: $overallScore%',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : const Color(0xFF1E3A12),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '$completedTasks/$totalTasks Tasks · $completedHabits/$totalHabits Habits · $streakDays Day Streak',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? const Color(0xFFA7DF65)
                        : const Color(0xFF3F7B12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PersonalModuleLinkTile extends StatelessWidget {
  final Widget icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const PersonalModuleLinkTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : const Color(0xFFE8EEF5),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                icon,
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? Colors.white
                              : const Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark
                              ? const Color(0xFF94A3B8)
                              : const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: isDark
                      ? const Color(0xFF64748B)
                      : const Color(0xFF94A3B8),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
