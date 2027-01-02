import 'package:bizos/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

class SegmentedPillOption<T> {
  final T value;
  final String label;
  final IconData? icon;

  const SegmentedPillOption({
    required this.value,
    required this.label,
    this.icon,
  });
}

/// Global reusable animated segmented pill tab bar.
class SegmentedPillTabs<T> extends StatelessWidget {
  final List<SegmentedPillOption<T>> options;
  final T selectedValue;
  final ValueChanged<T> onChanged;
  final Color activeColor;
  final Color? trackColor;
  final double borderRadius;
  final double verticalItemPadding;
  final double fontSize;

  const SegmentedPillTabs({
    super.key,
    required this.options,
    required this.selectedValue,
    required this.onChanged,
    this.activeColor = const Color(0xFF28A726),
    this.trackColor,
    this.borderRadius = 24,
    this.verticalItemPadding = 9,
    this.fontSize = 13,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final resolvedTrack =
        trackColor ?? (isDark ? AppTheme.darkCard : const Color(0xFFF1F5F9));

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: resolvedTrack,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Row(
        children: options.map((option) {
          final isSelected = option.value == selectedValue;
          final inactiveFg = isDark
              ? const Color(0xFF94A3B8)
              : const Color(0xFF334155);

          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(option.value),
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 175),
                padding: EdgeInsets.symmetric(vertical: verticalItemPadding),
                decoration: BoxDecoration(
                  color: isSelected ? activeColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(borderRadius - 4),
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (option.icon != null) ...[
                      Icon(
                        option.icon,
                        size: 16.5,
                        color: isSelected ? Colors.white : inactiveFg,
                      ),
                      const SizedBox(width: 6),
                    ],
                    Flexible(
                      child: Text(
                        option.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: fontSize,
                          fontWeight: isSelected
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: isSelected ? Colors.white : inactiveFg,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
