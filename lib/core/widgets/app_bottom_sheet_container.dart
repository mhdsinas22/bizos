import 'package:bizos/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Global reusable rounded modal bottom sheet wrapper with drag handle,
/// optional header title & close action, keyboard inset padding, and height cap.
class AppBottomSheetContainer extends StatelessWidget {
  final Widget child;
  final String? title;
  final String? subtitle;
  final bool showCloseButton;
  final double? maxHeightFactor;
  final EdgeInsetsGeometry contentPadding;

  const AppBottomSheetContainer({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.showCloseButton = false,
    this.maxHeightFactor,
    this.contentPadding = const EdgeInsets.fromLTRB(20, 14, 20, 24),
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenHeight = MediaQuery.of(context).size.height;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        constraints: maxHeightFactor != null
            ? BoxConstraints(maxHeight: screenHeight * maxHeightFactor!)
            : null,
        padding: contentPadding,
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkSurface : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : Colors.black12,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            if (title != null) ...[
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      title!,
                      style: TextStyle(
                        fontSize: 18.5,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                  ),
                  if (showCloseButton)
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ],
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                style: TextStyle(
                  fontSize: 13,
                  color: isDark
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF64748B),
                ),
              ),
            ],
            if (title != null || subtitle != null) const SizedBox(height: 12),
            Flexible(child: child),
          ],
        ),
      ),
    );
  }
}
