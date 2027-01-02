import 'package:bizos/core/widgets/app_surface_card.dart';
import 'package:bizos/core/widgets/segmented_pill_tabs.dart';
import 'package:bizos/features/habits/domain/services/habit_analytics_calculator.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_theme_constants.dart';
import 'package:material_ui/material_ui.dart';

class HabitProgressChartCard extends StatelessWidget {
  final HabitProgressScale selectedScale;
  final ValueChanged<HabitProgressScale> onScaleChanged;
  final List<HabitChartBarPoint> points;

  const HabitProgressChartCard({
    super.key,
    required this.selectedScale,
    required this.onScaleChanged,
    required this.points,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Progress',
            style: TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 12),
          SegmentedPillTabs<HabitProgressScale>(
            selectedValue: selectedScale,
            onChanged: onScaleChanged,
            activeColor: kHabitGreen,
            trackColor: isDark
                ? Colors.white.withValues(alpha: 0.05)
                : const Color(0xFFF1F5F9),
            borderRadius: 22,
            verticalItemPadding: 8,
            options: const [
              SegmentedPillOption(
                value: HabitProgressScale.week,
                label: 'Week',
              ),
              SegmentedPillOption(
                value: HabitProgressScale.month,
                label: 'Month',
              ),
              SegmentedPillOption(
                value: HabitProgressScale.year,
                label: 'Year',
              ),
            ],
          ),
          const SizedBox(height: 18),
          HabitVerticalBarChart(points: points),
        ],
      ),
    );
  }
}

class HabitVerticalBarChart extends StatelessWidget {
  final List<HabitChartBarPoint> points;

  const HabitVerticalBarChart({super.key, required this.points});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const yLabels = ['100%', '75%', '50%', '25%', '0%'];

    return SizedBox(
      height: 158,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              ...yLabels.map(
                (lbl) => Text(
                  lbl,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? const Color(0xFF94A3B8)
                        : const Color(0xFF64748B),
                  ),
                ),
              ),
              const SizedBox(height: 18),
            ],
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(
                          5,
                          (_) => Divider(
                            height: 1,
                            thickness: 1,
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.07)
                                : const Color(0xFFF1F5F9),
                          ),
                        ),
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: points.map((pt) {
                          final factor = pt.ratio.clamp(0.05, 1.0);
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                              ),
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: FractionallySizedBox(
                                  heightFactor: factor,
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 240),
                                    decoration: BoxDecoration(
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(8),
                                        bottom: Radius.circular(4),
                                      ),
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: pt.ratio > 0.1
                                            ? const [
                                                Color(0xFF34C22E),
                                                Color(0xFF99E88F),
                                              ]
                                            : [
                                                const Color(
                                                  0xFF94A3B8,
                                                ).withValues(alpha: 0.25),
                                                const Color(
                                                  0xFF94A3B8,
                                                ).withValues(alpha: 0.12),
                                              ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: points.map((pt) {
                    return Expanded(
                      child: Text(
                        pt.label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? const Color(0xFF94A3B8)
                              : const Color(0xFF475569),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
