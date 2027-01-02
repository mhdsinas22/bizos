import 'package:bizos/core/widgets/gradient_cta_button.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_theme_constants.dart';
import 'package:material_ui/material_ui.dart';

class MyHabitsSectionHeader extends StatelessWidget {
  final bool showViewAll;
  final VoidCallback onViewAllTap;
  final VoidCallback onAddHabitTap;

  const MyHabitsSectionHeader({
    super.key,
    required this.showViewAll,
    required this.onViewAllTap,
    required this.onAddHabitTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Text(
                'My Habits',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.4,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
              if (showViewAll) ...[
                const SizedBox(width: 8),
                TextButton(
                  onPressed: onViewAllTap,
                  style: TextButton.styleFrom(
                    foregroundColor: kHabitGreen,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'View All',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        GradientCtaButton(
          label: 'Add Habit',
          icon: Icons.add_rounded,
          fullWidth: false,
          borderRadius: 22,
          fontSize: 13.5,
          iconSize: 18,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          gradientColors: kHabitGradientColors,
          shadowColor: kHabitGreen,
          onPressed: onAddHabitTap,
        ),
      ],
    );
  }
}
