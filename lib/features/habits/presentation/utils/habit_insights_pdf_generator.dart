import 'package:bizos/features/habits/domain/entities/personal_habit_entity.dart';
import 'package:bizos/features/habits/domain/services/habit_analytics_calculator.dart';
import 'package:bizos/features/habits/domain/services/habit_mentor_analyzer.dart';
import 'package:bizos/features/habits/presentation/utils/habit_pdf_section_builders.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

class HabitInsightsPdfGenerator {
  const HabitInsightsPdfGenerator._();

  static pw.ThemeData? _cachedTheme;

  static Future<pw.ThemeData> _loadPdfTheme() async {
    if (_cachedTheme != null) return _cachedTheme!;

    try {
      final regularData = await rootBundle.load(
        'assets/fonts/NotoSans-Regular.ttf',
      );
      final boldData = await rootBundle.load('assets/fonts/NotoSans-Bold.ttf');
      final italicData = await rootBundle.load(
        'assets/fonts/NotoSans-Italic.ttf',
      );

      _cachedTheme = pw.ThemeData.withFont(
        base: pw.Font.ttf(regularData),
        bold: pw.Font.ttf(boldData),
        italic: pw.Font.ttf(italicData),
      );
      return _cachedTheme!;
    } catch (_) {
      return pw.ThemeData.withFont(
        base: pw.Font.helvetica(),
        bold: pw.Font.helveticaBold(),
        italic: pw.Font.helveticaOblique(),
      );
    }
  }

  static Future<Uint8List> generateReportBytes({
    required HabitsDashboardSnapshot snapshot,
    required HabitInsightsPeriod period,
    String userName = 'Personal User',
    DateTime? referenceDate,
  }) async {
    final theme = await _loadPdfTheme();
    final now = referenceDate ?? DateTime.now();

    final report = HabitAnalyticsCalculator.buildInsightsReport(
      snapshot: snapshot,
      period: period,
      referenceDate: now,
    );
    final analysis = HabitMentorAnalyzer.analyze(
      snapshot: snapshot,
      report: report,
      referenceDate: now,
    );

    final pdf = pw.Document(
      theme: theme,
      title: 'Habit & Discipline Mentor Report - ${period.label}',
      author: 'BizOS Personal Discipline Mentor',
    );

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(28, 28, 28, 32),
        footer: (ctx) => pw.Container(
          padding: const pw.EdgeInsets.only(top: 8),
          decoration: pw.BoxDecoration(
            border: pw.Border(
              top: pw.BorderSide(
                color: HabitPdfSectionBuilders.borderSlate,
                width: 0.6,
              ),
            ),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Personal Habits & Discipline Mentor Report  |  Stay consistent every day',
                style: pw.TextStyle(
                  fontSize: 7.5,
                  color: HabitPdfSectionBuilders.slate500,
                ),
              ),
              pw.Text(
                'Page ${ctx.pageNumber} of ${ctx.pagesCount}',
                style: pw.TextStyle(
                  fontSize: 7.5,
                  fontWeight: pw.FontWeight.bold,
                  color: HabitPdfSectionBuilders.slate700,
                ),
              ),
            ],
          ),
        ),
        build: (_) => [
          HabitPdfSectionBuilders.buildExecutiveHeader(
            userName: userName,
            period: period,
            snapshot: snapshot,
            analysis: analysis,
            generatedAt: now,
          ),
          pw.SizedBox(height: 12),
          HabitPdfSectionBuilders.buildExecutiveKpiRow(
            snapshot: snapshot,
            report: report,
            analysis: analysis,
          ),
          pw.SizedBox(height: 12),
          HabitPdfSectionBuilders.buildMentorVerdictBox(analysis),
          pw.SizedBox(height: 14),
          HabitPdfSectionBuilders.buildMentorPointsSection(
            sectionTitle: '1. WHAT YOU BUILT - STRENGTHS & MOMENTUM',
            sectionSubtitle:
                'Habits, streaks, and identity milestones you have successfully built from your consistency.',
            points: analysis.whatYouBuilt,
            isPositive: true,
          ),
          pw.SizedBox(height: 10),
          HabitPdfSectionBuilders.buildMentorPointsSection(
            sectionTitle: '2. WHERE TO IMPROVE - GROWTH & FRICTION GAPS',
            sectionSubtitle:
                'Blind spots, missed-session bottlenecks, and habit friction areas holding back your next level.',
            points: analysis.areasToImprove,
            isPositive: false,
          ),
          pw.SizedBox(height: 10),
          HabitPdfSectionBuilders.buildSevenDayActionPlanBox(
            analysis.next7DaysActionPlan,
          ),
          pw.SizedBox(height: 14),
          HabitPdfSectionBuilders.buildWeekdayDisciplineSection(
            analysis.weekdayStats,
          ),
          pw.SizedBox(height: 14),
          HabitPdfSectionBuilders.buildPerHabitCoachingTable(
            analysis.habitEvaluations,
          ),
        ],
      ),
    );

    return pdf.save();
  }

  static Future<void> previewOrPrintPdf(
    Uint8List pdfBytes, {
    required String fileName,
  }) async {
    await Printing.layoutPdf(
      name: fileName,
      onLayout: (PdfPageFormat format) async => pdfBytes,
    );
  }

  static Future<void> sharePdf(
    Uint8List pdfBytes, {
    required String fileName,
    required String periodLabel,
  }) async {
    final file = XFile.fromData(
      pdfBytes,
      name: fileName,
      mimeType: 'application/pdf',
    );
    await SharePlus.instance.share(
      ShareParams(
        files: [file],
        text: 'Personal Discipline & Habit Mentor Report ($periodLabel)',
      ),
    );
  }
}
