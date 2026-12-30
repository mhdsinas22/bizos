import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/core/utils/pdf_generator.dart';
import 'package:bizos/core/widgets/empty_state.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_state.dart';
import 'package:bizos/features/business/data/models/business_model.dart';
import 'package:bizos/features/business/presentation/bloc/business_bloc.dart';
import 'package:bizos/features/business/presentation/bloc/business_state.dart';
import 'package:bizos/features/finance/presentation/widgets/date_filter_bottom_sheet.dart';
import 'package:bizos/features/reports/domain/entities/whole_business_analytics_entity.dart';
import 'package:bizos/features/reports/domain/repo/report_repository.dart';
import 'package:bizos/features/reports/domain/usecases/get_whole_business_analytics_usecase.dart';
import 'package:bizos/features/reports/presentation/bloc/whole_business_analytics_bloc.dart';
import 'package:bizos/features/reports/presentation/bloc/whole_business_analytics_event.dart';
import 'package:bizos/features/reports/presentation/bloc/whole_business_analytics_state.dart';
import 'package:bizos/features/reports/presentation/widgets/recent_reports_section.dart';
import 'package:bizos/features/reports/presentation/widgets/report_configuration_card.dart';
import 'package:bizos/features/reports/presentation/widgets/report_details_card.dart';
import 'package:bizos/features/reports/presentation/widgets/reports_hero.dart';
import 'package:bizos/features/reports/presentation/widgets/reports_locked_view.dart';
import 'package:bizos/features/reports/presentation/widgets/whole_business_breakdown_card.dart';
import 'package:bizos/features/reports/presentation/widgets/whole_business_filter_sheet.dart';
import 'package:bizos/features/reports/presentation/widgets/whole_business_insights_card.dart';
import 'package:bizos/features/reports/presentation/widgets/whole_business_kpi_section.dart';
import 'package:bizos/features/reports/presentation/widgets/whole_business_scope_banner.dart';
import 'package:bizos/features/reports/presentation/widgets/whole_business_trend_card.dart';
import 'package:bizos/features/subscription/domain/enities/subscription_access.dart';
import 'package:bizos/features/subscription/presentation/bloc/subscription_bloc.dart';
import 'package:bizos/features/subscription/presentation/pages/compare_features_page.dart';
import 'package:bizos/features/subscription/presentation/pages/subscription_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => ReportsScreenState();
}

class ReportsScreenState extends State<ReportsScreen> {
  Set<String> _selectedBusinessIds = {};
  bool _hasCustomBusinessSelection = false;
  String _lastAnalyticsSignature = '';

  String _reportType = 'Complete Business Analytics';
  bool _isExporting = false;
  DateFilterOption _activeFilterOption = DateFilterOption.allTime;
  DateTime? _startDate;
  DateTime? _endDate;
  String _filterLabel = 'All Time';

  final List<RecentReportLog> _recentReports = [];

  static const List<String> reportTypes = [
    'Complete Business Analytics',
    'Profit & Loss Statement',
    'Income Statement',
    'Expense Statement',
    'Task Management',
    'Staff Report',
  ];

  List<BusinessModel> _resolveSelectedBusinesses(
    List<BusinessModel> accessibleBusinesses,
  ) {
    if (accessibleBusinesses.isEmpty) return const [];
    if (!_hasCustomBusinessSelection) {
      return accessibleBusinesses;
    }
    final filtered = accessibleBusinesses
        .where((b) => _selectedBusinessIds.contains(b.id))
        .toList();
    return filtered.isNotEmpty ? filtered : accessibleBusinesses;
  }

  String _buildScopeLabel(
    List<BusinessModel> accessible,
    List<BusinessModel> selected,
  ) {
    if (selected.isEmpty) return 'Select Business';
    if (accessible.length > 1 && selected.length == accessible.length) {
      return 'Whole Business (All ${accessible.length} Businesses)';
    }
    if (selected.length == 1) {
      return selected.first.name;
    }
    return 'Selected Portfolio (${selected.length} of ${accessible.length} Businesses)';
  }

  BusinessModel _buildTargetReportBusiness(
    List<BusinessModel> accessible,
    List<BusinessModel> selected,
    String ownerId,
  ) {
    if (selected.length == 1) {
      return selected.first;
    }
    final isAll = selected.length == accessible.length;
    return BusinessModel(
      id: 'whole_business_portfolio',
      name: isAll
          ? 'Whole Business (${selected.length} Businesses)'
          : 'Portfolio (${selected.length} Businesses)',
      type: 'Consolidated Multi-Business Portfolio',
      phone: '',
      address: selected.map((b) => b.name).join(', '),
      notes: 'Consolidated Whole Business Report',
      ownerId: ownerId,
    );
  }

