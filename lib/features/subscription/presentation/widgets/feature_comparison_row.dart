import 'package:bizos/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Represents how a feature is offered in a given plan (included check,
/// not-included cross, or custom text label such as "1 business" / "Unlimited").
class FeatureAvailability {
  final bool isIncluded;
  final String? customLabel;

  const FeatureAvailability.included() : isIncluded = true, customLabel = null;

  const FeatureAvailability.excluded() : isIncluded = false, customLabel = null;

  const FeatureAvailability.label(String this.customLabel) : isIncluded = true;
}

/// Immutable data model for a single row in the FeatureComparisonTable.
class FeatureComparisonItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final FeatureAvailability freeAvailability;
  final FeatureAvailability premiumAvailability;

  const FeatureComparisonItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.freeAvailability,
    required this.premiumAvailability,
  });
}

/// Renders one row in the 3-column Free vs Premium feature comparison table.
class FeatureComparisonRow extends StatelessWidget {
  final FeatureComparisonItem item;
  final bool showBottomDivider;
  final int featureFlex;
  final int planFlex;

  const FeatureComparisonRow({
    super.key,
    required this.item,
    this.showBottomDivider = true,
    this.featureFlex = 54,
    this.planFlex = 23,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dividerColor = isDark ? AppTheme.darkBorder : const Color(0xFFEEF2F6);

    return Container(
      decoration: BoxDecoration(
        border: showBottomDivider
            ? Border(bottom: BorderSide(color: dividerColor, width: 1))
            : null,
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Column 1: Feature Icon + Title + Subtitle
            Expanded(
              flex: featureFlex,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF213424)
                            : const Color(0xFFEAF7D8),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        item.icon,
                        size: 17,
                        color: const Color(0xFF63B81E),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            item.title,
                            style: TextStyle(
                              fontSize: 12.5,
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
                            item.subtitle,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w400,
                              height: 1.2,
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
              ),
            ),
            VerticalDivider(width: 1, thickness: 1, color: dividerColor),
            // Column 2: Free Plan Availability
            Expanded(
              flex: planFlex,
              child: PlanAvailabilityCell(
                availability: item.freeAvailability,
                isPremiumColumn: false,
              ),
            ),
            VerticalDivider(width: 1, thickness: 1, color: dividerColor),
            // Column 3: Premium Plan Availability
            Expanded(
              flex: planFlex,
              child: PlanAvailabilityCell(
                availability: item.premiumAvailability,
                isPremiumColumn: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Displays either a green check circle, a muted cross icon, or a text limit
/// inside a comparison table cell.
class PlanAvailabilityCell extends StatelessWidget {
  final FeatureAvailability availability;
  final bool isPremiumColumn;

  const PlanAvailabilityCell({
    super.key,
    required this.availability,
    this.isPremiumColumn = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      color: isPremiumColumn
          ? (isDark
                ? const Color(0xFF142118).withValues(alpha: 0.45)
                : const Color(0xFFFAFDF6))
          : Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      alignment: Alignment.center,
      child: _buildIndicator(isDark),
    );
  }

  Widget _buildIndicator(bool isDark) {
    if (availability.customLabel != null &&
        availability.customLabel!.isNotEmpty) {
      return Text(
        availability.customLabel!,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          color: isDark ? AppTheme.darkTextPrimary : const Color(0xFF334155),
        ),
      );
    }

    if (availability.isIncluded) {
      return Container(
        width: 18,
        height: 18,
        decoration: const BoxDecoration(
          color: Color(0xFF6BC127),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: const Icon(Icons.check_rounded, size: 12, color: Colors.white),
      );
    }

    return Icon(
      Icons.close_rounded,
      size: 17,
      color: isDark ? const Color(0xFF64748B) : const Color(0xFF64748B),
    );
  }
}
