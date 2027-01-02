import 'package:bizos/core/widgets/app_surface_card.dart';
import 'package:bizos/features/habits/domain/entities/personal_habit_entity.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_icon_catalog.dart';
import 'package:bizos/features/habits/presentation/widgets/form/habit_form_field_label.dart';
import 'package:bizos/features/habits/presentation/widgets/form/habit_frequency_selector.dart';
import 'package:bizos/features/habits/presentation/widgets/form/habit_icon_selector_row.dart';
import 'package:bizos/features/habits/presentation/widgets/form/habit_selector_field_tile.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class HabitFormCard extends StatelessWidget {
  final TextEditingController nameController;
  final String selectedIconKey;
  final HabitFrequencyType frequencyType;
  final String daysDisplayText;
  final String targetLabel;
  final DateTime startDate;
  final bool isEditing;
  final ValueChanged<String> onIconSelected;
  final VoidCallback onOpenMoreIcons;
  final ValueChanged<HabitFrequencyType> onFrequencyChanged;
  final VoidCallback onOpenSelectDays;
  final VoidCallback onOpenTargetPicker;
  final VoidCallback onPickStartDate;

  const HabitFormCard({
    super.key,
    required this.nameController,
    required this.selectedIconKey,
    required this.frequencyType,
    required this.daysDisplayText,
    required this.targetLabel,
    required this.startDate,
    required this.isEditing,
    required this.onIconSelected,
    required this.onOpenMoreIcons,
    required this.onFrequencyChanged,
    required this.onOpenSelectDays,
    required this.onOpenTargetPicker,
    required this.onPickStartDate,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeSpec = HabitIconCatalog.resolve(selectedIconKey);

    return AppSurfaceCard(
      borderRadius: 24,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const HabitFormFieldLabel('Habit Name'),
          const SizedBox(height: 8),
          TextField(
            controller: nameController,
            textCapitalization: TextCapitalization.words,
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
            decoration: InputDecoration(
              hintText: 'e.g. Workout, Read Books',
              prefixIcon: Padding(
                padding: const EdgeInsets.all(10),
                child: Icon(
                  activeSpec.icon,
                  color: activeSpec.color,
                  size: 22,
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const HabitFormFieldLabel('Icon'),
          const SizedBox(height: 10),
          HabitIconSelectorRow(
            selectedIconKey: selectedIconKey,
            onIconSelected: onIconSelected,
            onMoreTap: onOpenMoreIcons,
          ),
          const SizedBox(height: 20),
          const HabitFormFieldLabel('Frequency'),
          const SizedBox(height: 10),
          HabitFrequencySelector(
            selectedFrequency: frequencyType,
            daysDisplayText: daysDisplayText,
            onFrequencyChanged: onFrequencyChanged,
            onSelectDaysTap: onOpenSelectDays,
          ),
          const SizedBox(height: 18),
          const HabitFormFieldLabel('Target', optionalText: '(Optional)'),
          const SizedBox(height: 8),
          HabitSelectorFieldTile(
            icon: Icons.access_time_rounded,
            text: targetLabel.isEmpty ? 'No target' : targetLabel,
            onTap: onOpenTargetPicker,
          ),
          const SizedBox(height: 18),
          const HabitFormFieldLabel('Start Date'),
          const SizedBox(height: 8),
          HabitSelectorFieldTile(
            icon: Icons.calendar_today_outlined,
            text: DateFormat('MMM d, yyyy').format(startDate),
            onTap: onPickStartDate,
          ),
          if (!isEditing) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  size: 15,
                  color: isDark
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF64748B),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Habits can be deleted while at Level 1 (Starter). From Level 2 onwards, deletion is locked to preserve your streak.',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: isDark
                          ? const Color(0xFF94A3B8)
                          : const Color(0xFF64748B),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
