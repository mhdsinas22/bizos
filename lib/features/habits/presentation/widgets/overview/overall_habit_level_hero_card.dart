import 'package:bizos/core/widgets/rounded_image_card.dart';
import 'package:bizos/features/habits/domain/entities/habit_level_entity.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_theme_constants.dart';
import 'package:material_ui/material_ui.dart';

class OverallHabitLevelHeroCard extends StatelessWidget {
  final HabitLevelConfig level;
  final int activeDays;
  final VoidCallback? onTap;

  const OverallHabitLevelHeroCard({
    super.key,
    required this.level,
    required this.activeDays,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final next = level.nextLevel;
    final progress = level.daysProgress(activeDays);
    final daysLeft = level.daysRemaining(activeDays);
    final fgPrimary = level.useLightForeground
        ? Colors.white
        : const Color(0xFF0F172A);
    final fgSecondary = level.useLightForeground
        ? Colors.white.withValues(alpha: 0.88)
        : const Color(0xFF334155);

    return RoundedImageCard(
      imageAsset: level.backgroundAsset,
      borderRadius: 24,
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      boxShadow: [
        BoxShadow(
          color: level.accentColor.withValues(alpha: 0.18),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ],
      overlayGradient: LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: level.useLightForeground
            ? [
                const Color(0xFF0B1536).withValues(alpha: 0.72),
                const Color(0xFF0B1536).withValues(alpha: 0.25),
              ]
            : [
                Colors.white.withValues(alpha: 0.76),
                Colors.white.withValues(alpha: 0.22),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              RoundedImageContainer(
                imageAsset: level.badgeAsset,
                size: 96,
              ),
              const SizedBox(width: 12),
              Container(
                width: 1,
                height: 68,
                color: fgPrimary.withValues(alpha: 0.14),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your Habit Level',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: fgSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      level.title,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.6,
                        color: fgPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      level.subtitle,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.3,
                        fontWeight: FontWeight.w500,
                        color: fgSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.90),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 13,
                      backgroundColor: const Color(0xFFE2E8F0),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        kHabitGreen,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Text(
                    level.isMaxLevel
                        ? '$activeDays days · Max'
                        : '$activeDays / ${level.nextLevelDays} days',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.90),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          next != null
                              ? 'Next: Level ${next.level} – ${next.title}'
                              : 'Level 6 – Master Unlocked!',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ),
                      if (next != null) ...[
                        const SizedBox(width: 6),
                        RoundedImageContainer(
                          imageAsset: next.badgeAsset,
                          size: 20,
                        ),
                      ],
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: kHabitGreenSoft,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    next != null
                        ? '$daysLeft ${daysLeft == 1 ? 'day' : 'days'} left'
                        : 'Completed',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: kHabitGreenDark,
                    ),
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
