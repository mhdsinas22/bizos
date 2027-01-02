import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/features/habits/domain/entities/personal_habit_entity.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_theme_constants.dart';
import 'package:bizos/features/habits/presentation/widgets/form/quick_option_card.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

Future<List<int>?> showSelectHabitDaysDialog({
  required BuildContext context,
  required List<int> initialDays,
}) {
  return showDialog<List<int>>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (_) => SelectHabitDaysDialog(initialDays: initialDays),
  );
}

class SelectHabitDaysDialog extends StatefulWidget {
  final List<int> initialDays;

  const SelectHabitDaysDialog({super.key, required this.initialDays});

  @override
  State<SelectHabitDaysDialog> createState() => _SelectHabitDaysDialogState();
}

class _SelectHabitDaysDialogState extends State<SelectHabitDaysDialog> {
  late Set<int> _days;
  String _quickOption = 'custom';

  @override
  void initState() {
    super.initState();
    _days = widget.initialDays.toSet();
    if (_days.isEmpty) {
      _days = {1, 3, 5, 7};
    }
    _syncQuickOptionFromDays();
  }

  void _syncQuickOptionFromDays() {
    final sorted = _days.toList()..sort();
    if (sorted.length == 5 &&
        sorted[0] == 1 &&
        sorted[1] == 2 &&
        sorted[2] == 3 &&
        sorted[3] == 4 &&
        sorted[4] == 5) {
      _quickOption = 'weekdays';
    } else if (sorted.length == 2 && sorted[0] == 6 && sorted[1] == 7) {
      _quickOption = 'weekends';
    } else if (sorted.length == 4 &&
        sorted[0] == 1 &&
        sorted[1] == 3 &&
        sorted[2] == 5 &&
        sorted[3] == 7) {
      _quickOption = 'every2nd';
    } else {
      _quickOption = 'custom';
    }
  }

  void _toggleDay(int day) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_days.contains(day)) {
        if (_days.length > 1) {
          _days.remove(day);
        }
      } else {
        _days.add(day);
      }
      _syncQuickOptionFromDays();
    });
  }

  void _applyPreset(String preset, Set<int> nextDays) {
    HapticFeedback.selectionClick();
    setState(() {
      _quickOption = preset;
      if (nextDays.isNotEmpty) {
        _days = Set<int>.from(nextDays);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      backgroundColor: isDark ? AppTheme.darkSurface : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: InkWell(
                      onTap: () => Navigator.pop(context),
                      borderRadius: BorderRadius.circular(20),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(Icons.close_rounded, size: 22),
                      ),
                    ),
                  ),
                  Text(
                    'Select Days',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Choose the days you want to do this habit.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: isDark
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  HabitWeekdayOptionCard(
                    weekday: 1,
                    isSelected: _days.contains(1),
                    onTap: () => _toggleDay(1),
                  ),
                  const SizedBox(width: 10),
                  HabitWeekdayOptionCard(
                    weekday: 2,
                    isSelected: _days.contains(2),
                    onTap: () => _toggleDay(2),
                  ),
                  const SizedBox(width: 10),
                  HabitWeekdayOptionCard(
                    weekday: 3,
                    isSelected: _days.contains(3),
                    onTap: () => _toggleDay(3),
                  ),
                  const SizedBox(width: 10),
                  HabitWeekdayOptionCard(
                    weekday: 4,
                    isSelected: _days.contains(4),
                    onTap: () => _toggleDay(4),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  HabitWeekdayOptionCard(
                    weekday: 5,
                    isSelected: _days.contains(5),
                    onTap: () => _toggleDay(5),
                  ),
                  const SizedBox(width: 10),
                  HabitWeekdayOptionCard(
                    weekday: 6,
                    isSelected: _days.contains(6),
                    onTap: () => _toggleDay(6),
                  ),
                  const SizedBox(width: 10),
                  HabitWeekdayOptionCard(
                    weekday: 7,
                    isSelected: _days.contains(7),
                    onTap: () => _toggleDay(7),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(child: SizedBox()),
                ],
              ),
              const SizedBox(height: 18),
              Divider(
                color: isDark ? AppTheme.darkBorder : const Color(0xFFE8EEF5),
              ),
              const SizedBox(height: 10),
              Text(
                'Quick Options',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: QuickOptionCard(
                      icon: Icons.calendar_today_outlined,
                      title: 'Weekdays',
                      subtitle: 'Mon – Fri',
                      isSelected: _quickOption == 'weekdays',
                      onTap: () => _applyPreset('weekdays', {1, 2, 3, 4, 5}),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: QuickOptionCard(
                      icon: Icons.weekend_outlined,
                      title: 'Weekends',
                      subtitle: 'Sat – Sun',
                      isSelected: _quickOption == 'weekends',
                      onTap: () => _applyPreset('weekends', {6, 7}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: QuickOptionCard(
                      icon: Icons.sync_rounded,
                      useSyncIcon: true,
                      title: 'Every other Day',
                      subtitle: 'Mon, Wed, Fri, Sun',
                      isSelected: _quickOption == 'every2nd',
                      onTap: () => _applyPreset('every2nd', {1, 3, 5, 7}),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: QuickOptionCard(
                      icon: Icons.event_available_rounded,
                      title: 'Custom',
                      subtitle: 'Choose days',
                      isSelected: _quickOption == 'custom',
                      onTap: () => _applyPreset('custom', const {}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    final sorted = _days.toList()..sort();
                    Navigator.pop(context, sorted);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kHabitGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: const Text(
                    'Done',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HabitWeekdayOptionCard extends StatelessWidget {
  final int weekday;
  final bool isSelected;
  final VoidCallback onTap;

  const HabitWeekdayOptionCard({
    super.key,
    required this.weekday,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final label = PersonalHabitEntity.shortWeekdayNames[weekday - 1];

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 170),
          height: 70,
          decoration: BoxDecoration(
            color: isSelected
                ? kHabitGreen
                : (isDark
                      ? Colors.white.withValues(alpha: 0.06)
                      : const Color(0xFFF1F5F9)),
            borderRadius: BorderRadius.circular(16),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: kHabitGreen.withValues(alpha: 0.28),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? Colors.white : Colors.transparent,
                  border: Border.all(
                    color: isSelected ? Colors.white : const Color(0xFF94A3B8),
                    width: 1.8,
                  ),
                ),
                child: isSelected
                    ? const Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: kHabitGreen,
                      )
                    : null,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: isSelected
                      ? Colors.white
                      : (isDark ? Colors.white : const Color(0xFF0F172A)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
