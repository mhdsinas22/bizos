import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/features/subscription/domain/enities/subscription.dart';
import 'package:material_ui/material_ui.dart';

/// Cohesive segmented billing cycle selector (Monthly / Yearly) with
/// responsive "Save 17%" badge placement.
///
/// - On wider screens (>= 380px), displays the selector and savings badge
///   harmoniously on one row.
/// - On narrower screens (< 380px), keeps the two segments at full width
///   and places the savings badge cleanly below so segments are never cramped.
class BillingPeriodSelector extends StatelessWidget {
  final BillingCycle selectedCycle;
  final ValueChanged<BillingCycle> onCycleChanged;
  final String discountBadgeText;

  const BillingPeriodSelector({
    super.key,
    required this.selectedCycle,
    required this.onCycleChanged,
    this.discountBadgeText = 'Save 17%',
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMonthly = selectedCycle == BillingCycle.monthly;
    final isYearly = selectedCycle == BillingCycle.yearly;

    Widget buildSegmentedBar() {
      return Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkSurface : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark ? AppTheme.darkBorder : const Color(0xFFE2E8F0),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.03),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: BillingCycleOptionTab(
                title: 'Monthly',
                subtitle: 'Pay per month',
                isSelected: isMonthly,
                onTap: () => onCycleChanged(BillingCycle.monthly),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: BillingCycleOptionTab(
                title: 'Yearly',
                subtitle: 'Pay once a year',
                isSelected: isYearly,
                onTap: () => onCycleChanged(BillingCycle.yearly),
              ),
            ),
          ],
        ),
      );
    }

    Widget buildSavingsBadge() {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1A2E1D) : const Color(0xFFECF7DC),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark ? const Color(0xFF2B4A30) : const Color(0xFFD7EEBC),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.local_offer_outlined,
              size: 13,
              color: isDark
                  ? AppTheme.primaryLightColor
                  : const Color(0xFF478612),
            ),
            const SizedBox(width: 5),
            Text(
              discountBadgeText,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isDark
                    ? AppTheme.primaryLightColor
                    : const Color(0xFF478612),
              ),
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final hasBadge = discountBadgeText.isNotEmpty;
        final isWideEnoughForSingleRow = constraints.maxWidth >= 380;

        if (!hasBadge) {
          return buildSegmentedBar();
        }

        if (isWideEnoughForSingleRow) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: buildSegmentedBar()),
              const SizedBox(width: 10),
              buildSavingsBadge(),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            buildSegmentedBar(),
            const SizedBox(height: 8),
            Align(alignment: Alignment.centerRight, child: buildSavingsBadge()),
          ],
        );
      },
    );
  }
}

/// Individual selectable segment inside BillingPeriodSelector.
class BillingCycleOptionTab extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const BillingCycleOptionTab({
    super.key,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF63B81E) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF63B81E).withValues(alpha: 0.24),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : const [],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
                color: isSelected
                    ? Colors.white
                    : (isDark
                          ? AppTheme.darkTextPrimary
                          : const Color(0xFF0F172A)),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.92)
                    : (isDark
                          ? AppTheme.darkTextSecondary
                          : const Color(0xFF64748B)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
