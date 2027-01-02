import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/core/widgets/app_bottom_sheet_container.dart';
import 'package:bizos/core/widgets/rounded_image_card.dart';
import 'package:bizos/features/habits/domain/entities/habit_level_entity.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_theme_constants.dart';
import 'package:material_ui/material_ui.dart';

void showHabitLevelRoadmapSheet(
  BuildContext context, {
  required int currentLevel,
  required int activeDays,
  HabitLevelConfig? initialSelected,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => HabitLevelRoadmapSheet(
      currentLevel: currentLevel,
      activeDays: activeDays,
      initialSelected: initialSelected,
    ),
  );
}

class HabitLevelRoadmapSheet extends StatelessWidget {
  final int currentLevel;
  final int activeDays;
  final HabitLevelConfig? initialSelected;

  const HabitLevelRoadmapSheet({
    super.key,
    required this.currentLevel,
    required this.activeDays,
    this.initialSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppBottomSheetContainer(
      title: 'Habit Levels Roadmap',
      subtitle:
          'You currently have $activeDays active consistency ${activeDays == 1 ? 'day' : 'days'}.',
      showCloseButton: true,
      maxHeightFactor: 0.80,
      child: ListView.separated(
        shrinkWrap: true,
        itemCount: HabitLevelConfig.allLevels.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, index) {
          final cfg = HabitLevelConfig.allLevels[index];
          final unlocked = cfg.level <= currentLevel;
          final isCurrent = cfg.level == currentLevel;

          return RoundedImageCard(
            imageAsset: cfg.backgroundAsset,
            imageOpacity: unlocked ? 0.30 : 0.14,
            borderRadius: 18,
            padding: const EdgeInsets.all(12),
            border: Border.all(
              color: isCurrent
                  ? kHabitGreen
                  : (isDark ? AppTheme.darkBorder : const Color(0xFFE2E8F0)),
              width: isCurrent ? 1.8 : 1,
            ),
            child: Row(
              children: [
                RoundedImageContainer(
                  imageAsset: cfg.badgeAsset,
                  size: 52,
                  opacity: unlocked ? 1.0 : 0.48,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              'Level ${cfg.level} · ${cfg.title}',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: isDark
                                    ? Colors.white
                                    : const Color(0xFF0F172A),
                              ),
                            ),
                          ),
                          if (isCurrent) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: kHabitGreen,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text(
                                'Current',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        cfg.subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? const Color(0xFFCBD5E1)
                              : const Color(0xFF475569),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        cfg.minDays == 0
                            ? 'Unlocked at start · 0+ XP'
                            : 'Requires ${cfg.minDays}+ active days · ${cfg.minXp}+ XP',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: unlocked
                              ? kHabitGreenDark
                              : const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  unlocked
                      ? Icons.check_circle_rounded
                      : Icons.lock_outline_rounded,
                  color: unlocked ? kHabitGreen : const Color(0xFF94A3B8),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
