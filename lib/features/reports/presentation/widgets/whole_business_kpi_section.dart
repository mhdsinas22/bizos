import 'package:bizos/core/utils/currency_formatter.dart';
import 'package:bizos/features/reports/domain/entities/whole_business_analytics_entity.dart';
import 'package:material_ui/material_ui.dart';

class WholeBusinessKpiSection extends StatelessWidget {
  final WholeBusinessAnalyticsEntity analytics;

  const WholeBusinessKpiSection({super.key, required this.analytics});

  @override
  Widget build(BuildContext context) {
    final kpis = analytics.consolidatedAnalytics.kpis;
    final comp = analytics.consolidatedAnalytics.comparison;
    final health = analytics.consolidatedAnalytics.healthScore;
    final totalBiz = analytics.includedBusinesses.length;
    final profitableBiz = analytics.profitableBusinessesCount;

    final revGrowthText = comp.revenueGrowthPct == 0
        ? '${kpis.totalTransactions} transactions'
        : '${comp.revenueGrowthPct > 0 ? '+' : ''}${comp.revenueGrowthPct.toStringAsFixed(1)}% vs prev';

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: WholeBusinessKpiTile(
                title: 'Total Revenue',
                value: CurrencyFormatter.format(kpis.totalRevenue),
                subtitle: revGrowthText,
                icon: Icons.trending_up_rounded,
                accentColor: const Color(0xFF16A34A),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: WholeBusinessKpiTile(
                title: 'Total Expenses',
                value: CurrencyFormatter.format(kpis.totalExpense),
                subtitle:
                    analytics
                        .consolidatedAnalytics
                        .categories
                        .topExpenseCategories
                        .isNotEmpty
                    ? 'Top: ${analytics.consolidatedAnalytics.categories.highestExpenseCategory}'
                    : 'Operational outflow',
                icon: Icons.trending_down_rounded,
                accentColor: const Color(0xFFEF4444),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: WholeBusinessKpiTile(
                title: 'Total Net Profit',
                value: CurrencyFormatter.format(kpis.netProfit),
                subtitle:
                    '${kpis.profitMarginPct.toStringAsFixed(1)}% net margin',
                icon: Icons.account_balance_wallet_rounded,
                accentColor: kpis.netProfit >= 0
                    ? const Color(0xFF56A618)
                    : const Color(0xFFEF4444),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: WholeBusinessKpiTile(
                title: 'Portfolio Health',
                value: '${health.score} / 100',
                subtitle: totalBiz > 1
                    ? '$profitableBiz of $totalBiz profitable · ${health.status}'
                    : health.status,
                icon: Icons.insights_rounded,
                accentColor: const Color(0xFF0284C7),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class WholeBusinessKpiTile extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color accentColor;

  const WholeBusinessKpiTile({
    super.key,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF111728) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? const Color(0xFF1E283D) : const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.20 : 0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 17, color: accentColor),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? const Color(0xFF94A3B8)
                        : const Color(0xFF64748B),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 17.5,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: accentColor,
            ),
          ),
        ],
      ),
    );
  }
}
