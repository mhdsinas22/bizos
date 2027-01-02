import 'package:bizos/core/widgets/app_bottom_sheet_container.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_theme_constants.dart';
import 'package:material_ui/material_ui.dart';

Future<String?> showHabitTargetPickerSheet({
  required BuildContext context,
  required String currentTarget,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => HabitTargetPickerSheet(currentTarget: currentTarget),
  );
}

class HabitTargetPickerSheet extends StatefulWidget {
  final String currentTarget;

  static const List<String> targetPresets = [
    '',
    '10 min',
    '15 min',
    '20 min',
    '30 min',
    '45 min',
    '60 min',
    '2.5 L',
    '10 pages',
  ];

  const HabitTargetPickerSheet({
    super.key,
    required this.currentTarget,
  });

  @override
  State<HabitTargetPickerSheet> createState() => _HabitTargetPickerSheetState();
}

class _HabitTargetPickerSheetState extends State<HabitTargetPickerSheet> {
  late final TextEditingController _customController;

  @override
  void initState() {
    super.initState();
    _customController = TextEditingController(text: widget.currentTarget);
  }

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppBottomSheetContainer(
      title: 'Set Daily Target (Optional)',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: HabitTargetPickerSheet.targetPresets.map((preset) {
              final label = preset.isEmpty ? 'No target' : preset;
              final isSelected = widget.currentTarget == preset;
              return ChoiceChip(
                label: Text(label),
                selected: isSelected,
                selectedColor: kHabitGreenSoft,
                labelStyle: TextStyle(
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected
                      ? kHabitGreenDark
                      : (isDark ? Colors.white70 : const Color(0xFF334155)),
                ),
                onSelected: (_) => Navigator.pop(context, preset),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _customController,
            decoration: const InputDecoration(
              labelText: 'Or type custom target',
              hintText: 'e.g. 30 min, 2.5 L, 15 pages',
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton(
              onPressed: () =>
                  Navigator.pop(context, _customController.text.trim()),
              style: ElevatedButton.styleFrom(
                backgroundColor: kHabitGreen,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Apply Target'),
            ),
          ),
        ],
      ),
    );
  }
}
