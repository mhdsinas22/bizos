import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bizos/core/utils/app_logger.dart';
import 'package:bizos/core/utils/currency_formatter.dart';
import 'package:bizos/core/widgets/empty_state.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_state.dart';
import 'package:bizos/features/business/data/models/business_model.dart';
import 'package:bizos/features/business/presentation/bloc/business_bloc.dart';
import 'package:bizos/features/business/presentation/bloc/business_event.dart';
import 'package:bizos/features/business/presentation/bloc/business_state.dart';
import 'package:bizos/features/business/presentation/screen/business_reports_screen.dart';
import 'package:bizos/features/business_members/presentation/screens/business_members_screen.dart';
import 'package:bizos/features/business_members/presentation/screens/invite_member_screen.dart';
import 'package:bizos/features/business/presentation/tabs/expense_tab.dart';
import 'package:bizos/features/business/presentation/tabs/income_tab.dart';
import 'package:bizos/features/business/presentation/tabs/profit_loss_tab.dart';
import 'package:bizos/features/business/presentation/tabs/staff_tab.dart';
import 'package:bizos/features/business/presentation/tabs/to_do_tab.dart';
import 'package:bizos/features/business/presentation/widgets/business_form_sheet.dart';
import 'package:bizos/features/business/presentation/widgets/business_header.dart';
import 'package:bizos/features/business/presentation/widgets/business_module_grid.dart';
import 'package:bizos/features/business/presentation/widgets/business_overview_card.dart';
import 'package:bizos/features/customers/presentation/bloc/customer_bloc.dart';
import 'package:bizos/features/customers/presentation/screens/customer_list_screen.dart';
import 'package:bizos/features/finance/presentation/bloc/finace_state.dart';
import 'package:bizos/features/finance/presentation/bloc/finance_bloc.dart';
import 'package:bizos/features/finance/presentation/bloc/finance_event.dart';
import 'package:bizos/features/finance/presentation/screens/category_management_screen.dart';
import 'package:bizos/features/invoice_settings/presentation/screens/invoice_settings_screen.dart';
import 'package:bizos/features/invoices/presentation/bloc/invoice_bloc.dart';
import 'package:bizos/features/invoices/presentation/screens/invoice_list_screen.dart';
import 'package:bizos/features/money_management/presentation/bloc/business_money_management_bloc.dart';
import 'package:bizos/features/money_management/presentation/bloc/money_management_event.dart';
import 'package:bizos/features/money_management/presentation/pages/money_management_dashboard.dart';
import 'package:bizos/features/products_services/presentation/bloc/product_service_bloc.dart';
import 'package:bizos/features/products_services/presentation/screens/product_service_list_screen.dart';
import 'package:bizos/features/subscription/domain/enities/subscription_access.dart';
import 'package:bizos/features/subscription/presentation/bloc/subscription_bloc.dart';
import 'package:bizos/features/subscription/presentation/pages/subscription_page.dart';
import 'package:bizos/features/task/presentation/bloc/business_task_bloc.dart';
import 'package:bizos/features/task/presentation/bloc/business_task_event.dart';
import 'package:bizos/features/task/presentation/bloc/business_task_state.dart';

class BusinessDetailScreen extends StatefulWidget {
  final BusinessModel business;
  final String bussinessids;

  const BusinessDetailScreen({
    super.key,
    required this.business,
    required this.bussinessids,
  });

  @override
  State<BusinessDetailScreen> createState() => _BusinessDetailScreenState();
}

class _BusinessDetailScreenState extends State<BusinessDetailScreen> {
  late bool _showInDashboard;

