import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/features/subscription/presentation/widgets/premium_crown_illustration.dart';
import 'package:material_ui/material_ui.dart';

/// Compact horizontal card displaying the user's current subscription status.
/// Designed to communicate active plan context clearly without consuming
/// excessive vertical space.
class CurrentPlanCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String badgeLabel;

  const CurrentPlanCard({
    super.key,
    this.title = "You're on Free Plan",
    this.subtitle = 'Manage 1 business with basic features.',
    this.badgeLabel = 'Free Plan',
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF132018) : const Color(0xFFF4FAEC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF243B2A) : const Color(0xFFDCEFC4),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1F3323) : const Color(0xFFE3F3CC),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: const CrownBadgeIcon(size: 18, color: Color(0xFF5FB31D)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                    height: 1.2,
                    color: isDark
                        ? AppTheme.darkTextPrimary
                        : const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w400,
                    height: 1.35,
                    color: isDark
                        ? AppTheme.darkTextSecondary
                        : const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF213724) : const Color(0xFFE2F3C8),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              badgeLabel,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: isDark
                    ? AppTheme.primaryLightColor
                    : const Color(0xFF478612),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
