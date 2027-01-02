import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/core/widgets/app_bottom_sheet_container.dart';
import 'package:bizos/features/habits/domain/entities/habit_level_entity.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_theme_constants.dart';
import 'package:material_ui/material_ui.dart';

void showHabitBadgesSheet(
  BuildContext context, {
  required List<HabitAchievementBadge> badges,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => HabitBadgesSheet(badges: badges),
  );
}

class HabitBadgesSheet extends StatelessWidget {
  final List<HabitAchievementBadge> badges;

  const HabitBadgesSheet({super.key, required this.badges});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final unlockedCount = badges.where((b) => b.isUnlocked).length;

    return AppBottomSheetContainer(
      title: 'Achievement Badges ($unlockedCount/${badges.length})',
      showCloseButton: true,
      maxHeightFactor: 0.78,
      child: ListView.separated(
        shrinkWrap: true,
        itemCount: badges.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, index) {
          final badge = badges[index];
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? AppTheme.darkCard : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: badge.isUnlocked
                    ? badge.color.withValues(alpha: 0.45)
                    : (isDark ? AppTheme.darkBorder : const Color(0xFFE2E8F0)),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: badge.isUnlocked
                        ? badge.color.withValues(alpha: 0.16)
                        : const Color(0xFFE2E8F0).withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    badge.icon,
                    color: badge.isUnlocked
                        ? badge.color
                        : const Color(0xFF94A3B8),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        badge.title,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? Colors.white
                              : const Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        badge.description,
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
                Icon(
                  badge.isUnlocked
                      ? Icons.verified_rounded
                      : Icons.lock_outline_rounded,
                  color: badge.isUnlocked
                      ? kHabitGreen
                      : const Color(0xFF94A3B8),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
