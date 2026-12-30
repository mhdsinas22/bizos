import 'package:bizos/features/business/data/models/business_model.dart';
import 'package:bizos/features/finance/data/models/expense_model.dart';
import 'package:bizos/features/finance/data/models/income_model.dart';
import 'package:bizos/features/reports/domain/entities/whole_business_analytics_entity.dart';
import 'package:bizos/features/reports/domain/repo/report_repository.dart';
import 'package:bizos/features/reports/domain/services/business_analytics_engine.dart';
import 'package:bizos/features/task/data/models/task_model.dart';

class GetWholeBusinessAnalyticsUseCase {
  final ReportRepository reportRepository;

  const GetWholeBusinessAnalyticsUseCase(this.reportRepository);

  Future<WholeBusinessAnalyticsEntity> call({
    required List<BusinessModel> businesses,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final ids = businesses
        .map((b) => b.id.trim())
        .where((id) => id.isNotEmpty)
        .toList();

    if (ids.isEmpty) {
      final now = DateTime.now();
      final emptyStart = startDate ?? DateTime(now.year, 1, 1);
      final emptyEnd = endDate ?? now;
      final emptyAnalytics = await BusinessAnalyticsEngine.compute(
        incomes: const [],
        expenses: const [],
        tasks: const [],
        startDate: emptyStart,
        endDate: emptyEnd,
        allIncomes: const [],
        allExpenses: const [],
      );
      return WholeBusinessAnalyticsEntity(
        includedBusinesses: businesses,
        consolidatedAnalytics: emptyAnalytics,
        businessSummaries: const [],
        filteredIncomes: const [],
        filteredExpenses: const [],
        filteredTasks: const [],
        effectiveStartDate: emptyStart,
        effectiveEndDate: emptyEnd,
        portfolioInsights: const ['Select at least one business to analyze.'],
      );
    }

    final results = await Future.wait<dynamic>([
      reportRepository.getMultiBusinessIncomeReportData(
        ids,
        startDate: startDate,
        endDate: endDate,
      ),
      reportRepository.getMultiBusinessExpenseReportData(
        ids,
        startDate: startDate,
        endDate: endDate,
      ),
      reportRepository.getMultiBusinessTaskReportData(ids),
      reportRepository.getMultiBusinessIncomeReportData(ids),
      reportRepository.getMultiBusinessExpenseReportData(ids),
    ]);

    final incomes = results[0] as List<IncomeModel>;
    final expenses = results[1] as List<ExpenseModel>;
    final allTasks = results[2] as List<TaskModel>;
    final allIncomes = results[3] as List<IncomeModel>;
    final allExpenses = results[4] as List<ExpenseModel>;

    final filteredTasks = allTasks.where((t) {
      if (startDate != null && t.dueDate.isBefore(startDate)) return false;
      if (endDate != null && t.dueDate.isAfter(endDate)) return false;
      return true;
    }).toList();

    final now = DateTime.now();
    final effectiveStart =
        startDate ??
        (incomes.isNotEmpty || expenses.isNotEmpty
            ? (incomes
                  .map((i) => i.date)
                  .followedBy(expenses.map((e) => e.date))
                  .reduce((a, b) => a.isBefore(b) ? a : b))
            : DateTime(now.year, 1, 1));
    final effectiveEnd = endDate ?? now;

    final consolidated = await BusinessAnalyticsEngine.compute(
      incomes: incomes,
      expenses: expenses,
      tasks: filteredTasks,
      startDate: effectiveStart,
      endDate: effectiveEnd,
      allIncomes: allIncomes,
      allExpenses: allExpenses,
    );

    final totalPortfolioRevenue = consolidated.kpis.totalRevenue;

    // Group per business
    final Map<String, List<IncomeModel>> incomeByBiz = {};
    final Map<String, List<ExpenseModel>> expenseByBiz = {};
    final Map<String, List<TaskModel>> tasksByBiz = {};

    for (final inc in incomes) {
      incomeByBiz.putIfAbsent(inc.businessId, () => []).add(inc);
    }
    for (final exp in expenses) {
      expenseByBiz.putIfAbsent(exp.businessId, () => []).add(exp);
    }
    for (final task in filteredTasks) {
      tasksByBiz.putIfAbsent(task.businessId, () => []).add(task);
    }

    final summaries =
        businesses.map((biz) {
          final bIncomes = incomeByBiz[biz.id] ?? const [];
          final bExpenses = expenseByBiz[biz.id] ?? const [];
          final bTasks = tasksByBiz[biz.id] ?? const [];

          final rev = bIncomes.fold<double>(0.0, (sum, i) => sum + i.amount);
          final exp = bExpenses.fold<double>(0.0, (sum, e) => sum + e.amount);
          final net = rev - exp;
          final margin = rev > 0 ? (net / rev) * 100.0 : 0.0;
          final share = totalPortfolioRevenue > 0
              ? (rev / totalPortfolioRevenue) * 100.0
              : 0.0;

          return BusinessPerformanceSummaryEntity(
            business: biz,
            revenue: rev,
            expense: exp,
            netProfit: net,
            profitMarginPct: margin,
            revenueSharePct: share,
            transactionCount: bIncomes.length + bExpenses.length,
            totalTasks: bTasks.length,
            completedTasks: bTasks.where((t) => t.isCompleted).length,
          );
        }).toList()..sort((a, b) {
          final revCmp = b.revenue.compareTo(a.revenue);
          if (revCmp != 0) return revCmp;
          return b.netProfit.compareTo(a.netProfit);
        });

    // Build whole-business executive insights
    final List<String> portfolioInsights = [];
    if (businesses.length > 1) {
      final profitableCount = summaries.where((s) => s.netProfit > 0).length;
      portfolioInsights.add(
        '$profitableCount of ${summaries.length} businesses generated positive net profit in this period.',
      );

      if (summaries.isNotEmpty && summaries.first.revenue > 0) {
        final leader = summaries.first;
        portfolioInsights.add(
          '${leader.business.name} leads revenue contribution at ${leader.revenueSharePct.toStringAsFixed(1)}% of total portfolio income.',
        );
      }

      final sortedByProfit = List<BusinessPerformanceSummaryEntity>.from(
        summaries,
      )..sort((a, b) => b.netProfit.compareTo(a.netProfit));
      if (sortedByProfit.isNotEmpty && sortedByProfit.first.netProfit > 0) {
        final bestProfit = sortedByProfit.first;
        portfolioInsights.add(
          '${bestProfit.business.name} is the most profitable business (${bestProfit.profitMarginPct.toStringAsFixed(1)}% net margin).',
        );
      }

      final lossBiz = summaries.where((s) => s.netProfit < 0).toList();
      if (lossBiz.isNotEmpty) {
        final names = lossBiz.take(2).map((s) => s.business.name).join(', ');
        portfolioInsights.add(
          'Attention needed: $names recorded higher expenses than revenue in this period.',
        );
      }
    }

    for (final insight in consolidated.insights.take(3)) {
      if (!portfolioInsights.contains(insight)) {
        portfolioInsights.add(insight);
      }
    }

    return WholeBusinessAnalyticsEntity(
      includedBusinesses: businesses,
      consolidatedAnalytics: consolidated,
      businessSummaries: summaries,
      filteredIncomes: incomes,
      filteredExpenses: expenses,
      filteredTasks: filteredTasks,
      effectiveStartDate: effectiveStart,
      effectiveEndDate: effectiveEnd,
      portfolioInsights: portfolioInsights,
    );
  }
}
