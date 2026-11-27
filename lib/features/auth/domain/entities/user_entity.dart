class UserEntity {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String role;
  final String userid;
  final String ownerId;
  final String authUserId;
  final List<String> customPermissions;
  final Map<String, List<String>> businessPermissions;
  final Map<String, String> businessRoles;
  final Map<String, String> businessAccessLevels;
  final String currencyCode;
  final String? avatarUrl;

  UserEntity({
    this.id = '',
    this.name = '',
    this.email = '',
    this.phone = '',
    this.role = '',
    this.userid = '',
    this.ownerId = '',
    this.authUserId = '',
    this.customPermissions = const [],
    this.businessPermissions = const {},
    this.businessRoles = const {},
    this.businessAccessLevels = const {},
    this.currencyCode = 'INR',
    this.avatarUrl,
  });

  String get userId => userid;

  bool get isOwner => role.toLowerCase() == 'owner';
  bool get isStaff => role.toLowerCase() == 'staff';
  bool get isAdmin => role.toLowerCase() == 'admin';

  bool isBusinessOwner(String? businessId) {
    if (businessId != null && businessId.trim().isNotEmpty) {
      final bizRole = businessRoles[businessId]?.toLowerCase();
      if (bizRole != null) {
        return bizRole == 'owner';
      }
      if (businessPermissions.containsKey(businessId)) {
        return false;
      }
    }
    return isOwner;
  }

  bool hasFullAccessForBusiness(String? businessId) {
    if (businessId == null || businessId.trim().isEmpty) return isOwner;
    if (isBusinessOwner(businessId)) return true;
    final level = businessAccessLevels[businessId]?.toLowerCase();
    if (level == 'full_access') return true;
    final perms = businessPermissions[businessId];
    return perms != null && perms.contains('all');
  }

  List<String> get permissions {
    if (isOwner) {
      return const ['view_tasks', 'add_tasks', 'view_accounts'];
    }
    return customPermissions;
  }

  bool hasPermission(String permission, {String? businessId}) {
    if (businessId != null && businessId.trim().isNotEmpty) {
      if (isBusinessOwner(businessId)) return true;
      if (businessAccessLevels[businessId]?.toLowerCase() == 'full_access') {
        return true;
      }
      final perms = businessPermissions[businessId];
      if (perms != null) {
        return _matchesPermission(perms, permission);
      }
      // Legacy fallback: if user is global owner and businessRoles hasn't explicitly marked them non-owner
      if (isOwner && !businessRoles.containsKey(businessId)) {
        return true;
      }
      return false;
    }
    if (isOwner) return true;
    return _matchesPermission(customPermissions, permission);
  }

  static bool _matchesPermission(List<String> perms, String requested) {
    if (perms.contains(requested) ||
        perms.contains('all') ||
        perms.contains('full_access')) {
      return true;
    }
    switch (requested) {
      case 'view_dashboard':
        return perms.isNotEmpty;
      case 'view_income':
      case 'view_expenses':
      case 'view_reports':
      case 'view_invoices':
        return perms.contains('view_accounts');
      case 'view_customers':
      case 'create_customers':
      case 'edit_customers':
      case 'delete_customers':
        return perms.contains('manage_customers') ||
            perms.contains('view_accounts');
      case 'manage_customers':
        return perms.contains('view_customers') ||
            perms.contains('create_customers') ||
            perms.contains('edit_customers') ||
            perms.contains('view_accounts');
      case 'view_products':
      case 'create_products':
      case 'edit_products':
      case 'delete_products':
        return perms.contains('manage_products') ||
            perms.contains('view_accounts');
      case 'manage_products':
        return perms.contains('view_products') ||
            perms.contains('create_products') ||
            perms.contains('edit_products') ||
            perms.contains('view_accounts');
      case 'edit_tasks':
        return perms.contains('add_tasks');
      case 'edit_business':
        return perms.contains('edit_business_settings');
      default:
        return false;
    }
  }

  bool canViewInvoices({String? businessId}) =>
      hasPermission('view_invoices', businessId: businessId) ||
      hasPermission('view_accounts', businessId: businessId);

  bool canCreateInvoices({String? businessId}) =>
      hasPermission('create_invoices', businessId: businessId) ||
      hasPermission('view_accounts', businessId: businessId);

  bool canEditInvoices({String? businessId}) =>
      hasPermission('edit_invoices', businessId: businessId) ||
      hasPermission('view_accounts', businessId: businessId);

  bool canDeleteInvoices({String? businessId}) =>
      isBusinessOwner(businessId) ||
      hasPermission('delete_invoices', businessId: businessId);

  bool canManageCustomers({String? businessId}) =>
      hasPermission('manage_customers', businessId: businessId) ||
      hasPermission('view_customers', businessId: businessId) ||
      hasPermission('view_accounts', businessId: businessId);

  bool canManageProducts({String? businessId}) =>
      hasPermission('manage_products', businessId: businessId) ||
      hasPermission('view_products', businessId: businessId) ||
      hasPermission('view_accounts', businessId: businessId);

  bool canManagePayments({String? businessId}) =>
      hasPermission('manage_payments', businessId: businessId) ||
      hasPermission('view_accounts', businessId: businessId);

  bool canManageInvoiceSettings({String? businessId}) =>
      isBusinessOwner(businessId) ||
      hasPermission('manage_invoice_settings', businessId: businessId) ||
      hasPermission('edit_business_settings', businessId: businessId);

  bool canManageTeam({String? businessId}) =>
      isBusinessOwner(businessId) ||
      hasPermission('view_staff', businessId: businessId) ||
      hasPermission('invite_business_members', businessId: businessId) ||
      hasPermission('manage_staff_permissions', businessId: businessId);
}
