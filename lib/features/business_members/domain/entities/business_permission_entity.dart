import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class BusinessPermissionItem extends Equatable {
  final String key;
  final String title;
  final String description;
  final String moduleKey;

  const BusinessPermissionItem({
    required this.key,
    required this.title,
    required this.description,
    required this.moduleKey,
  });

  @override
  List<Object?> get props => [key, title, description, moduleKey];
}

class BusinessPermissionGroup extends Equatable {
  final String moduleKey;
  final String title;
  final String subtitle;
  final IconData icon;
  final List<BusinessPermissionItem> permissions;

  const BusinessPermissionGroup({
    required this.moduleKey,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.permissions,
  });

  List<String> get permissionKeys => permissions.map((p) => p.key).toList();

  @override
  List<Object?> get props => [moduleKey, title, subtitle, permissions];
}

/// Complete, canonical permission catalog matching the real application modules
/// and PostgreSQL `public.get_all_business_permission_keys()` (31 permissions across 10 modules).
class BusinessPermissionCatalog {
  static const List<BusinessPermissionGroup> groups = [
    BusinessPermissionGroup(
      moduleKey: 'dashboard',
      title: 'Dashboard',
      subtitle: 'Business overview, KPI metrics, and performance summaries',
      icon: Icons.dashboard_rounded,
      permissions: [
        BusinessPermissionItem(
          key: 'view_dashboard',
          title: 'View Dashboard',
          description: 'Access the business dashboard and operational overview',
          moduleKey: 'dashboard',
        ),
      ],
    ),
    BusinessPermissionGroup(
      moduleKey: 'invoices',
      title: 'Invoices & Billing',
      subtitle: 'Create, send, edit, and record payments on customer invoices',
      icon: Icons.receipt_long_rounded,
      permissions: [
        BusinessPermissionItem(
          key: 'view_invoices',
          title: 'View Invoices',
          description: 'Browse and view customer invoices and payment status',
          moduleKey: 'invoices',
        ),
        BusinessPermissionItem(
          key: 'create_invoices',
          title: 'Create Invoices',
          description: 'Generate and send new invoices to customers',
          moduleKey: 'invoices',
        ),
        BusinessPermissionItem(
          key: 'edit_invoices',
          title: 'Edit Invoices',
          description: 'Modify existing draft or issued invoices',
          moduleKey: 'invoices',
        ),
        BusinessPermissionItem(
          key: 'delete_invoices',
          title: 'Delete Invoices',
          description: 'Remove or cancel invoices from the business',
          moduleKey: 'invoices',
        ),
        BusinessPermissionItem(
          key: 'manage_payments',
          title: 'Record Invoice Payments',
          description: 'Record partial or full payments against invoices',
          moduleKey: 'invoices',
        ),
        BusinessPermissionItem(
          key: 'manage_invoice_settings',
          title: 'Manage Invoice Settings',
          description: 'Configure invoice prefixes, branding, tax, and terms',
          moduleKey: 'invoices',
        ),
      ],
    ),
    BusinessPermissionGroup(
      moduleKey: 'customers',
      title: 'Customers',
      subtitle: 'Client directory, contact info, and receivable tracking',
      icon: Icons.people_alt_rounded,
      permissions: [
        BusinessPermissionItem(
          key: 'view_customers',
          title: 'View Customers',
          description: 'View the business customer list and profiles',
          moduleKey: 'customers',
        ),
        BusinessPermissionItem(
          key: 'create_customers',
          title: 'Create Customers',
          description: 'Add new customer profiles to the directory',
          moduleKey: 'customers',
        ),
        BusinessPermissionItem(
          key: 'edit_customers',
          title: 'Edit Customers',
          description: 'Update customer contact details and notes',
          moduleKey: 'customers',
        ),
        BusinessPermissionItem(
          key: 'delete_customers',
          title: 'Delete Customers',
          description: 'Remove customer records from the directory',
          moduleKey: 'customers',
        ),
        BusinessPermissionItem(
          key: 'manage_customers',
          title: 'Full Customer Management',
          description: 'Manage all customer operations and billing profiles',
          moduleKey: 'customers',
        ),
      ],
    ),
    BusinessPermissionGroup(
      moduleKey: 'products',
      title: 'Products & Services',
      subtitle: 'Catalog items, pricing, and service offerings',
      icon: Icons.inventory_2_rounded,
      permissions: [
        BusinessPermissionItem(
          key: 'view_products',
          title: 'View Products & Services',
          description: 'Browse catalog items and pricing',
          moduleKey: 'products',
        ),
        BusinessPermissionItem(
          key: 'create_products',
          title: 'Create Products & Services',
          description: 'Add new items or services to the catalog',
          moduleKey: 'products',
        ),
        BusinessPermissionItem(
          key: 'edit_products',
          title: 'Edit Products & Services',
          description: 'Update product names, pricing, and units',
          moduleKey: 'products',
        ),
        BusinessPermissionItem(
          key: 'delete_products',
          title: 'Delete Products & Services',
          description: 'Delete catalog items from the business',
          moduleKey: 'products',
        ),
        BusinessPermissionItem(
          key: 'manage_products',
          title: 'Full Catalog Management',
          description: 'Manage all product and service catalog operations',
          moduleKey: 'products',
        ),
      ],
    ),
    BusinessPermissionGroup(
      moduleKey: 'tasks',
      title: 'ToDo Tasks',
      subtitle: 'Daily operational tasks, assignments, and reminders',
      icon: Icons.check_circle_outline_rounded,
      permissions: [
        BusinessPermissionItem(
          key: 'view_tasks',
          title: 'View Tasks',
          description: 'View assigned and business-wide tasks',
          moduleKey: 'tasks',
        ),
        BusinessPermissionItem(
          key: 'add_tasks',
          title: 'Create Tasks',
          description: 'Add new operational tasks and checklists',
          moduleKey: 'tasks',
        ),
        BusinessPermissionItem(
          key: 'edit_tasks',
          title: 'Edit & Complete Tasks',
          description: 'Update task status, details, and due dates',
          moduleKey: 'tasks',
        ),
        BusinessPermissionItem(
          key: 'delete_tasks',
          title: 'Delete Tasks',
          description: 'Delete tasks from the business board',
          moduleKey: 'tasks',
        ),
      ],
    ),
    BusinessPermissionGroup(
      moduleKey: 'income',
      title: 'Income',
      subtitle: 'Revenue entries, receipts, and cash inflow tracking',
      icon: Icons.trending_up_rounded,
      permissions: [
        BusinessPermissionItem(
          key: 'view_income',
          title: 'View Income',
          description: 'View business income transactions and history',
          moduleKey: 'income',
        ),
        BusinessPermissionItem(
          key: 'create_income',
          title: 'Create Income',
          description: 'Record new income entries and receipts',
          moduleKey: 'income',
        ),
        BusinessPermissionItem(
          key: 'edit_income',
          title: 'Edit Income',
          description: 'Modify existing income records',
          moduleKey: 'income',
        ),
        BusinessPermissionItem(
          key: 'delete_income',
          title: 'Delete Income',
          description: 'Delete income transactions',
          moduleKey: 'income',
        ),
      ],
    ),
    BusinessPermissionGroup(
      moduleKey: 'expenses',
      title: 'Expenses',
      subtitle: 'Business spending, bills, and cost tracking',
      icon: Icons.trending_down_rounded,
      permissions: [
        BusinessPermissionItem(
          key: 'view_expenses',
          title: 'View Expenses',
          description: 'View business expense records and attachments',
          moduleKey: 'expenses',
        ),
        BusinessPermissionItem(
          key: 'create_expenses',
          title: 'Create Expenses',
          description: 'Log new business expenses and bills',
          moduleKey: 'expenses',
        ),
        BusinessPermissionItem(
          key: 'edit_expenses',
          title: 'Edit Expenses',
          description: 'Update existing expense entries',
          moduleKey: 'expenses',
        ),
        BusinessPermissionItem(
          key: 'delete_expenses',
          title: 'Delete Expenses',
          description: 'Delete expense transactions',
          moduleKey: 'expenses',
        ),
      ],
    ),
    BusinessPermissionGroup(
      moduleKey: 'money_management',
      title: 'Money Management & Categories',
      subtitle: 'Receivables, payables, financial accounts, and categories',
      icon: Icons.account_balance_wallet_rounded,
      permissions: [
        BusinessPermissionItem(
          key: 'view_accounts',
          title: 'View Financial Accounts',
          description: 'Access financial summaries, receivables, and payables',
          moduleKey: 'money_management',
        ),
        BusinessPermissionItem(
          key: 'manage_money_transactions',
          title: 'Manage Money to Receive / Give',
          description: 'Create and settle receivable and payable entries',
          moduleKey: 'money_management',
        ),
        BusinessPermissionItem(
          key: 'manage_categories',
          title: 'Manage Income & Expense Categories',
          description: 'Create, edit, and delete financial categories',
          moduleKey: 'money_management',
        ),
      ],
    ),
    BusinessPermissionGroup(
      moduleKey: 'reports',
      title: 'Reports & Analytics',
      subtitle: 'Profit/loss analysis and downloadable financial statements',
      icon: Icons.bar_chart_rounded,
      permissions: [
        BusinessPermissionItem(
          key: 'view_reports',
          title: 'View Reports',
          description: 'View financial charts and profit/loss reports',
          moduleKey: 'reports',
        ),
        BusinessPermissionItem(
          key: 'export_reports',
          title: 'Export Reports (PDF / CSV)',
          description: 'Generate and export business report documents',
          moduleKey: 'reports',
        ),
      ],
    ),
    BusinessPermissionGroup(
      moduleKey: 'team_settings',
      title: 'Team & Business Settings',
      subtitle: 'Staff accounts, member invitations, permissions, and settings',
      icon: Icons.admin_panel_settings_rounded,
      permissions: [
        BusinessPermissionItem(
          key: 'view_staff',
          title: 'View Team & Staff',
          description: 'View business members and staff roster',
          moduleKey: 'team_settings',
        ),
        BusinessPermissionItem(
          key: 'add_staff',
          title: 'Add Staff',
          description: 'Create new staff accounts for the business',
          moduleKey: 'team_settings',
        ),
        BusinessPermissionItem(
          key: 'edit_staff',
          title: 'Edit Staff',
          description: 'Update staff profile information',
          moduleKey: 'team_settings',
        ),
        BusinessPermissionItem(
          key: 'remove_staff',
          title: 'Remove Team Members',
          description: 'Revoke member or staff access to this business',
          moduleKey: 'team_settings',
        ),
        BusinessPermissionItem(
          key: 'manage_staff_permissions',
          title: 'Manage Member Permissions',
          description: 'Configure Full Access or Custom Access permissions',
          moduleKey: 'team_settings',
        ),
        BusinessPermissionItem(
          key: 'invite_business_members',
          title: 'Invite Business Members',
          description: 'Search users and send or cancel business invitations',
          moduleKey: 'team_settings',
        ),
        BusinessPermissionItem(
          key: 'view_business_settings',
          title: 'View Business Settings',
          description: 'View business profile and configuration',
          moduleKey: 'team_settings',
        ),
        BusinessPermissionItem(
          key: 'edit_business_settings',
          title: 'Edit Business Settings',
          description: 'Modify business name, type, contact info, and settings',
          moduleKey: 'team_settings',
        ),
      ],
    ),
  ];

  static List<String> get allPermissionKeys => groups
      .expand((group) => group.permissions.map((perm) => perm.key))
      .toList(growable: false);

  static int get totalPermissionsCount => allPermissionKeys.length;

  static BusinessPermissionItem? findByKey(String key) {
    for (final group in groups) {
      for (final perm in group.permissions) {
        if (perm.key == key) return perm;
      }
    }
    return null;
  }

  static String formatPermissionLabel(String key) {
    final item = findByKey(key);
    if (item != null) return item.title;
    return key
        .split('_')
        .map(
          (w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}',
        )
        .join(' ');
  }
}
