import 'package:bizos/core/constants/app_images.dart';
import 'package:material_ui/material_ui.dart';
import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/core/utils/currency_formatter.dart';
import 'package:bizos/features/business/presentation/widgets/business_metric_item.dart';

class BusinessOverviewCard extends StatelessWidget {
  final double totalRevenue;
  final double totalExpenses;
  final double netProfit;
  final int totalInvoices;
  final VoidCallback? onOverviewTap;
  final VoidCallback? onRevenueTap;
  final VoidCallback? onExpensesTap;
  final VoidCallback? onProfitTap;
  final VoidCallback? onInvoicesTap;
  final bool isLocked;
  final VoidCallback? onLockedTap;

  const BusinessOverviewCard({
    super.key,
    required this.totalRevenue,
    required this.totalExpenses,
    required this.netProfit,
    required this.totalInvoices,
    this.onOverviewTap,
    this.onRevenueTap,
    this.onExpensesTap,
    this.onProfitTap,
    this.onInvoicesTap,
    this.isLocked = false,
    this.onLockedTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: isDark
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF13192B),
                  Color(0xFF182038),
                  Color(0xFF0F1523),
                ],
              )
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFF0FFE9),
                  Color(0xFFE5F8D9),
                  Color(0xFFF3FAF0),
                ],
              ),
        border: Border.all(
          color: isDark ? const Color(0xFF2E3856) : const Color(0xFFE2E8F0),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.25)
                : Colors.black.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          // Top Banner: Overview header with 3D illustration
          InkWell(
            onTap: isLocked ? (onLockedTap ?? onOverviewTap) : onOverviewTap,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 12, 12),
              child: Row(
                children: [
                  // Squircle Bar Chart Icon
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          AppTheme.primaryColor,
                          AppTheme.primaryDarkColor,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.bar_chart_rounded,
                        color: AppTheme.primaryOnColor,
                        size: 26,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Title & Subtitle
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                'Overview',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 17,
                                  color: theme.colorScheme.onSurface,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              isLocked
                                  ? Icons.lock_rounded
                                  : Icons.chevron_right_rounded,
                              size: 18,
                              color: isLocked
                                  ? const Color(0xFFE11D48)
                                  : (isDark
                                        ? const Color(0xFF94A3B8)
                                        : const Color(0xFF64748B)),
                            ),
                            if (isLocked) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? const Color(0xFF1E2F21)
                                      : const Color(0xFFEAF5DC),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: isDark
                                        ? const Color(0xFF2E4B32)
                                        : const Color(0xFFD8EEBE),
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  'PREMIUM',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    color: isDark
                                        ? AppTheme.primaryLightColor
                                        : const Color(0xFF4A8B14),
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Business summary and insights',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? const Color(0xFF94A3B8)
                                : const Color(0xFF64748B),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),

                  // 3D Storefront Illustration (Adaptive sizing)
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final screenWidth = MediaQuery.sizeOf(context).width;
                      final isCompact = screenWidth < 360;
                      final imgWidth = isCompact ? 60.0 : 80.0;
                      final imgHeight = isCompact ? 54.0 : 72.0;

                      return Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: Image.asset(
                          AppImages.store3Dimage,
                          height: imgHeight,
                          width: imgWidth,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) =>
                              SizedBox(
                                height: imgHeight,
                                width: imgWidth,
                                child: const Icon(
                                  Icons.storefront_rounded,
                                  size: 36,
                                  color: AppTheme.primaryColor,
                                ),
                              ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // Inner Metrics Container: 4 columns in 1 single row
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF0C101D).withValues(alpha: 0.75)
                          : Colors.white.withValues(alpha: 0.90),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isDark
                            ? const Color(0xFF26304D).withValues(alpha: 0.7)
                            : const Color(0xFFE5E7EB).withValues(alpha: 0.8),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        // 1. Total Revenue
                        Expanded(
                          child: BusinessMetricItem(
                            icon: Icons.attach_money_rounded,
                            iconColor: isDark
                                ? const Color(0xFF34D399)
                                : const Color(0xFF10B981),
                            iconBgColor: isDark
                                ? const Color(0xFF0D3322)
                                : const Color(0xFFE6F7ED),
                            label: 'Total Revenue',
                            value: CurrencyFormatter.format(totalRevenue),
                            trend: totalRevenue > 0 ? '+12%' : null,
                            isPositiveTrend: true,
                            trendColor: isDark
                                ? const Color(0xFF34D399)
                                : const Color(0xFF059669),
                            onTap: isLocked ? null : onRevenueTap,
                          ),
                        ),
                        _buildDivider(isDark),

                        // 2. Total Expenses
                        Expanded(
                          child: BusinessMetricItem(
                            icon: Icons.account_balance_wallet_rounded,
                            iconColor: isDark
                                ? const Color(0xFFF87171)
                                : const Color(0xFFEF4444),
                            iconBgColor: isDark
                                ? const Color(0xFF3B1818)
                                : const Color(0xFFFEE2E2),
                            label: 'Total Expenses',
                            value: CurrencyFormatter.format(totalExpenses),
                            trend: totalExpenses > 0 ? '+8%' : null,
                            isPositiveTrend:
                                true, // Upward arrow as in reference image
                            trendColor: isDark
                                ? const Color(0xFFF87171)
                                : const Color(0xFFEF4444),
                            onTap: isLocked ? null : onExpensesTap,
                          ),
                        ),
                        _buildDivider(isDark),

                        // 3. Net Profit
                        Expanded(
                          child: BusinessMetricItem(
                            icon: Icons.pie_chart_rounded,
                            iconColor: isDark
                                ? const Color(0xFFA78BFA)
                                : const Color(0xFF8B5CF6),
                            iconBgColor: isDark
                                ? const Color(0xFF281B45)
                                : const Color(0xFFEDE9FE),
                            label: 'Net Profit',
                            value: CurrencyFormatter.format(netProfit),
                            trend: netProfit >= 0 ? '+18%' : '-5%',
                            isPositiveTrend: netProfit >= 0,
                            trendColor: netProfit >= 0
                                ? (isDark
                                      ? const Color(0xFF34D399)
                                      : const Color(0xFF059669))
                                : (isDark
                                      ? const Color(0xFFF87171)
                                      : const Color(0xFFEF4444)),
                            onTap: isLocked ? null : onProfitTap,
                          ),
                        ),
                        _buildDivider(isDark),

                        // 4. Total Invoices
                        Expanded(
                          child: BusinessMetricItem(
                            icon: Icons.description_rounded,
                            iconColor: isDark
                                ? const Color(0xFF60A5FA)
                                : const Color(0xFF3B82F6),
                            iconBgColor: isDark
                                ? const Color(0xFF16274B)
                                : const Color(0xFFDBEAFE),
                            label: 'Total Invoices',
                            value: '$totalInvoices',
                            trend: totalInvoices > 0 ? '+2' : null,
                            isPositiveTrend:
                                false, // Downward arrow as in reference image
                            trendColor: isDark
                                ? const Color(0xFF60A5FA)
                                : const Color(0xFF2563EB),
                            onTap: isLocked ? null : onInvoicesTap,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Locked Paywall Overlay
                  if (isLocked)
                    Positioned.fill(
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: onLockedTap ?? onOverviewTap,
                          child: Container(
                            decoration: BoxDecoration(
                              color:
                                  (isDark
                                          ? const Color(0xFF0F172A)
                                          : Colors.white)
                                      .withValues(alpha: 0.88),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: isDark
                                    ? const Color(0xFF2E4B32)
                                    : const Color(0xFFD8EEBE),
                                width: 1,
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFF63B81E,
                                    ).withValues(alpha: 0.15),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.lock_rounded,
                                    size: 16,
                                    color: Color(0xFF5FB31D),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    'Upgrade to Premium to View Overview',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -0.2,
                                      color: isDark
                                          ? AppTheme.darkTextPrimary
                                          : const Color(0xFF0F172A),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 15,
                                  color: isDark
                                      ? AppTheme.primaryLightColor
                                      : const Color(0xFF63B81E),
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
          ),
        ],
      ),
    );
  }

  Widget _buildDivider(bool isDark) {
    return Container(
      width: 1,
      height: 44,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      color: isDark
          ? const Color(0xFF26304D).withValues(alpha: 0.6)
          : const Color(0xFFE5E7EB),
    );
  }
}
