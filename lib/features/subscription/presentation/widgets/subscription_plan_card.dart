import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/features/subscription/presentation/widgets/plan_feature_item.dart';
import 'package:bizos/features/subscription/presentation/widgets/plan_feature_list.dart';
import 'package:bizos/features/subscription/presentation/widgets/plan_price_section.dart';
import 'package:bizos/features/subscription/presentation/widgets/premium_crown_illustration.dart';
import 'package:material_ui/material_ui.dart';

/// Spacious, balanced subscription plan card for Free and Premium tiers.
///
/// Follows a consistent vertical structure:
/// 1. Plan icon, plan name, and optional "Best Value" badge
/// 2. Short plan description (without truncation)
/// 3. Price, billing period, and billing information ([PlanPriceSection])
/// 4. Primary CTA button or Current Plan status button
/// 5. Divider
/// 6. Concise feature summary ([PlanFeatureList])
class SubscriptionPlanCard extends StatelessWidget {
  final String planName;
  final String planSubtitle;
  final String priceText;
  final String periodLabel;
  final String billingCaption;
  final String buttonLabel;
  final bool isHighlighted;
  final bool isCurrentPlan;
  final String? badgeText;
  final Widget icon;
  final List<PlanFeatureData> features;
  final VoidCallback? onActionPressed;

  const SubscriptionPlanCard({
    super.key,
    required this.planName,
    required this.planSubtitle,
    required this.priceText,
    required this.periodLabel,
    required this.billingCaption,
    required this.buttonLabel,
    required this.icon,
    required this.features,
    this.isHighlighted = false,
    this.isCurrentPlan = false,
    this.badgeText,
    this.onActionPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Color backgroundColor = isHighlighted
        ? (isDark ? const Color(0xFF121F17) : const Color(0xFFF7FCF2))
        : (isDark ? AppTheme.darkSurface : Colors.white);

    final Color borderColor = isHighlighted
        ? (isDark ? const Color(0xFF5FB31D) : const Color(0xFF8AD04E))
        : (isDark ? AppTheme.darkBorder : const Color(0xFFE2E8F0));

    final double borderWidth = isHighlighted ? 1.5 : 1.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: borderWidth),
        boxShadow: [
          BoxShadow(
            color: isHighlighted
                ? const Color(
                    0xFF63B81E,
                  ).withValues(alpha: isDark ? 0.10 : 0.06)
                : Colors.black.withValues(alpha: isDark ? 0.20 : 0.03),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Plan icon, plan name, and optional "Best Value" badge
          // 2. Short description
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1F3323)
                      : const Color(0xFFE8F6D5),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: icon,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Text(
                          planName,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                            height: 1.2,
                            color: isDark
                                ? AppTheme.darkTextPrimary
                                : const Color(0xFF0F172A),
                          ),
                        ),
                        if (badgeText != null && badgeText!.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF63B81E),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const CrownBadgeIcon(
                                  size: 11,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  badgeText!,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    letterSpacing: -0.1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      planSubtitle,
                      style: TextStyle(
                        fontSize: 13.5,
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
            ],
          ),
          const SizedBox(height: 18),
          // 3 & 4. Price, billing period, and billing information
          PlanPriceSection(
            priceText: priceText,
            periodLabel: periodLabel,
            billingCaption: billingCaption,
          ),
          const SizedBox(height: 16),
          // 5. Primary button or current-plan status
          SizedBox(
            width: double.infinity,
            height: 46,
            child: isHighlighted && !isCurrentPlan
                ? ElevatedButton(
                    onPressed: onActionPressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF63B81E),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      buttonLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                    ),
                  )
                : TextButton(
                    onPressed: onActionPressed,
                    style: TextButton.styleFrom(
                      backgroundColor: isDark
                          ? const Color(0xFF1E293B)
                          : const Color(0xFFF1F5F9),
                      foregroundColor: isDark
                          ? AppTheme.darkTextSecondary
                          : const Color(0xFF475569),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      buttonLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 18),
          // 6. Divider
          Divider(
            height: 1,
            thickness: 1,
            color: isDark ? AppTheme.darkBorder : const Color(0xFFE2E8F0),
          ),
          const SizedBox(height: 14),
          // 7. Feature summary
          PlanFeatureList(features: features),
        ],
      ),
    );
  }
}
