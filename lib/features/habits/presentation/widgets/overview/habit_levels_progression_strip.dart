import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/core/widgets/app_surface_card.dart';
import 'package:bizos/core/widgets/rounded_image_card.dart';
import 'package:bizos/features/habits/domain/entities/habit_level_entity.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_theme_constants.dart';
import 'package:material_ui/material_ui.dart';

class HabitLevelsProgressionStrip extends StatelessWidget {
  final int currentLevel;
  final ValueChanged<HabitLevelConfig>? onLevelTap;

  const HabitLevelsProgressionStrip({
    super.key,
    required this.currentLevel,
    this.onLevelTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppSurfaceCard(
      borderRadius: 22,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 24,
            right: 24,
            top: 24,
            child: Row(
              children: List.generate(5, (index) {
                final completed = (index + 1) < currentLevel;
                return Expanded(
                  child: Container(
                    height: 3,
                    color: completed
                        ? kHabitGreen.withValues(alpha: 0.55)
                        : (isDark ? Colors.white12 : const Color(0xFFE2E8F0)),
                  ),
                );
              }),
            ),
          ),
          Row(
            children: HabitLevelConfig.allLevels.map((cfg) {
              return Expanded(
                child: HabitLevelStepItem(
                  config: cfg,
                  currentLevel: currentLevel,
                  onTap: onLevelTap != null ? () => onLevelTap!(cfg) : null,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class HabitLevelStepItem extends StatelessWidget {
  final HabitLevelConfig config;
  final int currentLevel;
  final VoidCallback? onTap;

  const HabitLevelStepItem({
    super.key,
    required this.config,
    required this.currentLevel,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isCompleted = config.level < currentLevel;
    final isCurrent = config.level == currentLevel;
    final isLocked = config.level > currentLevel;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
        decoration: BoxDecoration(
          color: isCurrent
              ? (isDark
                    ? kHabitGreen.withValues(alpha: 0.16)
                    : const Color(0xFFF3FBF2))
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: isCurrent
              ? Border.all(color: kHabitGreen, width: 1.4)
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                RoundedImageContainer(
                  imageAsset: config.badgeAsset,
                  size: 42,
                  opacity: isLocked ? 0.45 : 1.0,
                ),
                if (isCompleted || isLocked)
                  Positioned(
                    right: -3,
                    top: -3,
                    child: Container(
                      width: 17,
                      height: 17,
                      decoration: BoxDecoration(
                        color: isCompleted
                            ? kHabitGreen
                            : const Color(0xFF94A3B8),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark ? AppTheme.darkCard : Colors.white,
                          width: 1.5,
                        ),
                      ),
                      child: Icon(
                        isCompleted ? Icons.check_rounded : Icons.lock_rounded,
                        size: isCompleted ? 11 : 10,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              'Level ${config.level}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w600,
                color: isLocked
                    ? const Color(0xFF94A3B8)
                    : (isDark ? Colors.white : const Color(0xFF0F172A)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
