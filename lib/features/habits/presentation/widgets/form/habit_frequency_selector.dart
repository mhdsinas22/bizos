import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/features/habits/domain/entities/personal_habit_entity.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_theme_constants.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class HabitFrequencySelector extends StatelessWidget {
  final HabitFrequencyType selectedFrequency;
  final String daysDisplayText;
  final ValueChanged<HabitFrequencyType> onFrequencyChanged;
  final VoidCallback onSelectDaysTap;

  const HabitFrequencySelector({
    super.key,
    required this.selectedFrequency,
    required this.daysDisplayText,
    required this.onFrequencyChanged,
    required this.onSelectDaysTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            HabitFrequencyChipButton(
              label: 'Daily',
              icon: Icons.calendar_today_rounded,
              isSelected: selectedFrequency == HabitFrequencyType.daily,
              onTap: () {
                HapticFeedback.selectionClick();
                onFrequencyChanged(HabitFrequencyType.daily);
              },
            ),
            const SizedBox(width: 8),
            HabitFrequencyChipButton(
              label: 'Weekly',
              icon: Icons.event_repeat_rounded,
              isSelected: selectedFrequency == HabitFrequencyType.weekly,
              onTap: () {
                HapticFeedback.selectionClick();
                onFrequencyChanged(HabitFrequencyType.weekly);
              },
            ),
            const SizedBox(width: 8),
            HabitFrequencyChipButton(
              label: 'Custom',
              icon: Icons.tune_rounded,
              isSelected: selectedFrequency == HabitFrequencyType.custom,
              onTap: () {
                HapticFeedback.selectionClick();
                onFrequencyChanged(HabitFrequencyType.custom);
              },
            ),
          ],
        ),
        const SizedBox(height: 14),
        HabitSelectDaysCard(
          daysDisplayText: daysDisplayText,
          onTap: onSelectDaysTap,
        ),
      ],
    );
  }
}

class HabitFrequencyChipButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const HabitFrequencyChipButton({
    super.key,
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 42,
          decoration: BoxDecoration(
            color: isSelected
                ? kHabitGreen
                : (isDark
                      ? Colors.white.withValues(alpha: 0.05)
                      : const Color(0xFFF8FAFC)),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? kHabitGreen
                  : (isDark ? AppTheme.darkBorder : const Color(0xFFE2E8F0)),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: isSelected
                    ? Colors.white
                    : (isDark
                          ? const Color(0xFF94A3B8)
                          : const Color(0xFF475569)),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: isSelected
                      ? Colors.white
                      : (isDark ? Colors.white : const Color(0xFF1E293B)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HabitSelectDaysCard extends StatelessWidget {
  final String daysDisplayText;
  final VoidCallback onTap;

  const HabitSelectDaysCard({
    super.key,
    required this.daysDisplayText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isDark
              ? kHabitGreen.withValues(alpha: 0.12)
              : const Color(0xFFF3FBF2),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: kHabitGreen.withValues(alpha: 0.55),
            width: 1.2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: kHabitGreen.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.date_range_rounded,
                color: kHabitGreen,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Select Days',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    daysDisplayText,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: isDark
                          ? const Color(0xFFCBD5E1)
                          : const Color(0xFF475569),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFF64748B),
            ),
          ],
        ),
      ),
    );
  }
}