  @override
  void initState() {
    super.initState();
    _showInDashboard = widget.business.showInDashboard;
    // Trigger initial load for all business modules using existing BLoCs
    final bizId = widget.business.id;
    context.read<BusinessTaskBloc>().add(FetchTasksEvent(bizId));
    context.read<FinanceBloc>().add(FetchFinanceDataEvent(bizId));
    context.read<BusinessMoneyManagementBloc>().add(
      WatchTransactionsEvent(businessId: bizId),
    );
    context.read<InvoiceBloc>().add(FetchInvoicesEvent(businessId: bizId));
    context.read<CustomerBloc>().add(FetchCustomersEvent(businessId: bizId));
    context.read<ProductServiceBloc>().add(
      FetchProductsServicesEvent(businessId: bizId),
    );
  }

  Future<void> _navigateTo(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    if (!mounted) return;
    final bizId = widget.business.id;
    context.read<FinanceBloc>().add(FetchFinanceDataEvent(bizId));
    context.read<InvoiceBloc>().add(FetchInvoicesEvent(businessId: bizId));
  }

  void _showEditBusinessSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BusinessFormSheet(
        business: widget.business.copyWith(showInDashboard: _showInDashboard),
        onSave: () {
          Navigator.pop(context);
        },
      ),
    );
  }

  void _toggleDashboardData(bool showInMainDashboard, String ownerAuthUserId) {
    if (_showInDashboard == showInMainDashboard) return;
    setState(() {
      _showInDashboard = showInMainDashboard;
    });

    final updatedBiz = widget.business.copyWith(
      showInDashboard: showInMainDashboard,
      ownerId: ownerAuthUserId,
    );
    context.read<BusinessBloc>().add(UpdateBusinessEvent(updatedBiz));

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          showInMainDashboard
              ? '${widget.business.name} data is now included in the Main Dashboard.'
              : '${widget.business.name} data is now hidden from the Main Dashboard.',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showBusinessSwitcherSheet() {
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      context.read<BusinessBloc>().add(
        FetchBusinessesEvent(authState.user.authUserId),
      );
    }

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Switch Active Business',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      icon: const Icon(Icons.close_rounded, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: BlocBuilder<BusinessBloc, BusinessState>(
                    builder: (context, bizState) {
                      if (bizState is BusinessLoading) {
                        return const Padding(
                          padding: EdgeInsets.all(24.0),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      final businesses = bizState is BusinessLoaded
                          ? bizState.businesses
                          : <BusinessModel>[widget.business];
                      final user = authState is Authenticated
                          ? authState.user
                          : null;

                      return ListView.separated(
                        shrinkWrap: true,
                        itemCount: businesses.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final biz = businesses[index];
                          final isCurrent = biz.id == widget.business.id;
                          final isOwnerOfBiz =
                              user != null &&
                              (user.isBusinessOwner(biz.id) ||
                                  biz.ownerId == user.id ||
                                  biz.ownerId == user.authUserId);
                          final isFull =
                              isOwnerOfBiz ||
                              (user?.hasFullAccessForBusiness(biz.id) ?? false);
                          final badgeText = isOwnerOfBiz
                              ? 'Owner'
                              : (isFull ? 'Full Access' : 'Custom Access');

                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            leading: CircleAvatar(
                              backgroundColor: isCurrent
                                  ? const Color(0xFF3B82F6)
                                  : Colors.grey.withValues(alpha: 0.18),
                              child: Text(
                                biz.name.isNotEmpty
                                    ? biz.name[0].toUpperCase()
                                    : 'B',
                                style: TextStyle(
                                  color: isCurrent ? Colors.white : null,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            title: Text(
                              biz.name,
                              style: TextStyle(
                                fontWeight: isCurrent
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              '${biz.type.isNotEmpty ? biz.type : 'Business'} • $badgeText',
                              style: const TextStyle(fontSize: 12),
                            ),
                            trailing: isCurrent
                                ? const Icon(
                                    Icons.check_circle_rounded,
                                    color: Color(0xFF10B981),
                                  )
                                : const Icon(Icons.chevron_right_rounded),
                            onTap: () {
                              Navigator.pop(sheetContext);
                              if (!isCurrent) {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => BusinessDetailScreen(
                                      business: biz,
                                      bussinessids: biz.id,
                                    ),
                                  ),
                                );
                              }
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    AppLogger.info(
      'Building business dashboard screen for business: ${widget.business.id}',
    );

    final authState = context.watch<AuthBloc>().state;
    if (authState is! Authenticated) return const SizedBox.shrink();
    final user = authState.user;

    final isThisBusinessOwner =
        user.isBusinessOwner(widget.business.id) ||
        widget.business.ownerId == user.id ||
        widget.business.ownerId == user.authUserId;
    final isAssigned =
        isThisBusinessOwner ||
        user.businessPermissions.containsKey(widget.business.id) ||
        user.businessRoles.containsKey(widget.business.id);
    if (!isAssigned) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.business.name)),
        body: const EmptyState(
          icon: Icons.lock_outline,
          title: 'Access Restricted',
          message: 'Your Staff account does not have access to this business.',
        ),
      );
    }

    final hasFinanceAccess =
        isThisBusinessOwner ||
        user.hasPermission('view_accounts', businessId: widget.business.id) ||
        user.hasPermission('view_income', businessId: widget.business.id) ||
        user.hasPermission('view_expenses', businessId: widget.business.id);
    final hasIncomeAccess =
        isThisBusinessOwner ||
        user.hasPermission('view_income', businessId: widget.business.id) ||
        user.hasPermission('view_accounts', businessId: widget.business.id);
    final hasExpenseAccess =
        isThisBusinessOwner ||
        user.hasPermission('view_expenses', businessId: widget.business.id) ||
        user.hasPermission('view_accounts', businessId: widget.business.id);
    final hasInvoiceAccess =
        isThisBusinessOwner ||
        user.hasPermission('view_invoices', businessId: widget.business.id) ||
        user.hasPermission('create_invoices', businessId: widget.business.id) ||
        hasFinanceAccess;
    final hasCustomerAccess =
        isThisBusinessOwner ||
        user.hasPermission('view_customers', businessId: widget.business.id) ||
        user.hasPermission('manage_customers', businessId: widget.business.id);
    final hasProductAccess =
        isThisBusinessOwner ||
        user.hasPermission('view_products', businessId: widget.business.id) ||
        user.hasPermission('manage_products', businessId: widget.business.id);
    final hasTaskAccess =
        isThisBusinessOwner ||
        user.hasPermission('view_tasks', businessId: widget.business.id);
    final hasReportAccess =
        isThisBusinessOwner ||
        user.hasPermission('view_reports', businessId: widget.business.id) ||
        hasFinanceAccess;
    final canManageTeam =
        isThisBusinessOwner ||
        user.canManageTeam(businessId: widget.business.id);
    final canEditBusiness =
        isThisBusinessOwner ||
        user.hasPermission('edit_business', businessId: widget.business.id) ||
        user.hasPermission(
          'edit_business_settings',
          businessId: widget.business.id,
        ) ||
        user.hasPermission(
          'manage_invoice_settings',
          businessId: widget.business.id,
        );
    final roleBadgeLabel = isThisBusinessOwner
        ? 'Owner'
        : (user.hasFullAccessForBusiness(widget.business.id)
              ? 'Full Access'
              : 'Custom Access');

    final subscription = context.watch<SubscriptionBloc>().state.subscription;
    final canAccessStaff = SubscriptionAccess.canAccessStaffManagement(
      subscription,
    );
    final canAccessOverview = SubscriptionAccess.canAccessBusinessOverview(
      subscription,
    );
    final canAccessReports = SubscriptionAccess.canAccessReports(subscription);

    // Watch states for real-time counts and metrics
    final financeState = context.watch<FinanceBloc>().state;
    final invoiceState = context.watch<InvoiceBloc>().state;
    final customerState = context.watch<CustomerBloc>().state;
    final productServiceState = context.watch<ProductServiceBloc>().state;
    final taskState = context.watch<BusinessTaskBloc>().state;

    // Financial Metrics
    double totalRevenue = 0.0;
    double totalExpenses = 0.0;
    int incomeCount = 0;
    int expenseCount = 0;
    if (hasFinanceAccess && financeState is FinanceLoaded) {
      incomeCount = financeState.incomeList.length;
      expenseCount = financeState.expenseList.length;
      totalRevenue = financeState.incomeList.fold(
        0.0,
        (sum, i) => sum + i.amount,
      );
      totalExpenses = financeState.expenseList.fold(
        0.0,
        (sum, e) => sum + e.amount,
      );
    }
    final double netProfit = totalRevenue - totalExpenses;

    // Invoices
    int totalInvoices = 0;
    double totalInvoiceAmount = 0.0;
    if (invoiceState is InvoiceLoaded) {
      totalInvoices = invoiceState.invoices.length;
      totalInvoiceAmount = invoiceState.invoices.fold(
        0.0,
        (sum, inv) => sum + inv.grandTotal,
      );
    }

    // Customers
    int totalCustomers = 0;
    if (customerState is CustomerLoaded) {
      totalCustomers = customerState.customers.length;
    }

    // Products & Services
    int totalProducts = 0;
    if (productServiceState is ProductServiceLoaded) {
      totalProducts = productServiceState.items.length;
    }

    // Tasks
    int pendingTasks = 0;
    int completedTasks = 0;
    if (taskState is BusinessTaskLoaded) {
      pendingTasks = taskState.tasks.where((t) => t.isPending).length;
      completedTasks = taskState.tasks.where((t) => t.isCompleted).length;
    }

    // Construct Module Items (8 primary modules matching reference UI)
    final List<BusinessModuleItemData> moduleItems = [
      // 1. Invoices
      BusinessModuleItemData(
        id: 'invoices',
        icon: Icons.description_rounded,
        accentColor: const Color(0xFF3B82F6),
        title: 'Invoices',
        description: 'Create and manage invoices',
        footerLeft: hasInvoiceAccess ? '$totalInvoices invoices' : 'Restricted',
        footerRight: hasInvoiceAccess
            ? CurrencyFormatter.format(totalInvoiceAmount)
            : '',
        footerRightColor: const Color(0xFF10B981),
        isEnabled: hasInvoiceAccess,
        onTap: () =>
            _navigateTo(InvoiceListScreen(businessId: widget.business.id)),
      ),

      // 2. Customers
      BusinessModuleItemData(
        id: 'customers',
        icon: Icons.people_alt_rounded,
        accentColor: const Color(0xFF10B981),
        title: 'Customers',
        description: 'Manage your customers',
        footerLeft: hasCustomerAccess
            ? '$totalCustomers customers'
            : 'Restricted',
        isEnabled: hasCustomerAccess,
        onTap: () =>
            _navigateTo(CustomerListScreen(businessId: widget.business.id)),
      ),

      // 3. Products & Services
      BusinessModuleItemData(
        id: 'products_services',
        icon: Icons.inventory_2_rounded,
        accentColor: const Color(0xFFF59E0B),
        title: 'Products & Services',
        description: 'Manage products and services',
        footerLeft: hasProductAccess ? '$totalProducts items' : 'Restricted',
        isEnabled: hasProductAccess,
        onTap: () => _navigateTo(
          ProductServiceListScreen(businessId: widget.business.id),
        ),
      ),

      // 4. ToDo Tasks
      BusinessModuleItemData(
        id: 'tasks',
        icon: Icons.event_note_rounded,
        accentColor: const Color(0xFFF43F5E),
        chevronColor: const Color(0xFFF43F5E),
        title: 'ToDo Tasks',
        description: 'Stay organized and productive',
        footerLeft: '$pendingTasks pending',
        footerRight: '$completedTasks completed',
        footerIsDivided: true,
        isEnabled: hasTaskAccess,
        onTap: () => _navigateTo(
          ToDoTab(
            businessId: widget.business.id,
            user: user,
            business: widget.business,
          ),
        ),
      ),

      // 5. Income
      BusinessModuleItemData(
        id: 'income',
        icon: Icons.arrow_downward_rounded,
        accentColor: const Color(0xFF10B981),
        title: 'Income',
        description: 'Track your income and receivables',
        footerLeft: hasIncomeAccess ? '$incomeCount records' : 'Restricted',
        footerRight: hasIncomeAccess
            ? CurrencyFormatter.format(totalRevenue)
            : '',
        footerRightColor: const Color(0xFF10B981),
        isEnabled: hasIncomeAccess,
        onTap: () =>
            _navigateTo(IncomeTab(businessId: widget.business.id, user: user)),
      ),

      // 6. Expenses
      BusinessModuleItemData(
        id: 'expenses',
        icon: Icons.arrow_upward_rounded,
        accentColor: const Color(0xFFEF4444),
        chevronColor: const Color(0xFFEF4444),
        title: 'Expenses',
        description: 'Track your expenses and payments',
        footerLeft: hasExpenseAccess ? '$expenseCount records' : 'Restricted',
        footerRight: hasExpenseAccess
            ? CurrencyFormatter.format(totalExpenses)
            : '',
        footerRightColor: const Color(0xFFEF4444),
        isEnabled: hasExpenseAccess,
        onTap: () =>
            _navigateTo(ExpenseTab(businessId: widget.business.id, user: user)),
      ),

      // 7. P&L Reports
      BusinessModuleItemData(
        id: 'p_and_l',
        icon: Icons.pie_chart_rounded,
        accentColor: const Color(0xFF8B5CF6),
        title: 'P&L Reports',
        description: 'View profit & loss reports and analytics',
        isEnabled: hasReportAccess,
        onTap: () {
          _navigateTo(
            ProfitAndLossTab(businessId: widget.business.id, user: user),
          );
        },
      ),

      // 8. Business Members & Staff Management
      BusinessModuleItemData(
        id: 'staff',
        icon: Icons.manage_accounts_rounded,
        accentColor: const Color(0xFF0EA5E9),
        title: canManageTeam ? 'Members & Staff' : 'My Access',
        description: canManageTeam
            ? 'Invite members & manage permissions'
            : 'View your role & permissions',
        isEnabled: canAccessStaff || !isThisBusinessOwner,
        onTap: () {
          if (isThisBusinessOwner && !canAccessStaff) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SubscriptionPage()),
            );
            return;
          }
          if (canManageTeam) {
            _navigateTo(
              BusinessMembersScreen(
                businessId: widget.business.id,
                businessName: widget.business.name,
              ),
            );
          } else {
            _navigateTo(
              StaffTab(
                user: user,
                businessId: widget.business.id,
                businessName: widget.business.name,
              ),
            );
          }
        },
      ),
    ];

    // Invoice Settings (Full Width Bottom Card matching reference image)
    final BusinessModuleItemData invoiceSettingsModule = BusinessModuleItemData(
      id: 'invoice_settings',
      icon: Icons.settings_outlined,
      accentColor: const Color(0xFF64748B),
      title: 'Invoice Settings',
      description: 'Branding, templates and customization',
      isEnabled: canEditBusiness,
      onTap: () =>
          _navigateTo(InvoiceSettingsScreen(businessId: widget.business.id)),
    );

    return Scaffold(
      backgroundColor: isDark(context)
          ? const Color(0xFF0B0F19)
          : const Color(0xFFF8FAFC),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1040),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: MediaQuery.of(context).size.width > 600
                      ? 24.0
                      : 16.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Business Header
                    BusinessHeader(
                      business: widget.business,
                      onBack: () => Navigator.pop(context),
                      roleBadgeLabel: roleBadgeLabel,
                      onSwitchBusinessTap: _showBusinessSwitcherSheet,
                      onSettingsTap: canEditBusiness
                          ? () => _navigateTo(
                              InvoiceSettingsScreen(
                                businessId: widget.business.id,
                              ),
                            )
                          : null,
                      menuItemsBuilder: (menuContext) => [
                        const PopupMenuItem<String>(
                          value: 'switch_business',
                          child: Row(
                            children: [
                              Icon(Icons.swap_horiz_rounded, size: 18),
                              SizedBox(width: 10),
                              Text('Switch Business'),
                            ],
                          ),
                        ),
                        if (canManageTeam) ...[
                          const PopupMenuItem<String>(
                            value: 'team_members',
                            child: Row(
                              children: [
                                Icon(Icons.group_outlined, size: 18),
                                SizedBox(width: 10),
                                Text('Business Members & Access'),
                              ],
                            ),
                          ),
                          const PopupMenuItem<String>(
                            value: 'invite_member',
                            child: Row(
                              children: [
                                Icon(Icons.person_add_alt_1_outlined, size: 18),
                                SizedBox(width: 10),
                                Text('Invite Member'),
                              ],
                            ),
                          ),
                        ],
                        if (hasFinanceAccess) ...[
                          const PopupMenuItem<String>(
                            value: 'money_mgmt',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.account_balance_wallet_outlined,
                                  size: 18,
                                ),
                                SizedBox(width: 10),
                                Text('Money Management'),
                              ],
                            ),
                          ),
                          const PopupMenuItem<String>(
                            value: 'categories',
                            child: Row(
                              children: [
                                Icon(Icons.category_outlined, size: 18),
                                SizedBox(width: 10),
                                Text('Manage Categories'),
                              ],
                            ),
                          ),
                        ],
                        if (hasReportAccess)
                          const PopupMenuItem<String>(
                            value: 'reports',
                            child: Row(
                              children: [
                                Icon(Icons.analytics_outlined, size: 18),
                                SizedBox(width: 10),
                                Text('Business Reports'),
                              ],
                            ),
                          ),
                        if (canEditBusiness)
                          const PopupMenuItem<String>(
                            value: 'edit_business',
                            child: Row(
                              children: [
                                Icon(Icons.edit_outlined, size: 18),
                                SizedBox(width: 10),
                                Text('Edit Business'),
                              ],
                            ),
                          ),
                      ],
                      onMenuItemSelected: (value) {
                        if (value == 'switch_business') {
                          _showBusinessSwitcherSheet();
                        } else if (value == 'team_members') {
                          _navigateTo(
                            BusinessMembersScreen(
                              businessId: widget.business.id,
                              businessName: widget.business.name,
                            ),
                          );
                        } else if (value == 'invite_member') {
                          _navigateTo(
                            InviteMemberScreen(
                              businessId: widget.business.id,
                              businessName: widget.business.name,
                            ),
                          );
                        } else if (value == 'money_mgmt') {
                          _navigateTo(
                            MoneyManagementDashboard(
                              businessId: widget.business.id,
                              showAppBar: true,
                            ),
                          );
                        } else if (value == 'categories') {
                          _navigateTo(
                            CategoryManagementScreen(
                              businessId: widget.business.id,
                              userId: user.id,
                            ),
                          );
                        } else if (value == 'reports') {
                          if (!canAccessReports) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SubscriptionPage(),
                              ),
                            );
                            return;
                          }
                          _navigateTo(
                            BusinessReportsScreen(business: widget.business),
                          );
                        } else if (value == 'edit_business') {
                          _showEditBusinessSheet();
                        }
                      },
                    ),

                    const SizedBox(height: 12),

                    // Main Dashboard Data (Yes / No) Toggle Card
                    if (canEditBusiness) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: isDark(context)
                              ? const Color(0xFF141B2D)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDark(context)
                                ? Colors.white.withValues(alpha: 0.08)
                                : Colors.black.withValues(alpha: 0.06),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(9),
                              decoration: BoxDecoration(
                                color:
                                    (_showInDashboard
                                            ? const Color(0xFF10B981)
                                            : const Color(0xFF64748B))
                                        .withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                _showInDashboard
                                    ? Icons.dashboard_rounded
                                    : Icons.visibility_off_outlined,
                                size: 20,
                                color: _showInDashboard
                                    ? const Color(0xFF10B981)
                                    : const Color(0xFF64748B),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Show in Main Dashboard',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _showInDashboard
                                        ? 'Yes — This business data is shown in Main Dashboard'
                                        : 'No — Main Dashboard excludes this business data',
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          fontSize: 11.5,
                                          color: isDark(context)
                                              ? Colors.white60
                                              : Colors.black54,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                color: isDark(context)
                                    ? Colors.white.withValues(alpha: 0.06)
                                    : Colors.black.withValues(alpha: 0.05),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _buildDashboardToggleOption(
                                    context: context,
                                    label: 'Yes',
                                    isSelected: _showInDashboard,
                                    activeColor: const Color(0xFF10B981),
                                    onTap: () => _toggleDashboardData(
                                      true,
                                      user.authUserId,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  _buildDashboardToggleOption(
                                    context: context,
                                    label: 'No',
                                    isSelected: !_showInDashboard,
                                    activeColor: const Color(0xFFEF4444),
                                    onTap: () => _toggleDashboardData(
                                      false,
                                      user.authUserId,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Overview Card
                    BusinessOverviewCard(
                      totalRevenue: totalRevenue,
                      totalExpenses: totalExpenses,
                      netProfit: netProfit,
                      totalInvoices: totalInvoices,
                      isLocked: !canAccessOverview,
                      onLockedTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SubscriptionPage(),
                          ),
                        );
                      },
                      onOverviewTap: () {
                        if (!canAccessOverview) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SubscriptionPage(),
                            ),
                          );
                          return;
                        }
                        if (user.isOwner) {
                          _navigateTo(
                            BusinessReportsScreen(business: widget.business),
                          );
                        } else if (hasFinanceAccess) {
                          _navigateTo(
                            ProfitAndLossTab(
                              businessId: widget.business.id,
                              user: user,
                            ),
                          );
                        }
                      },
                      onRevenueTap: hasFinanceAccess
                          ? () {
                              if (!canAccessOverview) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const SubscriptionPage(),
                                  ),
                                );
                                return;
                              }
                              _navigateTo(
                                IncomeTab(
                                  businessId: widget.business.id,
                                  user: user,
                                ),
                              );
                            }
                          : null,
                      onExpensesTap: hasFinanceAccess
                          ? () {
                              if (!canAccessOverview) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const SubscriptionPage(),
                                  ),
                                );
                                return;
                              }
                              _navigateTo(
                                ExpenseTab(
                                  businessId: widget.business.id,
                                  user: user,
                                ),
                              );
                            }
                          : null,
                      onProfitTap: hasFinanceAccess
                          ? () {
                              if (!canAccessOverview) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const SubscriptionPage(),
                                  ),
                                );
                                return;
                              }
                              _navigateTo(
                                ProfitAndLossTab(
                                  businessId: widget.business.id,
                                  user: user,
                                ),
                              );
                            }
                          : null,
                      onInvoicesTap: () => _navigateTo(
                        InvoiceListScreen(businessId: widget.business.id),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Module Grid
                    BusinessModuleGrid(
                      modules: moduleItems,
                      fullWidthModule: invoiceSettingsModule,
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  Widget _buildDashboardToggleOption({
    required BuildContext context,
    required String label,
    required bool isSelected,
    required Color activeColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: isSelected
                ? Colors.white
                : (isDark(context) ? Colors.white70 : Colors.black87),
          ),
        ),
      ),
    );
  }
}