  void _ensureAnalyticsLoaded(
    BuildContext context,
    List<BusinessModel> selectedBusinesses,
  ) {
    if (selectedBusinesses.isEmpty) return;
    final idsKey = selectedBusinesses.map((b) => b.id).join(',');
    final sig =
        '$idsKey|${_startDate?.toIso8601String() ?? 'min'}|${_endDate?.toIso8601String() ?? 'max'}';
    if (sig == _lastAnalyticsSignature) return;
    _lastAnalyticsSignature = sig;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<WholeBusinessAnalyticsBloc>().add(
        LoadWholeBusinessAnalyticsEvent(
          businesses: selectedBusinesses,
          startDate: _startDate,
          endDate: _endDate,
        ),
      );
    });
  }

  void _triggerAnalyticsReload(
    BuildContext context,
    List<BusinessModel> selectedBusinesses,
  ) {
    if (selectedBusinesses.isEmpty) return;
    final idsKey = selectedBusinesses.map((b) => b.id).join(',');
    _lastAnalyticsSignature =
        '$idsKey|${_startDate?.toIso8601String() ?? 'min'}|${_endDate?.toIso8601String() ?? 'max'}';
    context.read<WholeBusinessAnalyticsBloc>().add(
      LoadWholeBusinessAnalyticsEvent(
        businesses: selectedBusinesses,
        startDate: _startDate,
        endDate: _endDate,
      ),
    );
  }

  void _openBusinessFilterSheet(
    BuildContext context,
    List<BusinessModel> accessibleBusinesses,
    List<BusinessModel> currentlySelected,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => WholeBusinessFilterSheet(
        allBusinesses: accessibleBusinesses,
        initialSelectedIds: currentlySelected.map((b) => b.id).toSet(),
        onApply: (chosen) {
          final isAll = chosen.length == accessibleBusinesses.length;
          setState(() {
            _hasCustomBusinessSelection = !isAll;
            _selectedBusinessIds = chosen.map((b) => b.id).toSet();
          });
          _triggerAnalyticsReload(context, chosen);
        },
      ),
    );
  }

  void _selectAllBusinesses(
    BuildContext context,
    List<BusinessModel> accessibleBusinesses,
  ) {
    setState(() {
      _hasCustomBusinessSelection = false;
      _selectedBusinessIds = accessibleBusinesses.map((b) => b.id).toSet();
    });
    _triggerAnalyticsReload(context, accessibleBusinesses);
  }

  Future<void> _openDateFilterSheet(
    BuildContext context,
    List<BusinessModel> selectedBusinesses,
  ) async {
    final result = await showModalBottomSheet<DateFilterResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DateFilterBottomSheet(
        initialOption: _activeFilterOption,
        initialStartDate: _startDate,
        initialEndDate: _endDate,
      ),
    );

    if (result != null && mounted && context.mounted) {
      setState(() {
        _activeFilterOption = result.selectedOption;
        _startDate = result.startDate;
        _endDate = result.endDate;
        _filterLabel = result.label;
      });
      _triggerAnalyticsReload(context, selectedBusinesses);
    }
  }

  Future<void> _handlePdfAction({
    required BuildContext blocContext,
    required bool isShare,
    required List<BusinessModel> accessibleBusinesses,
    required List<BusinessModel> selectedBusinesses,
  }) async {
    final subscription = blocContext
        .read<SubscriptionBloc>()
        .state
        .subscription;
    if (!SubscriptionAccess.canAccessReports(subscription)) {
      Navigator.push(
        blocContext,
        MaterialPageRoute(builder: (_) => const SubscriptionPage()),
      );
      return;
    }

    if (selectedBusinesses.isEmpty) return;
    setState(() => _isExporting = true);

    try {
      final authState = blocContext.read<AuthBloc>().state;
      final userName = authState is Authenticated
          ? authState.user.name
          : 'Business Owner';
      final ownerId = authState is Authenticated ? authState.user.id : '';
      final reportRepo = blocContext.read<ReportRepository>();

      final useCase = GetWholeBusinessAnalyticsUseCase(reportRepo);
      final wholeAnalytics = await useCase(
        businesses: selectedBusinesses,
        startDate: _startDate,
        endDate: _endDate,
      );

      final targetBusiness = _buildTargetReportBusiness(
        accessibleBusinesses,
        selectedBusinesses,
        ownerId,
      );

      final pdfBytes = await PdfGenerator.generateReport(
        business: targetBusiness,
        incomes: wholeAnalytics.filteredIncomes,
        expenses: wholeAnalytics.filteredExpenses,
        tasks: wholeAnalytics.filteredTasks,
        reportType: _reportType,
        ownerName: userName,
        startDate: wholeAnalytics.effectiveStartDate,
        endDate: wholeAnalytics.effectiveEndDate,
        filterLabel: _filterLabel,
        analyticsData: wholeAnalytics.consolidatedAnalytics,
        businessBreakdown: wholeAnalytics.businessSummaries,
      );

      final cleanScopeName = targetBusiness.name
          .replaceAll(RegExp(r'[^\w\s]+'), '')
          .trim()
          .replaceAll(RegExp(r'\s+'), '_');
      final filename =
          '${cleanScopeName}_${_reportType.replaceAll(' ', '_')}_Report.pdf';

      if (isShare) {
        await PdfGenerator.sharePdf(pdfBytes, filename);
      } else {
        await PdfGenerator.printPdf(pdfBytes, filename);
      }

      if (mounted) {
        final formattedType =
            _reportType.endsWith('Statement') ||
                _reportType.endsWith('Report') ||
                _reportType.endsWith('Analytics')
            ? _reportType
            : '$_reportType Statement';

        setState(() {
          _recentReports.removeWhere(
            (r) =>
                r.reportType == formattedType &&
                r.businessName == targetBusiness.name &&
                r.dateRange == _filterLabel,
          );

          _recentReports.insert(
            0,
            RecentReportLog(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              reportType: formattedType,
              businessName: targetBusiness.name,
              dateRange: _filterLabel,
              generatedAt: DateTime.now(),
            ),
          );
        });
      }
    } catch (e) {
      if (mounted && blocContext.mounted) {
        ScaffoldMessenger.of(blocContext).showSnackBar(
          SnackBar(
            content: Text('Error generating report: $e'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasAnalyticsBloc =
        context.findAncestorWidgetOfExactType<
          BlocProvider<WholeBusinessAnalyticsBloc>
        >() !=
        null;

    if (!hasAnalyticsBloc) {
      return BlocProvider<WholeBusinessAnalyticsBloc>(
        create: (ctx) => WholeBusinessAnalyticsBloc(
          getWholeBusinessAnalyticsUseCase: GetWholeBusinessAnalyticsUseCase(
            ctx.read<ReportRepository>(),
          ),
        ),
        child: Builder(builder: _buildScreenContent),
      );
    }

    return _buildScreenContent(context);
  }

  Widget _buildScreenContent(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    if (authState is! Authenticated) return const SizedBox.shrink();
    final user = authState.user;

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final nowStr = DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now());

    final subscription = context.watch<SubscriptionBloc>().state.subscription;
    final canAccessReports = SubscriptionAccess.canAccessReports(subscription);

    if (!canAccessReports) {
      return Scaffold(
        backgroundColor: isDark
            ? const Color(0xFF0B0F19)
            : const Color(0xFFF8FAFC),
        appBar: AppBar(title: const Text('Reports & Analytics')),
        body: ReportsLockedView(
          onUpgradePressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SubscriptionPage()),
            );
          },
          onComparePressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CompareFeaturesPage()),
            );
          },
        ),
      );
    }

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF0B0F19)
          : const Color(0xFFF8FAFC),
      body: BlocBuilder<BusinessBloc, BusinessState>(
        builder: (context, state) {
          List<BusinessModel> allBusinesses = [];
          if (state is BusinessLoaded) {
            allBusinesses = state.businesses;
          }

          if (allBusinesses.isEmpty) {
            return const EmptyState(
              icon: Icons.analytics_outlined,
              title: 'No Businesses Available',
              message:
                  'You must configure at least one business to generate reports.',
            );
          }

          final requiredPermission = _reportType.contains('Task')
              ? 'view_tasks'
              : 'view_accounts';
          final accessibleBusinesses = user.isOwner
              ? allBusinesses
              : allBusinesses
                    .where(
                      (b) => user.hasPermission(
                        requiredPermission,
                        businessId: b.id,
                      ),
                    )
                    .toList();

          if (accessibleBusinesses.isEmpty) {
            return const EmptyState(
              icon: Icons.lock_outline,
              title: 'Access Restricted',
              message:
                  'Your Staff account does not have access to this report.',
            );
          }

          final selectedBusinesses = _resolveSelectedBusinesses(
            accessibleBusinesses,
          );
          final scopeLabel = _buildScopeLabel(
            accessibleBusinesses,
            selectedBusinesses,
          );

          _ensureAnalyticsLoaded(context, selectedBusinesses);

          return RefreshIndicator(
            color: AppTheme.primaryColor,
            onRefresh: () async {
              _triggerAnalyticsReload(context, selectedBusinesses);
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: MediaQuery.sizeOf(context).width > 600
                    ? 24.0
                    : 16.0,
                vertical: 12.0,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 1. Reporting Console Hero Banner
                      const ReportsHero(),

                      const SizedBox(height: 14),

                      // 2. Whole Business Scope & Filter Banner
                      WholeBusinessScopeBanner(
                        allBusinesses: accessibleBusinesses,
                        selectedBusinesses: selectedBusinesses,
                        onSelectAllTap: () =>
                            _selectAllBusinesses(context, accessibleBusinesses),
                        onOpenFilterTap: () => _openBusinessFilterSheet(
                          context,
                          accessibleBusinesses,
                          selectedBusinesses,
                        ),
                        onRefreshTap: () =>
                            _triggerAnalyticsReload(context, selectedBusinesses),
                      ),

                      const SizedBox(height: 16),

                      // 3. Live Whole Business Analytics Dashboard
                      WholeBusinessAnalyticsSection(
                        onRetry: () =>
                            _triggerAnalyticsReload(context, selectedBusinesses),
                      ),

                      const SizedBox(height: 18),

                      // 4. Report Configuration Controls Card
                      ReportConfigurationCard(
                        businessScopeLabel: scopeLabel,
                        onBusinessScopeTap: () => _openBusinessFilterSheet(
                          context,
                          accessibleBusinesses,
                          selectedBusinesses,
                        ),
                        selectedReportType: _reportType,
                        reportTypes: reportTypes,
                        onReportTypeChanged: (type) {
                          setState(() {
                            _reportType = type;
                          });
                        },
                        dateRangeLabel: _filterLabel,
                        onDateRangeTap: () =>
                            _openDateFilterSheet(context, selectedBusinesses),
                      ),

                      const SizedBox(height: 16),

                      // 5. Report Details & PDF Export Card
                      ReportDetailsCard(
                        businessName: scopeLabel,
                        reportType:
                            _reportType.endsWith('Statement') ||
                                _reportType.endsWith('Report') ||
                                _reportType.endsWith('Analytics')
                            ? _reportType
                            : '$_reportType Statement',
                        dateRange: _filterLabel == 'All Time'
                            ? 'All Recorded Historical Transactions'
                            : _filterLabel,
                        generatedBy: user.name.isNotEmpty
                            ? user.name
                            : 'Business Owner',
                        generatedAt: nowStr,
                        fileFormat: 'PDF',
                        isExporting: _isExporting,
                        onExportAndPrint: () => _handlePdfAction(
                          blocContext: context,
                          isShare: false,
                          accessibleBusinesses: accessibleBusinesses,
                          selectedBusinesses: selectedBusinesses,
                        ),
                        onShareReport: () => _handlePdfAction(
                          blocContext: context,
                          isShare: true,
                          accessibleBusinesses: accessibleBusinesses,
                          selectedBusinesses: selectedBusinesses,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // 6. Recent Reports Section
                      RecentReportsSection(
                        recentReports: _recentReports,
                        onRePrint: (_) => _handlePdfAction(
                          blocContext: context,
                          isShare: false,
                          accessibleBusinesses: accessibleBusinesses,
                          selectedBusinesses: selectedBusinesses,
                        ),
                        onReShare: (_) => _handlePdfAction(
                          blocContext: context,
                          isShare: true,
                          accessibleBusinesses: accessibleBusinesses,
                          selectedBusinesses: selectedBusinesses,
                        ),
                      ),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class WholeBusinessAnalyticsSection extends StatelessWidget {
  final VoidCallback onRetry;

  const WholeBusinessAnalyticsSection({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocBuilder<WholeBusinessAnalyticsBloc, WholeBusinessAnalyticsState>(
      builder: (context, state) {
        WholeBusinessAnalyticsEntity? data;
        bool isRefreshing = false;

        if (state is WholeBusinessAnalyticsLoaded) {
          data = state.analytics;
        } else if (state is WholeBusinessAnalyticsLoading) {
          data = state.previousAnalytics;
          isRefreshing = true;
        }

        if (state is WholeBusinessAnalyticsError) {
          return Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF111728) : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppTheme.error.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: AppTheme.error,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Unable to load whole business analytics.',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                ),
                TextButton(onPressed: onRetry, child: const Text('Retry')),
              ],
            ),
          );
        }

        if (data == null) {
          return Container(
            padding: const EdgeInsets.symmetric(vertical: 28),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF111728) : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isDark
                    ? const Color(0xFF1E283D)
                    : const Color(0xFFE2E8F0),
              ),
            ),
            child: const Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isRefreshing)
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: LinearProgressIndicator(minHeight: 2.5),
              ),
            WholeBusinessKpiSection(analytics: data),
            const SizedBox(height: 16),
            WholeBusinessBreakdownCard(summaries: data.businessSummaries),
            const SizedBox(height: 16),
            WholeBusinessTrendCard(monthly: data.consolidatedAnalytics.monthly),
            const SizedBox(height: 16),
            WholeBusinessInsightsCard(
              insights: data.portfolioInsights,
              riskWarnings: data.consolidatedAnalytics.riskWarnings,
            ),
          ],
        );
      },
    );
  }
}
