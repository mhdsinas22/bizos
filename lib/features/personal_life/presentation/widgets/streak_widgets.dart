import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/features/personal_life/domain/entities/streak_summary_entity.dart';
import 'package:bizos/features/personal_life/presentation/widgets/personal_feature_icons.dart';
import 'package:material_ui/material_ui.dart';

class StreakHeroBannerCard extends StatelessWidget {
  final StreakSummaryEntity streak;
  final VoidCallback onCheckIn;

  const StreakHeroBannerCard({
    super.key,
    required this.streak,
    required this.onCheckIn,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF3B1D0A), const Color(0xFF231208)]
              : [const Color(0xFFFFF7ED), const Color(0xFFFFEDD5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? const Color(0xFF7C2D12) : const Color(0xFFFED7AA),
        ),
      ),
      child: Column(
        children: [
          const PersonalStreakFlameIcon(size: 64),
          const SizedBox(height: 12),
          Text(
            '${streak.currentStreakDays} Days Streak',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
              color: isDark ? Colors.white : const Color(0xFF7C2D12),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Personal Best: ${streak.longestStreakDays} Days',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: isDark ? const Color(0xFFFDBA74) : const Color(0xFFC2410C),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              onPressed: streak.checkedInToday ? null : onCheckIn,
              icon: Icon(
                streak.checkedInToday
                    ? Icons.verified_rounded
                    : Icons.bolt_rounded,
                size: 19,
              ),
              label: Text(
                streak.checkedInToday
                    ? 'Checked In for Today'
                    : 'Complete Daily Check-In',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF97316),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(
                  0xFF56A618,
                ).withValues(alpha: 0.18),
                disabledForegroundColor: const Color(0xFF4B9912),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class StreakWeekStripCard extends StatelessWidget {
  final List<bool> weekActivity;

  const StreakWeekStripCard({super.key, required this.weekActivity});

  static const List<String> dayLabels = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : const Color(0xFFE8EEF5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'This Week Consistency',
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (index) {
              final active = index < weekActivity.length
                  ? weekActivity[index]
                  : false;
              return Column(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: active
                          ? const Color(0xFFF97316)
                          : (isDark
                                ? Colors.white.withValues(alpha: 0.06)
                                : const Color(0xFFF1F5F9)),
                    ),
                    child: Icon(
                      active
                          ? Icons.check_rounded
                          : Icons.circle_outlined,
                      size: 18,
                      color: active
                          ? Colors.white
                          : (isDark
                                ? const Color(0xFF475569)
                                : const Color(0xFFCBD5E1)),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    dayLabels[index],
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? const Color(0xFF94A3B8)
                          : const Color(0xFF64748B),
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}

class StreakMilestoneCard extends StatelessWidget {
  final int targetDays;
  final String title;
  final bool unlocked;

  const StreakMilestoneCard({
    super.key,
    required this.targetDays,
    required this.title,
    required this.unlocked,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: unlocked
              ? const Color(0xFFF97316).withValues(alpha: 0.4)
              : (isDark ? AppTheme.darkBorder : const Color(0xFFE8EEF5)),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: unlocked
                  ? const Color(0xFFF97316).withValues(alpha: 0.14)
                  : (isDark
                        ? Colors.white.withValues(alpha: 0.06)
                        : const Color(0xFFF1F5F9)),
            ),
            child: Icon(
              unlocked
                  ? Icons.emoji_events_rounded
                  : Icons.lock_outline_rounded,
              color: unlocked
                  ? const Color(0xFFF97316)
                  : const Color(0xFF94A3B8),
              size: 21,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
                Text(
                  '$targetDays consecutive days',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: isDark
                        ? const Color(0xFF94A3B8)
                        : const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          if (unlocked)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF56A618).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Unlocked',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF4B9912),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
