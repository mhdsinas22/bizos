import 'package:bizos/features/business/data/models/business_model.dart';
import 'package:bizos/features/finance/data/models/expense_model.dart';
import 'package:bizos/features/finance/data/models/income_model.dart';
import 'package:bizos/features/reports/domain/repo/report_repository.dart';
import 'package:bizos/features/reports/domain/usecases/get_whole_business_analytics_usecase.dart';
import 'package:bizos/features/reports/presentation/bloc/whole_business_analytics_bloc.dart';
import 'package:bizos/features/reports/presentation/bloc/whole_business_analytics_event.dart';
import 'package:bizos/features/reports/presentation/bloc/whole_business_analytics_state.dart';
import 'package:bizos/features/reports/presentation/widgets/whole_business_breakdown_card.dart';
import 'package:bizos/features/reports/presentation/widgets/whole_business_filter_sheet.dart';
import 'package:bizos/features/reports/presentation/widgets/whole_business_kpi_section.dart';
import 'package:bizos/features/reports/presentation/widgets/whole_business_scope_banner.dart';
import 'package:bizos/features/task/data/models/task_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class FakeReportRepository implements ReportRepository {
  final List<IncomeModel> incomes;
  final List<ExpenseModel> expenses;
  final List<TaskModel> tasks;

  const FakeReportRepository({
    required this.incomes,
    required this.expenses,
    this.tasks = const [],
  });

  @override
  Future<List<IncomeModel>> getIncomeReportData(
    String businessId, {
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return getMultiBusinessIncomeReportData(
      [businessId],
      startDate: startDate,
      endDate: endDate,
    );
  }

  @override
  Future<List<ExpenseModel>> getExpenseReportData(
    String businessId, {
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return getMultiBusinessExpenseReportData(
      [businessId],
      startDate: startDate,
      endDate: endDate,
    );
  }

  @override
  Future<List<TaskModel>> getTaskReportData(String businessId) {
    return getMultiBusinessTaskReportData([businessId]);
  }

  @override
  Future<List<IncomeModel>> getMultiBusinessIncomeReportData(
    List<String> businessIds, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    return incomes.where((i) {
      if (!businessIds.contains(i.businessId)) return false;
      if (startDate != null && i.date.isBefore(startDate)) return false;
      if (endDate != null && i.date.isAfter(endDate)) return false;
      return true;
    }).toList();
  }

  @override
  Future<List<ExpenseModel>> getMultiBusinessExpenseReportData(
    List<String> businessIds, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    return expenses.where((e) {
      if (!businessIds.contains(e.businessId)) return false;
      if (startDate != null && e.date.isBefore(startDate)) return false;
      if (endDate != null && e.date.isAfter(endDate)) return false;
      return true;
    }).toList();
  }

  @override
  Future<List<TaskModel>> getMultiBusinessTaskReportData(
    List<String> businessIds,
  ) async {
    return tasks.where((t) => businessIds.contains(t.businessId)).toList();
  }
}

void main() {
  final bizA = BusinessModel(
    id: 'biz-a',
    name: 'Alpha Retail',
    type: 'Retail',
    phone: '',
    address: '',
    notes: '',
    ownerId: 'owner-1',
  );
  final bizB = BusinessModel(
    id: 'biz-b',
    name: 'Beta Studio',
    type: 'Services',
    phone: '',
    address: '',
    notes: '',
    ownerId: 'owner-1',
  );

  final fakeRepo = FakeReportRepository(
    incomes: [
      IncomeModel(
        id: 'inc-1',
        businessId: 'biz-a',
        amount: 60000,
        category: 'Sales',
        description: 'Order 1',
        date: DateTime(2026, 10, 10),
      ),
      IncomeModel(
        id: 'inc-2',
        businessId: 'biz-b',
        amount: 40000,
        category: 'Consulting',
        description: 'Project 1',
        date: DateTime(2026, 10, 15),
      ),
    ],
    expenses: [
      ExpenseModel(
        id: 'exp-1',
        businessId: 'biz-a',
        amount: 20000,
        category: 'Inventory',
        description: 'Stock',
        date: DateTime(2026, 10, 11),
      ),
      ExpenseModel(
        id: 'exp-2',
        businessId: 'biz-b',
        amount: 10000,
        category: 'Rent',
        description: 'Office',
        date: DateTime(2026, 10, 12),
      ),
    ],
  );

  group('Whole Business Analytics Clean Architecture', () {
    test('aggregates totals and computes per-business shares accurately', () async {
      final useCase = GetWholeBusinessAnalyticsUseCase(fakeRepo);
      final result = await useCase(businesses: [bizA, bizB]);

      expect(result.consolidatedAnalytics.kpis.totalRevenue, 100000);
      expect(result.consolidatedAnalytics.kpis.totalExpense, 30000);
      expect(result.consolidatedAnalytics.kpis.netProfit, 70000);
      expect(result.consolidatedAnalytics.kpis.profitMarginPct, 70.0);

      expect(result.businessSummaries.length, 2);
      expect(result.businessSummaries.first.business.id, 'biz-a');
      expect(result.businessSummaries.first.revenueSharePct, 60.0);
      expect(result.businessSummaries.first.netProfit, 40000);

      expect(result.businessSummaries[1].business.id, 'biz-b');
      expect(result.businessSummaries[1].revenueSharePct, 40.0);
      expect(result.businessSummaries[1].netProfit, 30000);

      expect(result.profitableBusinessesCount, 2);
    });

    test('WholeBusinessAnalyticsBloc emits loaded state for selected subset', () async {
      final bloc = WholeBusinessAnalyticsBloc(
        getWholeBusinessAnalyticsUseCase: GetWholeBusinessAnalyticsUseCase(
          fakeRepo,
        ),
      );

      bloc.add(LoadWholeBusinessAnalyticsEvent(businesses: [bizB]));
      await expectLater(
        bloc.stream,
        emitsThrough(isA<WholeBusinessAnalyticsLoaded>()),
      );

      final loaded = (bloc.state as WholeBusinessAnalyticsLoaded).analytics;
      expect(loaded.consolidatedAnalytics.kpis.totalRevenue, 40000);
      expect(loaded.consolidatedAnalytics.kpis.totalExpense, 10000);
      expect(loaded.consolidatedAnalytics.kpis.netProfit, 30000);

      await bloc.close();
    });

    testWidgets('renders Whole Business KPIs, breakdown, and filter sheet', (
      tester,
    ) async {
      final useCase = GetWholeBusinessAnalyticsUseCase(fakeRepo);
      final analytics = await useCase(businesses: [bizA, bizB]);
      List<BusinessModel>? appliedSelection;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  WholeBusinessScopeBanner(
                    allBusinesses: [bizA, bizB],
                    selectedBusinesses: [bizA, bizB],
                    onSelectAllTap: () {},
                    onOpenFilterTap: () {},
                    onRefreshTap: () {},
                  ),
                  WholeBusinessKpiSection(analytics: analytics),
                  WholeBusinessBreakdownCard(
                    summaries: analytics.businessSummaries,
                  ),
                  WholeBusinessFilterSheet(
                    allBusinesses: [bizA, bizB],
                    initialSelectedIds: {'biz-a', 'biz-b'},
                    onApply: (chosen) => appliedSelection = chosen,
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('WHOLE BUSINESS'), findsOneWidget);
      expect(find.text('Alpha Retail'), findsWidgets);
      expect(find.text('Beta Studio'), findsWidgets);
      expect(find.text('Top Revenue'), findsOneWidget);

      final analyzeBtnFinder = find.text('Analyze Whole Business (2)');
      await tester.ensureVisible(analyzeBtnFinder);
      await tester.pumpAndSettle();
      await tester.tap(analyzeBtnFinder);
      expect(appliedSelection?.length, 2);
    });
  });
}
