import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/core/widgets/app_bottom_sheet_container.dart';
import 'package:bizos/core/widgets/gradient_cta_button.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:bizos/features/habits/domain/entities/personal_habit_entity.dart';
import 'package:bizos/features/habits/domain/services/habit_analytics_calculator.dart';
import 'package:bizos/features/habits/domain/services/habit_mentor_analyzer.dart';
import 'package:bizos/features/habits/presentation/utils/habit_insights_pdf_generator.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_theme_constants.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showExportHabitInsightsPdfSheet({
  required BuildContext context,
  required HabitsDashboardSnapshot snapshot,
  required HabitInsightsPeriod initialPeriod,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => ExportHabitInsightsPdfSheet(
      snapshot: snapshot,
      initialPeriod: initialPeriod,
    ),
  );
}

class ExportHabitInsightsPdfSheet extends StatefulWidget {
  final HabitsDashboardSnapshot snapshot;
  final HabitInsightsPeriod initialPeriod;

  const ExportHabitInsightsPdfSheet({
    super.key,
    required this.snapshot,
    required this.initialPeriod,
  });

  @override
  State<ExportHabitInsightsPdfSheet> createState() =>
      _ExportHabitInsightsPdfSheetState();
}

class _ExportHabitInsightsPdfSheetState
    extends State<ExportHabitInsightsPdfSheet> {
  late HabitInsightsPeriod _selectedPeriod;
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _selectedPeriod = widget.initialPeriod;
  }

  String _readUserName(BuildContext context) {
    try {
      final name = context.read<AuthBloc>().state.user?.name.trim();
      if (name != null && name.isNotEmpty) return name;
    } catch (_) {}
    return 'Personal User';
  }

  Future<void> _export(String mode) async {
    if (_isGenerating) return;
    setState(() => _isGenerating = true);

    try {
      final userName = _readUserName(context);
      final bytes = await HabitInsightsPdfGenerator.generateReportBytes(
        snapshot: widget.snapshot,
        period: _selectedPeriod,
        userName: userName,
      );

      if (!mounted) return;

      final stamp = DateFormat('yyyyMMdd').format(DateTime.now());
      final slug = _selectedPeriod.name;
      final fileName = 'Habit_Mentor_Report_${slug}_$stamp.pdf';

      if (mode == 'share') {
        await HabitInsightsPdfGenerator.sharePdf(
          bytes,
          fileName: fileName,
          periodLabel: _selectedPeriod.label,
        );
      } else {
        await HabitInsightsPdfGenerator.previewOrPrintPdf(
          bytes,
          fileName: fileName,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unable to export PDF report: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isGenerating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final previewReport = HabitAnalyticsCalculator.buildInsightsReport(
      snapshot: widget.snapshot,
      period: _selectedPeriod,
    );
    final previewAnalysis = HabitMentorAnalyzer.analyze(
      snapshot: widget.snapshot,
      report: previewReport,
    );

    return AppBottomSheetContainer(
      title: 'Export Mentor PDF Report',
      subtitle:
          'Includes what you built, improvement gaps, 7-day mentor action plan, and per-habit analytics.',
      showCloseButton: true,
      maxHeightFactor: 0.86,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Report Period',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: HabitInsightsPeriod.values.map((period) {
                final selected = period == _selectedPeriod;
                return ChoiceChip(
                  label: Text(period.label),
                  selected: selected,
                  selectedColor: kHabitGreenSoft,
                  labelStyle: TextStyle(
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected
                        ? kHabitGreenDark
                        : (isDark ? Colors.white70 : const Color(0xFF334155)),
                  ),
                  onSelected: (_) => setState(() => _selectedPeriod = period),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark
                    ? kHabitGreen.withValues(alpha: 0.10)
                    : const Color(0xFFF3FBF2),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: kHabitGreen.withValues(alpha: 0.40),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_selectedPeriod.label} Mentor Snapshot',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? const Color(0xFF86EFAC)
                              : kHabitGreenDark,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: kHabitGreen,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Grade ${previewAnalysis.disciplineGrade}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${previewReport.completionPercent}% Completion  ·  Level ${widget.snapshot.overallLevel.level} (${widget.snapshot.overallLevel.title})',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '• ${previewAnalysis.whatYouBuilt.length} Strengths & Momentum insights\n'
                    '• ${previewAnalysis.areasToImprove.length} Targeted Improvement areas\n'
                    '• ${previewAnalysis.next7DaysActionPlan.length}-Step Weekly Mentor Action Plan\n'
                    '• ${widget.snapshot.totalHabitsCount} Habits & Mon–Sun Rhythm breakdown',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.45,
                      color: isDark
                          ? const Color(0xFFCBD5E1)
                          : const Color(0xFF334155),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            GradientCtaButton(
              label: 'Preview & Save PDF Report',
              icon: Icons.picture_as_pdf_rounded,
              height: 50,
              fontSize: 15,
              isLoading: _isGenerating,
              gradientColors: kHabitGradientColors,
              shadowColor: kHabitGreen,
              onPressed: () => _export('preview'),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: OutlinedButton.icon(
                      onPressed: _isGenerating ? null : () => _export('share'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: isDark
                            ? Colors.white
                            : const Color(0xFF1E293B),
                        side: BorderSide(
                          color: isDark
                              ? AppTheme.darkBorder
                              : const Color(0xFFCBD5E1),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.share_rounded, size: 18),
                      label: const Text(
                        'Share PDF',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: OutlinedButton.icon(
                      onPressed: _isGenerating ? null : () => _export('print'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: isDark
                            ? Colors.white
                            : const Color(0xFF1E293B),
                        side: BorderSide(
                          color: isDark
                              ? AppTheme.darkBorder
                              : const Color(0xFFCBD5E1),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.print_rounded, size: 18),
                      label: const Text(
                        'Print A4',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
