import 'dart:math' as math;
import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/features/subscription/presentation/widgets/feature_comparison_row.dart';
import 'package:bizos/features/subscription/presentation/widgets/premium_crown_illustration.dart';
import 'package:material_ui/material_ui.dart';

/// Compact promotional hero card shown at the top of the Compare Features screen.
class CompareFeaturesHeroCard extends StatelessWidget {
  final String title;
  final String subtitle;

  const CompareFeaturesHeroCard({
    super.key,
    this.title = 'Choose the right plan',
    this.subtitle =
        'Everything you need to manage, track and grow your business.',
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [const Color(0xFF152219), const Color(0xFF111B14)]
              : [const Color(0xFFF3FAEA), const Color(0xFFEBF7DA)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF263B2B) : const Color(0xFFDFF0C8),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF213424) : const Color(0xFFE3F3CA),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.bar_chart_rounded,
              size: 22,
              color: Color(0xFF63B81E),
            ),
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
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    color: isDark
                        ? AppTheme.darkTextPrimary
                        : const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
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
          const SizedBox(width: 6),
          const PremiumCrownIllustration(size: 86),
        ],
      ),
    );
  }
}

/// Complete 3-column Free vs Premium feature comparison table.
/// Uses adaptive column sizing on standard/large phones and graceful
/// horizontal scroll fallback on ultra-narrow viewports (< 310px).
class FeatureComparisonTable extends StatelessWidget {
  final List<FeatureComparisonItem> items;
  final String freePriceText;
  final String freePeriodSubtext;
  final String premiumPriceText;
  final String premiumPeriodSubtext;

  const FeatureComparisonTable({
    super.key,
    required this.items,
    this.freePriceText = '₹0',
    this.freePeriodSubtext = 'forever',
    this.premiumPriceText = '₹399',
    this.premiumPeriodSubtext = 'per month',
  });

  static const List<FeatureComparisonItem> defaultItems = [
    FeatureComparisonItem(
      icon: Icons.account_balance_wallet_rounded,
      title: 'Personal expense tracking',
      subtitle: 'Track all your expenses',
      freeAvailability: FeatureAvailability.included(),
      premiumAvailability: FeatureAvailability.included(),
    ),
    FeatureComparisonItem(
      icon: Icons.event_available_rounded,
      title: 'Personal tasks & reminders',
      subtitle: 'Manage your daily tasks',
      freeAvailability: FeatureAvailability.excluded(),
      premiumAvailability: FeatureAvailability.included(),
    ),
    FeatureComparisonItem(
      icon: Icons.storefront_rounded,
      title: 'Business management',
      subtitle: 'Add and manage businesses',
      freeAvailability: FeatureAvailability.label('1 business'),
      premiumAvailability: FeatureAvailability.label('Unlimited'),
    ),
    FeatureComparisonItem(
      icon: Icons.people_alt_rounded,
      title: 'Staff management',
      subtitle: 'Add staff, assign roles',
      freeAvailability: FeatureAvailability.excluded(),
      premiumAvailability: FeatureAvailability.included(),
    ),
    FeatureComparisonItem(
      icon: Icons.dashboard_customize_rounded,
      title: 'Business overview',
      subtitle: 'Real-time revenue, profit & metrics',
      freeAvailability: FeatureAvailability.excluded(),
      premiumAvailability: FeatureAvailability.included(),
    ),
    FeatureComparisonItem(
      icon: Icons.description_rounded,
      title: 'Basic reports',
      subtitle: 'View essential reports',
      freeAvailability: FeatureAvailability.excluded(),
      premiumAvailability: FeatureAvailability.included(),
    ),
    FeatureComparisonItem(
      icon: Icons.bar_chart_rounded,
      title: 'Advanced analytics',
      subtitle: 'Detailed insights & trends',
      freeAvailability: FeatureAvailability.excluded(),
      premiumAvailability: FeatureAvailability.included(),
    ),
    FeatureComparisonItem(
      icon: Icons.insert_drive_file_rounded,
      title: 'Advanced reports',
      subtitle: 'Detailed PDF reports',
      freeAvailability: FeatureAvailability.excluded(),
      premiumAvailability: FeatureAvailability.included(),
    ),
    FeatureComparisonItem(
      icon: Icons.settings_rounded,
      title: 'Business automation',
      subtitle: 'Automate and save time',
      freeAvailability: FeatureAvailability.excluded(),
      premiumAvailability: FeatureAvailability.included(),
    ),
    FeatureComparisonItem(
      icon: Icons.headset_mic_rounded,
      title: 'Priority support',
      subtitle: 'Get faster help',
      freeAvailability: FeatureAvailability.excluded(),
      premiumAvailability: FeatureAvailability.included(),
    ),
    FeatureComparisonItem(
      icon: Icons.location_on_rounded,
      title: 'Multiple business locations',
      subtitle: 'Manage multiple branches',
      freeAvailability: FeatureAvailability.excluded(),
      premiumAvailability: FeatureAvailability.included(),
    ),
    FeatureComparisonItem(
      icon: Icons.upload_rounded,
      title: 'Data export',
      subtitle: 'Export your data anytime',
      freeAvailability: FeatureAvailability.excluded(),
      premiumAvailability: FeatureAvailability.included(),
    ),
    FeatureComparisonItem(
      icon: Icons.star_rounded,
      title: 'Future premium features',
      subtitle: 'Get new features first',
      freeAvailability: FeatureAvailability.excluded(),
      premiumAvailability: FeatureAvailability.included(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        final minTableWidth = 310.0;
        final tableWidth = math.max(constraints.maxWidth, minTableWidth);
        final needsHorizontalScroll = constraints.maxWidth < minTableWidth;

        final tableCard = Container(
          width: tableWidth,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: isDark ? AppTheme.darkSurface : Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isDark ? AppTheme.darkBorder : const Color(0xFFE8EEF5),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.24 : 0.03),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ComparisonTableHeaderRow(
                freePriceText: freePriceText,
                freePeriodSubtext: freePeriodSubtext,
                premiumPriceText: premiumPriceText,
                premiumPeriodSubtext: premiumPeriodSubtext,
              ),
              ...List.generate(items.length, (index) {
                return FeatureComparisonRow(
                  item: items[index],
                  showBottomDivider: index < items.length - 1,
                );
              }),
            ],
          ),
        );

