import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/features/subscription/presentation/widgets/premium_crown_illustration.dart';
import 'package:material_ui/material_ui.dart';

/// Clean, uncluttered hero heading section for the Subscription screen.
/// Eliminates overlapping background gradients and oversized illustrations
/// to maintain a lightweight, trustworthy SaaS visual hierarchy.
class PremiumHeroSection extends StatelessWidget {
  final String eyebrowText;
  final String title;
  final String subtitle;

  const PremiumHeroSection({
    super.key,
    this.eyebrowText = 'GO PREMIUM',
    this.title = 'Do more with Premium',
    this.subtitle =
        'Get advanced features, manage multiple businesses, and grow faster with Haptic One.',
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1A2E1D) : const Color(0xFFECF7DC),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark ? const Color(0xFF2B4A30) : const Color(0xFFD8EEBE),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CrownBadgeIcon(
                size: 13,
                color: isDark
                    ? AppTheme.primaryLightColor
                    : const Color(0xFF4F9215),
              ),
              const SizedBox(width: 6),
              Text(
                eyebrowText,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.7,
                  color: isDark
                      ? AppTheme.primaryLightColor
                      : const Color(0xFF4F9215),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          title,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            height: 1.18,
            letterSpacing: -0.7,
            color: isDark ? AppTheme.darkTextPrimary : const Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w400,
            height: 1.45,
            color: isDark
                ? AppTheme.darkTextSecondary
                : const Color(0xFF64748B),
          ),
        ),
      ],
    );
  }
}
