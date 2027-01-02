import 'package:bizos/core/widgets/app_bottom_sheet_container.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_icon_catalog.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_theme_constants.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showHabitIconPickerSheet({
  required BuildContext context,
  required String selectedIconKey,
  required ValueChanged<String> onIconSelected,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final isDark = Theme.of(ctx).brightness == Brightness.dark;
      return AppBottomSheetContainer(
        title: 'Choose Habit Icon',
        contentPadding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: HabitIconCatalog.allIcons.map((spec) {
            final selected = spec.key == selectedIconKey;
            return GestureDetector(
              onTap: () {
                onIconSelected(spec.key);
                Navigator.pop(ctx);
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: isDark
                          ? spec.color.withValues(alpha: 0.18)
                          : spec.lightBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: selected ? kHabitGreen : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Icon(spec.icon, color: spec.color, size: 28),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    spec.label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                      color: isDark ? Colors.white70 : const Color(0xFF475569),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      );
    },
  );
}
