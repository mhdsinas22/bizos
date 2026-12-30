import 'package:bizos/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

class PersonalSegmentTabButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final bool isLocked;
  final VoidCallback onTap;

  const PersonalSegmentTabButton({
    super.key,
    required this.label,
    required this.icon,
    required this.isSelected,
    this.isLocked = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeIn,
          decoration: BoxDecoration(
            color: isSelected ? primaryColor : Colors.transparent,
            gradient: isSelected
                ? LinearGradient(
                    colors: [
                      const Color(0xFF69BF22),
                      Color.lerp(
                            primaryColor,
                            AppTheme.primaryDarkColor,
                            0.35,
                          ) ??
                          const Color(0xFF4B9912),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            borderRadius: BorderRadius.circular(20),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: const Color(0xFF56A618).withValues(alpha: 0.32),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [],
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 19,
                color: isSelected
                    ? AppTheme.primaryOnColor
                    : (isDark
                          ? const Color(0xFF94A3B8)
                          : const Color(0xFF334155)),
              ),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    letterSpacing: -0.2,
                    color: isSelected
                        ? AppTheme.primaryOnColor
                        : (isDark
                              ? const Color(0xFF94A3B8)
                              : const Color(0xFF334155)),
                  ),
                ),
              ),
              if (isLocked) ...[
                const SizedBox(width: 4),
                Icon(
                  Icons.lock_rounded,
                  size: 12,
                  color: isSelected
                      ? AppTheme.primaryOnColor.withValues(alpha: 0.9)
                      : (isDark
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF64748B)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
