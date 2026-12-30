import 'package:bizos/features/subscription/presentation/pages/subscription_page.dart';
import 'package:bizos/features/subscription/presentation/widgets/premium_crown_illustration.dart';
import 'package:bizos/features/subscription/presentation/widgets/subscription_plan_card.dart';
import 'package:material_ui/material_ui.dart';

/// Responsive layout for the Free and Premium plan cards.
///
/// - On mobile viewports (< 560px available width), stacks cards vertically
///   so each card has comfortable full width for prices, buttons, and features.
/// - On wider tablet/desktop layouts (>= 560px available width), displays
///   both cards side by side with equal width and height.
class SubscriptionPlansLayout extends StatelessWidget {
  final bool isPremiumActive;
  final String premiumPriceText;
  final String premiumPeriodLabel;
  final String premiumBillingCaption;
  final VoidCallback? onUpgradePressed;

  const SubscriptionPlansLayout({
    super.key,
    required this.isPremiumActive,
    required this.premiumPriceText,
    required this.premiumPeriodLabel,
    required this.premiumBillingCaption,
    this.onUpgradePressed,
  });

  @override
  Widget build(BuildContext context) {
    final freeCard = SubscriptionPlanCard(
      planName: 'Free',
      planSubtitle: 'For individuals',
      priceText: '₹0',
      periodLabel: '/ month',
      billingCaption: 'Perfect for getting started.',
      buttonLabel: isPremiumActive ? 'Included' : 'Current Plan',
      isHighlighted: false,
      isCurrentPlan: !isPremiumActive,
      icon: const Icon(
        Icons.storefront_rounded,
        size: 22,
        color: Color(0xFF5FB31D),
      ),
      features: SubscriptionPage.freePlanFeatures,
      onActionPressed: null,
    );

    final premiumCard = SubscriptionPlanCard(
      planName: 'Premium',
      planSubtitle: 'For growing businesses',
      priceText: premiumPriceText,
      periodLabel: premiumPeriodLabel,
      billingCaption: premiumBillingCaption,
      buttonLabel: isPremiumActive ? 'Current Plan' : 'Upgrade to Premium',
      isHighlighted: true,
      isCurrentPlan: isPremiumActive,
      badgeText: 'Best Value',
      icon: const CrownBadgeIcon(size: 22, color: Color(0xFF5FB31D)),
      features: SubscriptionPage.premiumPlanFeatures,
      onActionPressed: isPremiumActive ? null : onUpgradePressed,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final useSideBySideLayout = constraints.maxWidth >= 560;

        if (!useSideBySideLayout) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [freeCard, const SizedBox(height: 16), premiumCard],
          );
        }

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: freeCard),
              const SizedBox(width: 16),
              Expanded(child: premiumCard),
            ],
          ),
        );
      },
    );
  }
}
