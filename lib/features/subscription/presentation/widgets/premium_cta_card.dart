import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/features/subscription/presentation/widgets/premium_crown_illustration.dart';
import 'package:material_ui/material_ui.dart';

/// Bottom promotional CTA card displayed on the Compare Features screen.
class PremiumCtaCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String buttonLabel;
  final VoidCallback? onPressed;

  const PremiumCtaCard({
    super.key,
    this.title = 'Upgrade to Premium',
    this.subtitle =
        'Unlock all features and grow your business with Haptic One.',
    this.buttonLabel = 'Get Premium',
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isVeryNarrow = constraints.maxWidth < 310;

        final ctaButton = SizedBox(
          height: 40,
          child: ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF66BD22),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  buttonLabel,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 17,
                  color: Colors.white,
                ),
              ],
            ),
          ),
        );

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF152019) : const Color(0xFFF3FAEA),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark ? const Color(0xFF263B2B) : const Color(0xFFDFF0C8),
              width: 1,
            ),
          ),
          child: isVeryNarrow
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        _buildCrownLeading(isDark),
                        const SizedBox(width: 12),
                        Expanded(child: _buildTextColumn(isDark)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ctaButton,
                  ],
                )
              : Row(
                  children: [
                    _buildCrownLeading(isDark),
                    const SizedBox(width: 12),
                    Expanded(child: _buildTextColumn(isDark)),
                    const SizedBox(width: 10),
                    ctaButton,
                  ],
                ),
        );
      },
    );
  }

  Widget _buildCrownLeading(bool isDark) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF213424) : const Color(0xFFE4F4CE),
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: const CrownBadgeIcon(size: 22, color: Color(0xFF63B81E)),
    );
  }

  Widget _buildTextColumn(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
            color: isDark ? AppTheme.darkTextPrimary : const Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w400,
            height: 1.3,
            color: isDark
                ? AppTheme.darkTextSecondary
                : const Color(0xFF64748B),
          ),
        ),
      ],
    );
  }
}
