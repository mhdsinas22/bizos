import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/core/widgets/rounded_image_card.dart';
import 'package:bizos/features/habits/domain/services/habit_analytics_calculator.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_theme_constants.dart';
import 'package:bizos/features/habits/presentation/widgets/insights/habit_completion_donut_card.dart';
import 'package:bizos/features/habits/presentation/widgets/overview/habit_level_roadmap_sheet.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class HabitStreakInsightSection extends StatelessWidget {
  final SingleHabitInsightDetail detail;

  const HabitStreakInsightSection({super.key, required this.detail});

  static const List<int> _milestones = [3, 7, 14, 30, 60];

  String _formatRunRange(HabitStreakRun run) {
    final fmt = DateFormat('MMM d, yyyy');
    if (run.startDate == run.endDate) {
      return fmt.format(run.startDate);
    }
    if (run.startDate.year == run.endDate.year) {
      return '${DateFormat('MMM d').format(run.startDate)} – ${fmt.format(run.endDate)}';
    }
    return '${fmt.format(run.startDate)} – ${fmt.format(run.endDate)}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final stats = detail.stats;
    final bestRun = detail.bestStreakRun;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? [const Color(0xFF2D2110), const Color(0xFF1F170D)]
                  : [const Color(0xFFFFFBEB), const Color(0xFFFEF3C7)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFFF59E0B).withValues(alpha: 0.30),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: Color(0xFFF59E0B),
                  size: 30,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Personal Best Streak',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? const Color(0xFFFCD34D)
                            : const Color(0xFFB45309),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${stats.longestStreak} ${stats.longestStreak == 1 ? 'Day' : 'Days'}',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.6,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      bestRun != null
                          ? _formatRunRange(bestRun)
                          : 'Complete a scheduled day to start your streak',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? const Color(0xFFCBD5E1)
                            : const Color(0xFF475569),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _MiniMetricBox(
                icon: Icons.local_fire_department_rounded,
                iconColor: const Color(0xFFF97316),
                label: 'Current Streak',
                value:
                    '${stats.currentStreak} ${stats.currentStreak == 1 ? 'day' : 'days'}',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MiniMetricBox(
                icon: detail.isAtPersonalBest
                    ? Icons.verified_rounded
                    : Icons.flag_rounded,
                iconColor: kHabitGreen,
                label: detail.isAtPersonalBest
                    ? 'Record Status'
                    : 'To New Record',
                value: detail.isAtPersonalBest
                    ? 'Active Best!'
                    : '${detail.daysToNewRecord} ${detail.daysToNewRecord == 1 ? 'day' : 'days'}',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _SectionHeading(title: 'Streak Milestones', isDark: isDark),
        const SizedBox(height: 8),
        Row(
          children: _milestones.map((target) {
            final unlocked = stats.longestStreak >= target;
            return Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: unlocked
                      ? (isDark
                            ? kHabitGreen.withValues(alpha: 0.16)
                            : kHabitGreenSoft)
                      : (isDark ? AppTheme.darkCard : const Color(0xFFF8FAFC)),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: unlocked
                        ? kHabitGreen.withValues(alpha: 0.5)
                        : (isDark
                              ? AppTheme.darkBorder
                              : const Color(0xFFE2E8F0)),
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      unlocked
                          ? Icons.check_circle_rounded
                          : Icons.lock_outline_rounded,
                      size: 18,
                      color: unlocked ? kHabitGreen : const Color(0xFF94A3B8),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${target}d',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: unlocked
                            ? (isDark ? Colors.white : kHabitGreenDark)
                            : const Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        _SectionHeading(title: 'Top Streak History', isDark: isDark),
        const SizedBox(height: 8),
        if (detail.topStreakRuns.isEmpty)
          _EmptyDetailBox(
            isDark: isDark,
            message:
                'No streak history recorded yet. Check in on your scheduled days to build your first streak run.',
          )
        else
          ...List.generate(detail.topStreakRuns.length, (index) {
            final run = detail.topStreakRuns[index];
            final isTop = index == 0;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
              decoration: BoxDecoration(
                color: isDark ? AppTheme.darkCard : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: isTop
                      ? const Color(0xFFF59E0B).withValues(alpha: 0.45)
                      : (isDark
                            ? AppTheme.darkBorder
                            : const Color(0xFFE8EEF5)),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isTop
                          ? const Color(0xFFF59E0B).withValues(alpha: 0.16)
                          : (isDark ? Colors.white10 : const Color(0xFFE2E8F0)),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '#${index + 1}',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w900,
                        color: isTop
                            ? const Color(0xFFF59E0B)
                            : (isDark
                                  ? Colors.white70
                                  : const Color(0xFF475569)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              '${run.days} ${run.days == 1 ? 'day' : 'days'} streak',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: isDark
                                    ? Colors.white
                                    : const Color(0xFF0F172A),
                              ),
                            ),
                            if (run.isActive) ...[
                              const SizedBox(width: 7),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: kHabitGreen,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'Active',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _formatRunRange(run),
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? const Color(0xFF94A3B8)
                                : const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}

class HabitCompletionRateInsightSection extends StatelessWidget {
  final SingleHabitInsightDetail detail;

  const HabitCompletionRateInsightSection({super.key, required this.detail});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final stats = detail.stats;
    final bestDay = detail.bestWeekday;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? [const Color(0xFF14291A), const Color(0xFF102016)]
                  : [const Color(0xFFEBFAEC), const Color(0xFFD6F5D8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '30-Day Completion Rate',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? const Color(0xFF86EFAC)
                            : kHabitGreenDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${stats.completionPercent}%',
                      style: TextStyle(
                        fontSize: 34,
                        height: 1.05,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.8,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${stats.completedDaysWindow} of ${stats.scheduledDaysWindow} scheduled days completed',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? const Color(0xFFCBD5E1)
                            : const Color(0xFF334155),
                      ),
                    ),
                    if (bestDay != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Best day: ${bestDay.label} (${bestDay.percent}%)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? const Color(0xFF4ADE80)
                              : kHabitGreenDark,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 74,
                height: 74,
                child: CustomPaint(
                  painter: HabitRoundedRingPainter(
                    progress: stats.completionRate,
                    trackColor: isDark
                        ? Colors.white.withValues(alpha: 0.16)
                        : Colors.white.withValues(alpha: 0.85),
                    progressColor: kHabitGreen,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _SectionHeading(title: 'Period Comparison', isDark: isDark),
        const SizedBox(height: 8),
        ...detail.periodRates.map((p) {
          return Container(
            margin: const EdgeInsets.only(bottom: 9),
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
            decoration: BoxDecoration(
              color: isDark ? AppTheme.darkCard : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: isDark ? AppTheme.darkBorder : const Color(0xFFE8EEF5),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      p.label,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      '${p.percent}% · ${p.completed}/${p.scheduled} days',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: isDark
                            ? const Color(0xFF4ADE80)
                            : kHabitGreenDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  p.windowHint,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: isDark
                        ? const Color(0xFF94A3B8)
                        : const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 7),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: p.rate,
                    minHeight: 7,
                    backgroundColor: isDark
                        ? Colors.white12
                        : const Color(0xFFE2E8F0),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      kHabitGreen,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 10),
        _SectionHeading(title: 'Consistency by Day of Week', isDark: isDark),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.fromLTRB(10, 14, 10, 12),
          decoration: BoxDecoration(
            color: isDark ? AppTheme.darkCard : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? AppTheme.darkBorder : const Color(0xFFE8EEF5),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: detail.weekdayBreakdowns.map((wb) {
              final barHeight = (wb.rate * 64).clamp(
                wb.isScheduledDay ? 6.0 : 3.0,
                64.0,
              );
              return Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      wb.scheduled > 0 ? '${wb.percent}%' : '–',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? const Color(0xFFCBD5E1)
                            : const Color(0xFF475569),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 66,
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        width: 18,
                        height: barHeight,
                        decoration: BoxDecoration(
                          color: wb.completed > 0
                              ? kHabitGreen
                              : (isDark
                                    ? Colors.white12
                                    : const Color(0xFFE2E8F0)),
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      wb.label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: wb.isScheduledDay
                            ? FontWeight.w800
                            : FontWeight.w500,
                        color: wb.isScheduledDay
                            ? (isDark ? Colors.white : const Color(0xFF0F172A))
                            : const Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class HabitSessionsInsightSection extends StatelessWidget {
  final SingleHabitInsightDetail detail;

  const HabitSessionsInsightSection({super.key, required this.detail});

  String _formatTotalDuration(int minutes) {
    if (minutes <= 0) return '0m';
    final hrs = minutes ~/ 60;
    final mins = minutes % 60;
    if (hrs == 0) return '${mins}m';
    if (mins == 0) return '${hrs}h';
    return '${hrs}h ${mins}m';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final stats = detail.stats;
    final numFmt = NumberFormat.decimalPattern();
    final hasDuration = stats.totalMinutes > 0;
    final dateFmt = DateFormat('EEE, MMM d, yyyy');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? AppTheme.darkCard : kHabitGreenSoft,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: kHabitGreen.withValues(alpha: 0.28)),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: kHabitGreen.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.access_time_filled_rounded,
                  color: kHabitGreen,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasDuration
                          ? 'Total Time & Sessions'
                          : 'Completed Sessions',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? const Color(0xFF86EFAC)
                            : kHabitGreenDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hasDuration
                          ? '${_formatTotalDuration(stats.totalMinutes)} (${numFmt.format(stats.totalMinutes)} mins)'
                          : '${numFmt.format(stats.totalCompletions)} ${stats.totalCompletions == 1 ? 'Session' : 'Sessions'}',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      hasDuration
                          ? '${stats.totalCompletions} sessions · ~${detail.averageMinutesPerSession} min/session'
                          : 'Schedule: ${stats.habit.scheduleAndTargetSubtitle}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? const Color(0xFFCBD5E1)
                            : const Color(0xFF475569),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _MiniMetricBox(
                icon: Icons.repeat_rounded,
                iconColor: kHabitGreen,
                label: 'Weekly Pace',
                value:
                    '${detail.averageSessionsPerWeek.toStringAsFixed(1)} / wk',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MiniMetricBox(
                icon: Icons.event_available_rounded,
                iconColor: const Color(0xFF0EA5E9),
                label: 'Last Check-In',
                value: detail.lastCompletedDate != null
                    ? DateFormat('MMM d').format(detail.lastCompletedDate!)
                    : 'None yet',
              ),
            ),
          ],
        ),
        if (detail.firstCompletedDate != null) ...[
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 2),
            child: Text(
              'First check-in logged on ${dateFmt.format(detail.firstCompletedDate!)}',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? const Color(0xFF94A3B8)
                    : const Color(0xFF64748B),
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        _SectionHeading(
          title: 'Recent Check-In Log (${detail.recentSessions.length})',
          isDark: isDark,
        ),
        const SizedBox(height: 8),
        if (detail.recentSessions.isEmpty)
          _EmptyDetailBox(
            isDark: isDark,
            message:
                'No completed sessions yet. Check off a day on the weekly strip to record your first session.',
          )
        else
          ...detail.recentSessions.map((session) {
            final mins = session.durationMinutes > 0
                ? session.durationMinutes
                : (stats.habit.targetMinutes ?? 0);
            final xp = session.xpEarned > 0 ? session.xpEarned : 50;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
              decoration: BoxDecoration(
                color: isDark ? AppTheme.darkCard : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark ? AppTheme.darkBorder : const Color(0xFFE8EEF5),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    color: kHabitGreen,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dateFmt.format(session.completedOn),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? Colors.white
                                : const Color(0xFF0F172A),
                          ),
                        ),
                        if (mins > 0)
                          Text(
                            '$mins minutes completed',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: isDark
                                  ? const Color(0xFF94A3B8)
                                  : const Color(0xFF64748B),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? kHabitGreen.withValues(alpha: 0.16)
                          : kHabitGreenSoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '+$xp XP',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: isDark
                            ? const Color(0xFF4ADE80)
                            : kHabitGreenDark,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}

class HabitXpInsightSection extends StatelessWidget {
  final SingleHabitInsightDetail detail;

  const HabitXpInsightSection({super.key, required this.detail});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final stats = detail.stats;
    final level = stats.levelConfig;
    final next = level.nextLevel;
    final xpFmt = NumberFormat.decimalPattern();
    final progress = level.xpProgress(stats.totalXp);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RoundedImageCard(
          imageAsset: level.backgroundAsset,
          borderRadius: 20,
          padding: const EdgeInsets.all(15),
          overlayGradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: level.useLightForeground
                ? [
                    const Color(0xFF0B1536).withValues(alpha: 0.76),
                    const Color(0xFF0B1536).withValues(alpha: 0.30),
                  ]
                : [
                    Colors.white.withValues(alpha: 0.84),
                    Colors.white.withValues(alpha: 0.28),
                  ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  RoundedImageContainer(imageAsset: level.badgeAsset, size: 58),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Level ${level.level} · ${level.title}',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: level.useLightForeground
                                ? Colors.white
                                : const Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${xpFmt.format(stats.totalXp)} XP Earned',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                            color: level.useLightForeground
                                ? Colors.white
                                : const Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 10,
                          backgroundColor: const Color(0xFFE2E8F0),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            level.accentColor,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      level.isMaxLevel
                          ? 'Max Level'
                          : '${xpFmt.format(stats.totalXp)} / ${xpFmt.format(level.nextLevelXp)} XP',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _SectionHeading(title: 'XP Source Breakdown', isDark: isDark),
        const SizedBox(height: 8),
        _XpBreakdownRow(
          isDark: isDark,
          icon: Icons.check_circle_outline_rounded,
          iconColor: kHabitGreen,
          title: 'Completed Sessions XP',
          subtitle:
              '${stats.totalCompletions} ${stats.totalCompletions == 1 ? 'session' : 'sessions'} × ${detail.averageXpPerSession} XP',
          xpText: '+${xpFmt.format(detail.sessionXp)} XP',
        ),
        const SizedBox(height: 8),
        _XpBreakdownRow(
          isDark: isDark,
          icon: Icons.local_fire_department_rounded,
          iconColor: const Color(0xFFF97316),
          title: 'Active Streak Bonus',
          subtitle:
              '${stats.currentStreak} active streak ${stats.currentStreak == 1 ? 'day' : 'days'} × 25 XP',
          xpText: '+${xpFmt.format(detail.streakBonusXp)} XP',
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark ? AppTheme.darkCard : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? AppTheme.darkBorder : const Color(0xFFE8EEF5),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    next != null
                        ? Icons.auto_awesome_outlined
                        : Icons.workspace_premium_rounded,
                    size: 19,
                    color: level.accentColor,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      next != null
                          ? 'Next Unlock: Level ${next.level} · ${next.title}'
                          : 'Level 6 Master Achieved!',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                next != null
                    ? 'Earn ${xpFmt.format(detail.xpToNextLevel)} more XP or reach a ${level.nextLevelDays}-day active streak (${detail.streakDaysToNextLevel} more ${detail.streakDaysToNextLevel == 1 ? 'day' : 'days'}) to unlock Level ${next.level}.'
                    : 'You have reached the highest mastery tier for this habit. Keep your streak alive to earn +25 bonus XP per day!',
                style: TextStyle(
                  fontSize: 12,
                  height: 1.38,
                  color: isDark
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF475569),
                ),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () {
                    showHabitLevelRoadmapSheet(
                      context,
                      currentLevel: level.level,
                      activeDays: stats.currentStreak,
                    );
                  },
                  icon: const Icon(Icons.military_tech_rounded, size: 17),
                  label: const Text(
                    'View All 6 Levels',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: kHabitGreen,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final String title;
  final bool isDark;

  const _SectionHeading({required this.title, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w800,
        color: isDark ? Colors.white : const Color(0xFF0F172A),
      ),
    );
  }
}

class _MiniMetricBox extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  const _MiniMetricBox({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : const Color(0xFFE8EEF5),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 21),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? const Color(0xFF94A3B8)
                        : const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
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

class _XpBreakdownRow extends StatelessWidget {
  final bool isDark;
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String xpText;

  const _XpBreakdownRow({
    required this.isDark,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.xpText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : const Color(0xFFE8EEF5),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: isDark
                        ? const Color(0xFF94A3B8)
                        : const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          Text(
            xpText,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w900,
              color: isDark ? const Color(0xFF4ADE80) : kHabitGreenDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyDetailBox extends StatelessWidget {
  final bool isDark;
  final String message;

  const _EmptyDetailBox({required this.isDark, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : const Color(0xFFE8EEF5),
        ),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 12.5,
          height: 1.4,
          color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
        ),
      ),
    );
  }
}
