import 'package:bizos/features/habits/domain/entities/habit_mentor_analysis_entity.dart';
import 'package:bizos/features/habits/domain/entities/personal_habit_entity.dart';
import 'package:bizos/features/habits/domain/services/habit_analytics_calculator.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class HabitPdfSectionBuilders {
  const HabitPdfSectionBuilders._();

  static final PdfColor brandGreen = PdfColor.fromHex('#1F8F24');
  static final PdfColor brandGreenDark = PdfColor.fromHex('#14532D');
  static final PdfColor brandGreenSoft = PdfColor.fromHex('#ECFDF3');
  static final PdfColor brandGreenBorder = PdfColor.fromHex('#BBF7D0');
  static final PdfColor amberAccent = PdfColor.fromHex('#D97706');
  static final PdfColor amberSoft = PdfColor.fromHex('#FFFBEB');
  static final PdfColor amberBorder = PdfColor.fromHex('#FDE68A');
  static final PdfColor blueAccent = PdfColor.fromHex('#1D4ED8');
  static final PdfColor blueSoft = PdfColor.fromHex('#EFF6FF');
  static final PdfColor slate900 = PdfColor.fromHex('#0F172A');
  static final PdfColor slate700 = PdfColor.fromHex('#334155');
  static final PdfColor slate500 = PdfColor.fromHex('#64748B');
  static final PdfColor slate100 = PdfColor.fromHex('#F1F5F9');
  static final PdfColor slate50 = PdfColor.fromHex('#F8FAFC');
  static final PdfColor borderSlate = PdfColor.fromHex('#E2E8F0');

  static pw.Widget buildExecutiveHeader({
    required String userName,
    required HabitInsightsPeriod period,
    required HabitsDashboardSnapshot snapshot,
    required HabitMentorAnalysis analysis,
    required DateTime generatedAt,
  }) {
    final dateStr = DateFormat('dd MMM yyyy, hh:mm a').format(generatedAt);
    final level = snapshot.overallLevel;

    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        color: brandGreenDark,
        borderRadius: pw.BorderRadius.circular(12),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'DISCIPLINE & HABIT MENTOR REPORT',
                  style: pw.TextStyle(
                    color: PdfColor.fromHex('#86EFAC'),
                    fontSize: 8.5,
                    fontWeight: pw.FontWeight.bold,
                    letterSpacing: 1.1,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  'Personal Growth & Consistency Audit',
                  style: pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 6),
                pw.Text(
                  'Prepared for: $userName  |  Period: ${period.label}  |  Generated: $dateStr',
                  style: pw.TextStyle(
                    color: PdfColor.fromHex('#DCFCE7'),
                    fontSize: 8.5,
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(width: 12),
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            decoration: pw.BoxDecoration(
              color: PdfColors.white,
              borderRadius: pw.BorderRadius.circular(10),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(
                  'Mentor Grade: ${analysis.disciplineGrade}',
                  style: pw.TextStyle(
                    color: brandGreenDark,
                    fontSize: 11,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 2),
                pw.Text(
                  'Level ${level.level} - ${level.title}',
                  style: pw.TextStyle(
                    color: slate700,
                    fontSize: 8.5,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  '${snapshot.totalXp} Total XP',
                  style: pw.TextStyle(color: slate500, fontSize: 8),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget buildExecutiveKpiRow({
    required HabitsDashboardSnapshot snapshot,
    required HabitInsightsReport report,
    required HabitMentorAnalysis analysis,
  }) {
    final delta = report.trendDeltaPercent;
    final deltaLabel = delta >= 0 ? '+$delta% vs prior' : '$delta% vs prior';

    return pw.Row(
      children: [
        pw.Expanded(
          child: _kpiBox(
            label: 'Completion Rate',
            value: '${report.completionPercent}%',
            subtext:
                '${report.completedSessions}/${report.scheduledSessions} sessions ($deltaLabel)',
            accent: brandGreen,
          ),
        ),
        pw.SizedBox(width: 8),
        pw.Expanded(
          child: _kpiBox(
            label: 'Current / Best Streak',
            value: '${snapshot.overallCurrentStreak}d / ${snapshot.overallLongestStreak}d',
            subtext: '${snapshot.activeConsistencyDays} active consistency days',
            accent: amberAccent,
          ),
        ),
        pw.SizedBox(width: 8),
        pw.Expanded(
          child: _kpiBox(
            label: 'Total Habits',
            value: '${snapshot.totalHabitsCount}',
            subtext: '${snapshot.completedTodayCount} completed today',
            accent: blueAccent,
          ),
        ),
        pw.SizedBox(width: 8),
        pw.Expanded(
          child: _kpiBox(
            label: 'Time & Milestones',
            value: analysis.totalFocusedMinutes > 0
                ? analysis.formattedFocusedTime
                : '${report.completedSessions} check-ins',
            subtext:
                '${snapshot.unlockedBadgesCount}/${snapshot.badges.length} badges unlocked',
            accent: brandGreenDark,
          ),
        ),
      ],
    );
  }

  static pw.Widget _kpiBox({
    required String label,
    required String value,
    required String subtext,
    required PdfColor accent,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: slate50,
        borderRadius: pw.BorderRadius.circular(8),
        border: pw.Border.all(color: borderSlate, width: 0.8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: 7.5,
              color: slate500,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 13,
              color: accent,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 3),
          pw.Text(
            subtext,
            style: pw.TextStyle(fontSize: 7, color: slate700),
          ),
        ],
      ),
    );
  }

  static pw.Widget buildMentorVerdictBox(HabitMentorAnalysis analysis) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: blueSoft,
        borderRadius: pw.BorderRadius.circular(10),
        border: pw.Border.all(color: PdfColor.fromHex('#BFDBFE'), width: 0.9),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'MENTOR ASSESSMENT: ${analysis.verdictTitle.toUpperCase()}',
            style: pw.TextStyle(
              fontSize: 9.5,
              fontWeight: pw.FontWeight.bold,
              color: blueAccent,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            analysis.mentorSummary,
            style: pw.TextStyle(
              fontSize: 8.8,
              color: slate900,
              lineSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget buildMentorPointsSection({
    required String sectionTitle,
    required String sectionSubtitle,
    required List<HabitMentorPoint> points,
    required bool isPositive,
  }) {
    final bgColor = isPositive ? brandGreenSoft : amberSoft;
    final borderColor = isPositive ? brandGreenBorder : amberBorder;
    final accentColor = isPositive ? brandGreenDark : amberAccent;

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _sectionHeader(sectionTitle, sectionSubtitle),
        pw.SizedBox(height: 6),
        ...points.map((pt) {
          return pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 6),
            padding: const pw.EdgeInsets.symmetric(
              horizontal: 11,
              vertical: 8.5,
            ),
            decoration: pw.BoxDecoration(
              color: bgColor,
              borderRadius: pw.BorderRadius.circular(8),
              border: pw.Border.all(color: borderColor, width: 0.8),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Expanded(
                      child: pw.Text(
                        pt.title,
                        style: pw.TextStyle(
                          fontSize: 9.2,
                          fontWeight: pw.FontWeight.bold,
                          color: slate900,
                        ),
                      ),
                    ),
                    pw.SizedBox(width: 8),
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: pw.BoxDecoration(
                        color: PdfColors.white,
                        borderRadius: pw.BorderRadius.circular(6),
                        border: pw.Border.all(color: borderColor, width: 0.6),
                      ),
                      child: pw.Text(
                        pt.metricTag.replaceAll('·', '|'),
                        style: pw.TextStyle(
                          fontSize: 7.5,
                          fontWeight: pw.FontWeight.bold,
                          color: accentColor,
                        ),
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 3.5),
                pw.Text(
                  pt.detail,
                  style: pw.TextStyle(
                    fontSize: 8.3,
                    color: slate700,
                    lineSpacing: 1.6,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  static pw.Widget buildSevenDayActionPlanBox(List<String> steps) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _sectionHeader(
          '3. YOUR 7-DAY MENTOR ACTION PLAN',
          'Concrete next steps to strengthen your routine and reach your next Habit Level.',
        ),
        pw.SizedBox(height: 6),
        pw.Container(
          padding: const pw.EdgeInsets.all(11),
          decoration: pw.BoxDecoration(
            color: slate50,
            borderRadius: pw.BorderRadius.circular(9),
            border: pw.Border.all(color: borderSlate, width: 0.9),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: List.generate(steps.length, (idx) {
              return pw.Padding(
                padding: pw.EdgeInsets.only(
                  bottom: idx == steps.length - 1 ? 0 : 6,
                ),
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Container(
                      width: 16,
                      height: 16,
                      alignment: pw.Alignment.center,
                      decoration: pw.BoxDecoration(
                        color: brandGreen,
                        shape: pw.BoxShape.circle,
                      ),
                      child: pw.Text(
                        '${idx + 1}',
                        style: pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 7.5,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                    pw.SizedBox(width: 8),
                    pw.Expanded(
                      child: pw.Text(
                        steps[idx],
                        style: pw.TextStyle(
                          fontSize: 8.5,
                          color: slate900,
                          lineSpacing: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  static pw.Widget buildWeekdayDisciplineSection(
    List<HabitWeekdayDisciplineStat> weekdayStats,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _sectionHeader(
          '4. DAY-OF-WEEK DISCIPLINE RHYTHM (MON - SUN)',
          'Identifies which days of the week sustain your momentum and where execution drops.',
        ),
        pw.SizedBox(height: 6),
        pw.Container(
          padding: const pw.EdgeInsets.all(10),
          decoration: pw.BoxDecoration(
            color: PdfColors.white,
            borderRadius: pw.BorderRadius.circular(9),
            border: pw.Border.all(color: borderSlate, width: 0.8),
          ),
          child: pw.Row(
            children: weekdayStats.map((day) {
              final pct = day.completionPercent;
              final barColor = pct >= 75
                  ? brandGreen
                  : (pct >= 50 ? amberAccent : PdfColor.fromHex('#EF4444'));
              return pw.Expanded(
                child: pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 3),
                  child: pw.Column(
                    children: [
                      pw.Text(
                        '$pct%',
                        style: pw.TextStyle(
                          fontSize: 8,
                          fontWeight: pw.FontWeight.bold,
                          color: slate900,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Container(
                        height: 6,
                        decoration: pw.BoxDecoration(
                          color: slate100,
                          borderRadius: pw.BorderRadius.circular(3),
                        ),
                        child: pw.Row(
                          children: [
                            pw.Expanded(
                              flex: (day.completionRate.clamp(0.06, 1.0) * 100)
                                  .round(),
                              child: pw.Container(
                                decoration: pw.BoxDecoration(
                                  color: day.scheduledCount == 0
                                      ? borderSlate
                                      : barColor,
                                  borderRadius: pw.BorderRadius.circular(3),
                                ),
                              ),
                            ),
                            if (day.completionRate < 0.995)
                              pw.Expanded(
                                flex:
                                    100 -
                                    (day.completionRate.clamp(0.06, 1.0) * 100)
                                        .round(),
                                child: pw.SizedBox(),
                              ),
                          ],
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        day.label,
                        style: pw.TextStyle(
                          fontSize: 8,
                          fontWeight: pw.FontWeight.bold,
                          color: slate700,
                        ),
                      ),
                      pw.Text(
                        '${day.completedCount}/${day.scheduledCount}',
                        style: pw.TextStyle(fontSize: 6.8, color: slate500),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  static pw.Widget buildPerHabitCoachingTable(
    List<HabitCoachEvaluation> evaluations,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _sectionHeader(
          '5. PER-HABIT PERFORMANCE & MENTOR COACHING',
          'Individual breakdown of consistency, streaks, XP, and targeted mentor recommendations.',
        ),
        pw.SizedBox(height: 6),
        if (evaluations.isEmpty)
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              color: slate50,
              borderRadius: pw.BorderRadius.circular(8),
              border: pw.Border.all(color: borderSlate),
            ),
            child: pw.Text(
              'No habits recorded in this period.',
              style: pw.TextStyle(fontSize: 8.5, color: slate500),
            ),
          )
        else
          pw.Table(
            border: pw.TableBorder.all(color: borderSlate, width: 0.6),
            columnWidths: const {
              0: pw.FlexColumnWidth(2.3),
              1: pw.FlexColumnWidth(1.0),
              2: pw.FlexColumnWidth(1.1),
              3: pw.FlexColumnWidth(0.9),
              4: pw.FlexColumnWidth(1.2),
              5: pw.FlexColumnWidth(3.2),
            },
            children: [
              pw.TableRow(
                decoration: pw.BoxDecoration(color: slate900),
                children: [
                  _th('Habit & Schedule'),
                  _th('Level'),
                  _th('Streak'),
                  _th('Rate', alignRight: true),
                  _th('Effort', alignRight: true),
                  _th('Mentor Coaching Note'),
                ],
              ),
              ...List.generate(evaluations.length, (index) {
                final ev = evaluations[index];
                final st = ev.stats;
                final h = st.habit;
                final schedule = h.scheduleAndTargetSubtitle.replaceAll(
                  '·',
                  '|',
                );
                final effort = st.totalMinutes > 0
                    ? '${st.totalCompletions}x (${st.totalMinutes}m)'
                    : '${st.totalCompletions} sessions';

                return pw.TableRow(
                  decoration: pw.BoxDecoration(
                    color: index.isEven ? PdfColors.white : slate50,
                  ),
                  children: [
                    _td('${h.name}\n$schedule', boldFirstLine: true),
                    _td('Lv.${st.levelConfig.level}\n${st.totalXp} XP'),
                    _td('${st.currentStreak}d now\n${st.longestStreak}d best'),
                    _td('${ev.periodPercent}%', alignRight: true, isBold: true),
                    _td(effort, alignRight: true),
                    _td('[${ev.status.label}] ${ev.mentorNote}'),
                  ],
                );
              }),
            ],
          ),
      ],
    );
  }

  static pw.Widget _sectionHeader(String title, String subtitle) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          title,
          style: pw.TextStyle(
            fontSize: 10.5,
            fontWeight: pw.FontWeight.bold,
            color: slate900,
          ),
        ),
        pw.SizedBox(height: 1.5),
        pw.Text(
          subtitle,
          style: pw.TextStyle(fontSize: 7.8, color: slate500),
        ),
      ],
    );
  }

  static pw.Widget _th(String text, {bool alignRight = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      child: pw.Text(
        text,
        textAlign: alignRight ? pw.TextAlign.right : pw.TextAlign.left,
        style: pw.TextStyle(
          color: PdfColors.white,
          fontSize: 7.8,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    );
  }

  static pw.Widget _td(
    String text, {
    bool alignRight = false,
    bool isBold = false,
    bool boldFirstLine = false,
  }) {
    if (boldFirstLine && text.contains('\n')) {
      final parts = text.split('\n');
      return pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
        child: pw.Column(
          crossAxisAlignment: alignRight
              ? pw.CrossAxisAlignment.end
              : pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              parts.first,
              style: pw.TextStyle(
                fontSize: 8,
                fontWeight: pw.FontWeight.bold,
                color: slate900,
              ),
            ),
            pw.SizedBox(height: 1),
            pw.Text(
              parts.sublist(1).join(' '),
              style: pw.TextStyle(fontSize: 7, color: slate500),
            ),
          ],
        ),
      );
    }

    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      child: pw.Text(
        text,
        textAlign: alignRight ? pw.TextAlign.right : pw.TextAlign.left,
        style: pw.TextStyle(
          fontSize: 7.8,
          fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: slate900,
          lineSpacing: 1.3,
        ),
      ),
    );
  }
}
