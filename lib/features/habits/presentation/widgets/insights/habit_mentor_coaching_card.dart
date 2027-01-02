import 'package:bizos/core/widgets/app_surface_card.dart';
import 'package:bizos/features/habits/domain/entities/habit_mentor_analysis_entity.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_theme_constants.dart';
import 'package:material_ui/material_ui.dart';

class HabitMentorCoachingCard extends StatelessWidget {
  final HabitMentorAnalysis analysis;
  final VoidCallback onExportPdfTap;

  const HabitMentorCoachingCard({
    super.key,
    required this.analysis,
    required this.onExportPdfTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const amberColor = Color(0xFFD97706);

    return AppSurfaceCard(
      showShadow: false,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: isDark
                      ? kHabitGreen.withValues(alpha: 0.18)
                      : kHabitGreenSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.psychology_alt_rounded,
                  color: kHabitGreen,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Discipline Mentor Review',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      analysis.verdictTitle,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? const Color(0xFF86EFAC)
                            : kHabitGreenDark,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: kHabitGreen,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  analysis.disciplineGrade,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            analysis.mentorSummary,
            style: TextStyle(
              fontSize: 12.8,
              height: 1.4,
              color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 14),
          _MentorSubsectionTitle(
            icon: Icons.verified_rounded,
            color: kHabitGreen,
            title: 'What You Built',
          ),
          const SizedBox(height: 8),
          ...analysis.whatYouBuilt.take(2).map(
            (pt) => _MentorBulletTile(
              point: pt,
              accentColor: kHabitGreen,
              softBg: isDark
                  ? kHabitGreen.withValues(alpha: 0.10)
                  : const Color(0xFFF3FBF2),
            ),
          ),
          const SizedBox(height: 10),
          const _MentorSubsectionTitle(
            icon: Icons.trending_up_rounded,
            color: amberColor,
            title: 'Where to Improve Next',
          ),
          const SizedBox(height: 8),
          ...analysis.areasToImprove.take(2).map(
            (pt) => _MentorBulletTile(
              point: pt,
              accentColor: amberColor,
              softBg: isDark
                  ? amberColor.withValues(alpha: 0.12)
                  : const Color(0xFFFFFBEB),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton.icon(
              onPressed: onExportPdfTap,
              style: OutlinedButton.styleFrom(
                foregroundColor: isDark ? Colors.white : kHabitGreenDark,
                side: BorderSide(
                  color: kHabitGreen.withValues(alpha: 0.65),
                  width: 1.3,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.picture_as_pdf_rounded, size: 19),
              label: const Text(
                'Export Full Mentor PDF Report',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MentorSubsectionTitle extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;

  const _MentorSubsectionTitle({
    required this.icon,
    required this.color,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Text(
          title,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white : const Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }
}

class _MentorBulletTile extends StatelessWidget {
  final HabitMentorPoint point;
  final Color accentColor;
  final Color softBg;

  const _MentorBulletTile({
    required this.point,
    required this.accentColor,
    required this.softBg,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: softBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accentColor.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  point.title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                point.metricTag,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: accentColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            point.detail,
            style: TextStyle(
              fontSize: 12,
              height: 1.35,
              color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
            ),
          ),
        ],
      ),
    );
  }
}
