import 'package:bizos/core/widgets/rounded_image_card.dart';
import 'package:bizos/features/habits/domain/entities/habit_level_entity.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class HabitLevelXpCard extends StatelessWidget {
  final HabitLevelConfig level;
  final int currentXp;
  final VoidCallback onInfoTap;

  const HabitLevelXpCard({
    super.key,
    required this.level,
    required this.currentXp,
    required this.onInfoTap,
  });

  @override
  Widget build(BuildContext context) {
    final xpFmt = NumberFormat.decimalPattern();
    final progress = level.xpProgress(currentXp);
    final fgPrimary = level.useLightForeground
        ? Colors.white
        : const Color(0xFF0F172A);
    final fgSecondary = level.useLightForeground
        ? Colors.white.withValues(alpha: 0.88)
        : const Color(0xFF334155);

    return RoundedImageCard(
      imageAsset: level.backgroundAsset,
      borderRadius: 20,
      padding: const EdgeInsets.all(14),
      boxShadow: [
        BoxShadow(
          color: level.accentColor.withValues(alpha: 0.16),
          blurRadius: 12,
          offset: const Offset(0, 4),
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
                Colors.white.withValues(alpha: 0.80),
                Colors.white.withValues(alpha: 0.22),
              ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              RoundedImageContainer(imageAsset: level.badgeAsset, size: 56),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Level ${level.level}',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: fgPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            level.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: fgSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 5),
                        GestureDetector(
                          onTap: onInfoTap,
                          child: Icon(
                            Icons.info_outline_rounded,
                            size: 16,
                            color: fgSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.90),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 11,
                      backgroundColor: const Color(0xFFE2E8F0),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        level.accentColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Text(
                    level.isMaxLevel
                        ? '${xpFmt.format(currentXp)} XP · Max'
                        : '${xpFmt.format(currentXp)} / ${xpFmt.format(level.nextLevelXp)} XP',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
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
