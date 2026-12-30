import 'package:bizos/features/business/data/models/business_model.dart';
import 'package:bizos/features/finance/data/models/expense_model.dart';
import 'package:bizos/features/finance/data/models/income_model.dart';
import 'package:bizos/features/reports/domain/models/business_analytics_models.dart';
import 'package:bizos/features/task/data/models/task_model.dart';
import 'package:equatable/equatable.dart';

class BusinessPerformanceSummaryEntity extends Equatable {
  final BusinessModel business;
  final double revenue;
  final double expense;
  final double netProfit;
  final double profitMarginPct;
  final double revenueSharePct;
  final int transactionCount;
  final int totalTasks;
  final int completedTasks;

  const BusinessPerformanceSummaryEntity({
    required this.business,
    required this.revenue,
    required this.expense,
    required this.netProfit,
    required this.profitMarginPct,
    required this.revenueSharePct,
    required this.transactionCount,
    required this.totalTasks,
    required this.completedTasks,
  });

  bool get isProfitable => netProfit >= 0;

  @override
  List<Object?> get props => [
    business.id,
    business.name,
    revenue,
    expense,
    netProfit,
    profitMarginPct,
    revenueSharePct,
    transactionCount,
    totalTasks,
    completedTasks,
  ];
}

class WholeBusinessAnalyticsEntity extends Equatable {
  final List<BusinessModel> includedBusinesses;
  final BusinessAnalyticsData consolidatedAnalytics;
  final List<BusinessPerformanceSummaryEntity> businessSummaries;
  final List<IncomeModel> filteredIncomes;
  final List<ExpenseModel> filteredExpenses;
  final List<TaskModel> filteredTasks;
  final DateTime effectiveStartDate;
  final DateTime effectiveEndDate;
  final List<String> portfolioInsights;

  const WholeBusinessAnalyticsEntity({
    required this.includedBusinesses,
    required this.consolidatedAnalytics,
    required this.businessSummaries,
    required this.filteredIncomes,
    required this.filteredExpenses,
    required this.filteredTasks,
    required this.effectiveStartDate,
    required this.effectiveEndDate,
    required this.portfolioInsights,
  });

  bool get isMultiBusiness => includedBusinesses.length > 1;

  int get profitableBusinessesCount =>
      businessSummaries.where((b) => b.netProfit > 0).length;

  int get lossMakingBusinessesCount =>
      businessSummaries.where((b) => b.netProfit < 0).length;

  BusinessPerformanceSummaryEntity? get topRevenueBusiness {
    if (businessSummaries.isEmpty) return null;
    final sorted = List<BusinessPerformanceSummaryEntity>.from(
      businessSummaries,
    )..sort((a, b) => b.revenue.compareTo(a.revenue));
    return sorted.first.revenue > 0 ? sorted.first : null;
  }

  BusinessPerformanceSummaryEntity? get topProfitBusiness {
    if (businessSummaries.isEmpty) return null;
    final sorted = List<BusinessPerformanceSummaryEntity>.from(
      businessSummaries,
    )..sort((a, b) => b.netProfit.compareTo(a.netProfit));
    return sorted.first;
  }

  @override
  List<Object?> get props => [
    includedBusinesses,
    businessSummaries,
    effectiveStartDate,
    effectiveEndDate,
    portfolioInsights,
  ];
}
