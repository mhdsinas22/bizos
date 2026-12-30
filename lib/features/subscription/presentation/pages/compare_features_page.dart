import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/features/subscription/presentation/widgets/feature_comparison_row.dart';
import 'package:bizos/features/subscription/presentation/widgets/feature_comparison_table.dart';
import 'package:bizos/features/subscription/presentation/widgets/premium_cta_card.dart';
import 'package:material_ui/material_ui.dart';

/// Detailed Free vs Premium Feature Comparison screen ("Compare Features").
class CompareFeaturesPage extends StatelessWidget {
  final List<FeatureComparisonItem> features;
  final String freePriceText;
  final String freePeriodSubtext;
  final String premiumPriceText;
  final String premiumPeriodSubtext;
  final VoidCallback? onUpgradePressed;

  const CompareFeaturesPage({
    super.key,
    this.features = FeatureComparisonTable.defaultItems,
    this.freePriceText = '₹0',
    this.freePeriodSubtext = 'forever',
    this.premiumPriceText = '₹399',
    this.premiumPeriodSubtext = 'per month',
    this.onUpgradePressed,
  });

  void _handleDefaultUpgradeTap(BuildContext context) {
    if (onUpgradePressed != null) {
      onUpgradePressed!();
      return;
    }
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppTheme.darkBg : const Color(0xFFF9FBF8);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            CompareFeaturesHeader(
              onBackPressed: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const CompareFeaturesHeroCard(),
                        const SizedBox(height: 16),
                        FeatureComparisonTable(
                          items: features,
                          freePriceText: freePriceText,
                          freePeriodSubtext: freePeriodSubtext,
                          premiumPriceText: premiumPriceText,
                          premiumPeriodSubtext: premiumPeriodSubtext,
                        ),
                        const SizedBox(height: 16),
                        PremiumCtaCard(
                          onPressed: () => _handleDefaultUpgradeTap(context),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Screen header for CompareFeaturesPage with back button, title, and subtitle.
class CompareFeaturesHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback? onBackPressed;

  const CompareFeaturesHeader({
    super.key,
    this.title = 'Compare Features',
    this.subtitle = 'See what you get with each plan.',
    this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          IconButton(
            onPressed: onBackPressed ?? () => Navigator.of(context).maybePop(),
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 19,
              color: isDark
                  ? AppTheme.darkTextPrimary
                  : const Color(0xFF0F172A),
            ),
            tooltip: 'Back',
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    color: isDark
                        ? AppTheme.darkTextPrimary
                        : const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w400,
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
    );
  }
}
