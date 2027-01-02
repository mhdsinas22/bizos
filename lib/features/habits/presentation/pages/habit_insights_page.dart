import 'package:bizos/core/widgets/empty_state.dart';
import 'package:bizos/core/widgets/segmented_pill_tabs.dart';
import 'package:bizos/features/habits/domain/entities/personal_habit_entity.dart';
import 'package:bizos/features/habits/domain/services/habit_analytics_calculator.dart';
import 'package:bizos/features/habits/domain/services/habit_mentor_analyzer.dart';
import 'package:bizos/features/habits/presentation/bloc/habits_bloc.dart';
import 'package:bizos/features/habits/presentation/bloc/habits_state.dart';
import 'package:bizos/features/habits/presentation/pages/habit_detail_page.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_theme_constants.dart';
import 'package:bizos/features/habits/presentation/widgets/insights/export_habit_insights_pdf_sheet.dart';
import 'package:bizos/features/habits/presentation/widgets/insights/habit_breakdown_item_card.dart';
import 'package:bizos/features/habits/presentation/widgets/insights/habit_completion_donut_card.dart';
import 'package:bizos/features/habits/presentation/widgets/insights/habit_completion_trend_card.dart';
import 'package:bizos/features/habits/presentation/widgets/insights/habit_highlights_card.dart';
import 'package:bizos/features/habits/presentation/widgets/insights/habit_insights_mini_stats_row.dart';
import 'package:bizos/features/habits/presentation/widgets/insights/habit_insights_period_selector.dart';
import 'package:bizos/features/habits/presentation/widgets/insights/habit_mentor_coaching_card.dart';
import 'package:bizos/features/habits/presentation/widgets/insights/habit_performance_card.dart';
import 'package:bizos/features/habits/presentation/widgets/overview/habit_badges_sheet.dart';
import 'package:bizos/features/habits/presentation/widgets/overview/habit_level_roadmap_sheet.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class HabitInsightsPage extends StatefulWidget {
  const HabitInsightsPage({super.key});

  @override
  State<HabitInsightsPage> createState() => _HabitInsightsPageState();
}

class _HabitInsightsPageState extends State<HabitInsightsPage> {
  int _tabIndex = 0; // 0 = Overall, 1 = Habits
  HabitInsightsPeriod _period = HabitInsightsPeriod.thisMonth;

  Future<void> _pickPeriod() async {
    final chosen = await showHabitInsightsPeriodSheet(
      context: context,
      currentPeriod: _period,
    );
    if (chosen != null && mounted) {
      setState(() => _period = chosen);
    }
  }

  void _openHabitDetail(String habitId) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => HabitDetailPage(habitId: habitId)),
    );
  }

  void _openExportPdf(HabitsDashboardSnapshot snapshot) {
    showExportHabitInsightsPdfSheet(
      context: context,
      snapshot: snapshot,
      initialPeriod: _period,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HabitsBloc, HabitsState>(
      builder: (context, state) {
        final snapshot = state.snapshot;

        return Scaffold(
          appBar: AppBar(
            centerTitle: true,
            title: const Text(
              'Insights',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
            ),
            actions: [
              if (snapshot != null)
                IconButton(
                  tooltip: 'Export Mentor PDF',
                  onPressed: () => _openExportPdf(snapshot),
                  icon: const Icon(Icons.picture_as_pdf_rounded, size: 22),
                ),
              const SizedBox(width: 4),
            ],
          ),
          body: Builder(
            builder: (context) {
              if (state.status == HabitsStatus.loading && snapshot == null) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot == null) {
                return const EmptyState(
                  icon: Icons.insights_rounded,
                  title: 'No Insights Yet',
                  message:
                      'Create and complete habits to view real-time completion trends and mentor coaching.',
                );
              }

              final report = HabitAnalyticsCalculator.buildInsightsReport(
                snapshot: snapshot,
                period: _period,
              );
              final mentorAnalysis = HabitMentorAnalyzer.analyze(
                snapshot: snapshot,
                report: report,
              );
              final overallLevel = snapshot.overallLevel;

              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SegmentedPillTabs<int>(
                      selectedValue: _tabIndex,
                      onChanged: (next) => setState(() => _tabIndex = next),
                      activeColor: kHabitGreen,
                      verticalItemPadding: 10,
                      fontSize: 13.5,
                      options: const [
                        SegmentedPillOption(
                          value: 0,
                          label: 'Overall',
                          icon: Icons.access_time_rounded,
                        ),
                        SegmentedPillOption(
                          value: 1,
                          label: 'Habits',
                          icon: Icons.bar_chart_rounded,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    HabitInsightsPeriodSelector(
                      selectedPeriod: _period,
                      onTap: _pickPeriod,
                    ),
                    const SizedBox(height: 14),
                    if (_tabIndex == 0) ...[
                      HabitCompletionDonutCard(report: report),
                      const SizedBox(height: 12),
                      HabitInsightsMiniStatsRow(
                        snapshot: snapshot,
                        onBadgesTap: () => showHabitBadgesSheet(
                          context,
                          badges: snapshot.badges,
                        ),
                        onLevelTap: () => showHabitLevelRoadmapSheet(
                          context,
                          currentLevel: overallLevel.level,
                          activeDays: snapshot.activeConsistencyDays,
                        ),
                      ),
                      const SizedBox(height: 14),
                      HabitMentorCoachingCard(
                        analysis: mentorAnalysis,
                        onExportPdfTap: () => _openExportPdf(snapshot),
                      ),
                      const SizedBox(height: 14),
                      HabitCompletionTrendCard(report: report),
                      const SizedBox(height: 14),
                      HabitPerformanceCard(
                        report: report,
                        onHabitTap: _openHabitDetail,
                      ),
                      const SizedBox(height: 14),
                      HabitHighlightsCard(
                        report: report,
                        onHabitTap: _openHabitDetail,
                      ),
                    ] else if (report.habitPerformances.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(top: 36),
                        child: EmptyState(
                          icon: Icons.bar_chart_rounded,
                          title: 'No Habits to Analyze',
                          message:
                              'Add habits to compare per-habit streaks, XP, and completion rates.',
                        ),
                      )
                    else
                      ...report.habitPerformances.map((entry) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: HabitBreakdownItemCard(
                            stats: entry.key,
                            completionRatio: entry.value,
                            onTap: () => _openHabitDetail(entry.key.habit.id),
                          ),
                        );
                      }),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
