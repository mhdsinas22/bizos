import 'package:bizos/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Immutable data model for a single feature bullet inside a plan card.
class PlanFeatureData {
  final String label;
  final bool isIncluded;

  const PlanFeatureData({required this.label, this.isIncluded = true});
}

/// Renders a single feature row with a consistent green check (included)
/// or muted cross (unavailable) and natural text wrapping.
class PlanFeatureItem extends StatelessWidget {
  final String label;
  final bool isIncluded;

  const PlanFeatureItem({
    super.key,
    required this.label,
    this.isIncluded = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Color iconBgColor = isIncluded
        ? const Color(0xFF63B81E)
        : (isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1));

    final Color textColor = isIncluded
        ? (isDark ? AppTheme.darkTextPrimary : const Color(0xFF1E293B))
        : (isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8));

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1.5),
            child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: iconBgColor,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                isIncluded ? Icons.check_rounded : Icons.close_rounded,
                size: 12,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isIncluded ? FontWeight.w500 : FontWeight.w400,
                height: 1.38,
                color: textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
