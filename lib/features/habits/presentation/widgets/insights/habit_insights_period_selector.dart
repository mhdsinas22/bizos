import 'package:bizos/core/widgets/app_bottom_sheet_container.dart';
import 'package:bizos/core/widgets/app_surface_card.dart';
import 'package:bizos/features/habits/domain/services/habit_analytics_calculator.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_theme_constants.dart';
import 'package:material_ui/material_ui.dart';

Future<HabitInsightsPeriod?> showHabitInsightsPeriodSheet({
  required BuildContext context,
  required HabitInsightsPeriod currentPeriod,
}) {
  return showModalBottomSheet<HabitInsightsPeriod>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final isDark = Theme.of(ctx).brightness == Brightness.dark;
      return AppBottomSheetContainer(
        title: 'Select Insights Period',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: HabitInsightsPeriod.values.map((p) {
            final selected = p == currentPeriod;
            return ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              leading: Icon(
                Icons.calendar_today_rounded,
                size: 19,
                color: selected ? kHabitGreen : const Color(0xFF64748B),
              ),
              title: Text(
                p.label,
                style: TextStyle(
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: selected
                      ? kHabitGreen
                      : (isDark ? Colors.white : const Color(0xFF0F172A)),
                ),
              ),
              trailing: selected
                  ? const Icon(Icons.check_circle_rounded, color: kHabitGreen)
                  : null,
              onTap: () => Navigator.pop(ctx, p),
            );
          }).toList(),
        ),
      );
    },
  );
}

class HabitInsightsPeriodSelector extends StatelessWidget {
  final HabitInsightsPeriod selectedPeriod;
  final VoidCallback onTap;

  const HabitInsightsPeriodSelector({
    super.key,
    required this.selectedPeriod,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppSurfaceCard(
      borderRadius: 16,
      showShadow: false,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: onTap,
      child: Row(
        children: [
          Icon(
            Icons.calendar_today_outlined,
            size: 17,
            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF334155),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              selectedPeriod.label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
          ),
          Icon(
            Icons.keyboard_arrow_down_rounded,
            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
          ),
        ],
      ),
    );
  }
}
