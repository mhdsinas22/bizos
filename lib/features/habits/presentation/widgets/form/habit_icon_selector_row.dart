import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_icon_catalog.dart';
import 'package:bizos/features/habits/presentation/widgets/common/habit_theme_constants.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class HabitIconSelectorRow extends StatelessWidget {
  final String selectedIconKey;
  final ValueChanged<String> onIconSelected;
  final VoidCallback onMoreTap;

  const HabitIconSelectorRow({
    super.key,
    required this.selectedIconKey,
    required this.onIconSelected,
    required this.onMoreTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeSpec = HabitIconCatalog.resolve(selectedIconKey);
    final isExtraSelected = HabitIconCatalog.extraIcons.any(
      (e) => e.key == selectedIconKey,
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        ...HabitIconCatalog.primaryIcons.map((spec) {
          final isSelected = spec.key == selectedIconKey;
          return SelectableHabitIconTile(
            spec: spec,
            isSelected: isSelected,
            onTap: () {
              HapticFeedback.selectionClick();
              onIconSelected(spec.key);
            },
          );
        }),
        GestureDetector(
          onTap: onMoreTap,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isExtraSelected
                      ? (isDark
                            ? activeSpec.color.withValues(alpha: 0.2)
                            : activeSpec.lightBg)
                      : (isDark
                            ? Colors.white.withValues(alpha: 0.06)
                            : const Color(0xFFF8FAFC)),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isExtraSelected
                        ? kHabitGreen
                        : (isDark
                              ? AppTheme.darkBorder
                              : const Color(0xFFE2E8F0)),
                    width: isExtraSelected ? 1.8 : 1,
                  ),
                ),
                child: Icon(
                  isExtraSelected ? activeSpec.icon : Icons.more_horiz_rounded,
                  color: isExtraSelected
                      ? activeSpec.color
                      : (isDark ? Colors.white70 : const Color(0xFF475569)),
                ),
              ),
              if (isExtraSelected)
                Positioned(
                  right: -4,
                  top: -4,
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: const BoxDecoration(
                      color: kHabitGreen,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 12,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class SelectableHabitIconTile extends StatelessWidget {
  final HabitIconSpec spec;
  final bool isSelected;
  final VoidCallback onTap;

  const SelectableHabitIconTile({
    super.key,
    required this.spec,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isDark ? spec.color.withValues(alpha: 0.18) : spec.lightBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected ? kHabitGreen : Colors.transparent,
                width: 1.8,
              ),
            ),
            child: Icon(spec.icon, color: spec.color, size: 24),
          ),
          if (isSelected)
            Positioned(
              right: -4,
              top: -4,
              child: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: kHabitGreen,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark ? AppTheme.darkCard : Colors.white,
                    width: 1.5,
                  ),
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 11,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
