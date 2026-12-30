import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/core/widgets/glass_card.dart';
import 'package:bizos/features/auth/data/models/user_model.dart';
import 'package:bizos/features/business_members/domain/entities/business_permission_entity.dart';
import 'package:bizos/features/business_members/presentation/screens/business_members_screen.dart';
import 'package:bizos/features/staff/presentation/screens/staff_list_view.dart';
import 'package:material_ui/material_ui.dart';

class StaffTab extends StatelessWidget {
  final UserModel user;
  final String? businessId;
  final String? businessName;
  final bool showAppBar;

  const StaffTab({
    super.key,
    required this.user,
    this.businessId,
    this.businessName,
    this.showAppBar = true,
  });

  @override
  Widget build(BuildContext context) {
    final canManageThisBusinessTeam = businessId != null
        ? (user.isBusinessOwner(businessId) ||
              user.canManageTeam(businessId: businessId))
        : user.isOwner;

    if (canManageThisBusinessTeam) {
      if (businessId != null) {
        return BusinessMembersScreen(
          businessId: businessId!,
          businessName: businessName ?? 'Business Team',
          showAppBar: showAppBar,
        );
      }
      return StaffListView(businessId: businessId, showAppBar: showAppBar);
    }

    final isFullAccess = user.hasFullAccessForBusiness(businessId);
    final roleInBusiness = businessId != null
        ? (user.businessRoles[businessId!] ?? user.role)
        : user.role;

    // Staff / Invited member gets a clear summary of their role, access level, and active permissions
    final content = SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          const SizedBox(height: 16),
          GlassCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: AppTheme.primaryColor,
                  child: Icon(
                    Icons.verified_user,
                    size: 30,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  user.name,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'Role: ${roleInBusiness.toUpperCase()} • ${isFullAccess ? 'Full Access' : 'Custom Access'}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 12),
                const Text(
                  'Your Active Business Permissions:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ...BusinessPermissionCatalog.groups.expand(
                  (g) => g.permissions.map(
                    (perm) => Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: _buildPermissionRow(
                        context,
                        perm.title,
                        user.hasPermission(perm.key, businessId: businessId),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return showAppBar
        ? Scaffold(
            appBar: AppBar(title: const Text('My Access & Permissions')),
            body: content,
          )
        : content;
  }

  Widget _buildPermissionRow(BuildContext context, String title, bool active) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: Text(title)),
        Icon(
          active ? Icons.check_circle_outline : Icons.cancel_outlined,
          color: active ? AppTheme.success : Theme.of(context).disabledColor,
        ),
      ],
    );
  }
}