        if (needsHorizontalScroll) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: tableCard,
          );
        }

        return tableCard;
      },
    );
  }
}

/// Top header row of the FeatureComparisonTable showing "Features",
/// "Free" summary column, and "Premium" summary column.
class ComparisonTableHeaderRow extends StatelessWidget {
  final String freePriceText;
  final String freePeriodSubtext;
  final String premiumPriceText;
  final String premiumPeriodSubtext;
  final int featureFlex;
  final int planFlex;

  const ComparisonTableHeaderRow({
    super.key,
    required this.freePriceText,
    required this.freePeriodSubtext,
    required this.premiumPriceText,
    required this.premiumPeriodSubtext,
    this.featureFlex = 54,
    this.planFlex = 23,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dividerColor = isDark ? AppTheme.darkBorder : const Color(0xFFEEF2F6);

    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: dividerColor, width: 1)),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: featureFlex,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 16,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Features',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                      color: isDark
                          ? AppTheme.darkTextPrimary
                          : const Color(0xFF0F172A),
                    ),
                  ),
                ),
              ),
            ),
            VerticalDivider(width: 1, thickness: 1, color: dividerColor),
            Expanded(
              flex: planFlex,
              child: ComparisonPlanColumnHeader(
                planName: 'Free',
                planDescription: 'For individuals',
                priceText: freePriceText,
                periodText: freePeriodSubtext,
                isPremium: false,
                icon: const Icon(
                  Icons.storefront_rounded,
                  size: 18,
                  color: Color(0xFF63B81E),
                ),
              ),
            ),
            VerticalDivider(width: 1, thickness: 1, color: dividerColor),
            Expanded(
              flex: planFlex,
              child: ComparisonPlanColumnHeader(
                planName: 'Premium',
                planDescription: 'For growing businesses',
                priceText: premiumPriceText,
                periodText: premiumPeriodSubtext,
                isPremium: true,
                icon: const CrownBadgeIcon(size: 18, color: Color(0xFF63B81E)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Column header inside the comparison table displaying the plan icon,
/// plan name, short description, price, and billing period.
class ComparisonPlanColumnHeader extends StatelessWidget {
  final String planName;
  final String planDescription;
  final String priceText;
  final String periodText;
  final Widget icon;
  final bool isPremium;

  const ComparisonPlanColumnHeader({
    super.key,
    required this.planName,
    required this.planDescription,
    required this.priceText,
    required this.periodText,
    required this.icon,
    this.isPremium = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      color: isPremium
          ? (isDark
                ? const Color(0xFF142118).withValues(alpha: 0.45)
                : const Color(0xFFFAFDF6))
          : Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF213424) : const Color(0xFFEAF7D8),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: icon,
          ),
          const SizedBox(height: 8),
          Text(
            planName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
              color: isDark
                  ? AppTheme.darkTextPrimary
                  : const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            planDescription,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w400,
              height: 1.15,
              color: isDark
                  ? AppTheme.darkTextSecondary
                  : const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              priceText,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                height: 1.05,
                color: isDark
                    ? AppTheme.darkTextPrimary
                    : const Color(0xFF0F172A),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            periodText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w500,
              color: isDark
                  ? AppTheme.darkTextSecondary
                  : const Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }
}
