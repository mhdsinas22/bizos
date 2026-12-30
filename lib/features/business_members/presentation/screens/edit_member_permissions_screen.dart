import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_state.dart';
import 'package:bizos/features/business_members/domain/entities/business_member_entity.dart';
import 'package:bizos/features/business_members/domain/entities/business_permission_entity.dart';
import 'package:bizos/features/business_members/presentation/bloc/business_member_bloc.dart';
import 'package:bizos/features/business_members/presentation/bloc/business_member_event.dart';
import 'package:bizos/features/business_members/presentation/bloc/business_member_state.dart';
import 'package:bizos/features/business_members/presentation/widgets/access_level_selector_widget.dart';
import 'package:bizos/features/business_members/presentation/widgets/permission_selector_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class EditMemberPermissionsScreen extends StatefulWidget {
  final String businessId;
  final String businessName;
  final BusinessMemberEntity member;

  const EditMemberPermissionsScreen({
    super.key,
    required this.businessId,
    required this.businessName,
    required this.member,
  });

  @override
  State<EditMemberPermissionsScreen> createState() =>
      _EditMemberPermissionsScreenState();
}

class _EditMemberPermissionsScreenState
    extends State<EditMemberPermissionsScreen> {
  late String _selectedRole;

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.member.role.toLowerCase() == 'owner'
        ? 'admin'
        : widget.member.role.toLowerCase();
    context.read<BusinessMemberBloc>().add(
      LoadPermissionsCatalogEvent(
        initialAccessLevel: widget.member.isFullAccess ? 'full' : 'custom',
        initialPermissions: widget.member.permissions,
      ),
    );
  }

  String? _resolveCallerId(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      return authState.user.id;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocConsumer<BusinessMemberBloc, BusinessMemberState>(
      listener: (context, state) {
        if (state.actionSuccessMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.actionSuccessMessage!),
              backgroundColor: AppTheme.success,
            ),
          );
          Navigator.pop(context, true);
        } else if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppTheme.error,
            ),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Edit Permissions — ${widget.member.userName}'),
                Text(
                  widget.businessName,
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: ElevatedButton.icon(
                key: const Key('save_member_permissions_btn'),
                onPressed: state.isSubmitting
                    ? null
                    : () {
                        final perms = state.isFullAccess
                            ? BusinessPermissionCatalog.allPermissionKeys
                            : state.selectedPermissions.toList();
                        context.read<BusinessMemberBloc>().add(
                          UpdateMemberPermissionsEvent(
                            businessId: widget.businessId,
                            memberId: widget.member.id,
                            accessLevel: state.accessLevel,
                            permissions: perms,
                            role: _selectedRole,
                            callerUserId: _resolveCallerId(context),
                          ),
                        );
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: state.isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save_rounded),
                label: Text(
                  state.isSubmitting
                      ? 'Saving Changes...'
                      : 'Save Permissions (${state.isFullAccess ? 'Full Access' : '${state.selectedPermissionCount} Selected'})',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Member Card Header
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: theme.cardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.grey.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 22,
                            backgroundColor: AppTheme.primaryColor.withValues(
                              alpha: 0.15,
                            ),
                            child: Text(
                              widget.member.userName.isNotEmpty
                                  ? widget.member.userName[0].toUpperCase()
                                  : 'U',
                              style: const TextStyle(
                                color: AppTheme.primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.member.userName,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  widget.member.userEmail,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Role Selector
                    Text(
                      'Member Role',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        _buildRoleChip('member', 'Member'),
                        _buildRoleChip('staff', 'Staff'),
                        _buildRoleChip('manager', 'Manager'),
                        _buildRoleChip('admin', 'Admin'),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Access Level Selector
                    AccessLevelSelectorWidget(
                      accessLevel: state.accessLevel,
                      selectedPermissionCount: state.selectedPermissionCount,
                      onSelectFullAccess: () {
                        context.read<BusinessMemberBloc>().add(
                          const SelectFullAccessEvent(),
                        );
                      },
                      onSelectCustomAccess: () {
                        context.read<BusinessMemberBloc>().add(
                          const SelectCustomAccessEvent(),
                        );
                      },
                    ),
                    const SizedBox(height: 18),

                    // Permission Checkboxes
                    PermissionSelectorWidget(
                      accessLevel: state.accessLevel,
                      selectedPermissions: state.selectedPermissions,
                      onTogglePermission: (permKey) {
                        context.read<BusinessMemberBloc>().add(
                          TogglePermissionEvent(permKey),
                        );
                      },
                      onToggleGroup: (moduleKey, keys, selectAll) {
                        context.read<BusinessMemberBloc>().add(
                          TogglePermissionGroupEvent(
                            moduleKey: moduleKey,
                            groupPermissionKeys: keys,
                            selectAll: selectAll,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRoleChip(String roleValue, String label) {
    final isSelected = _selectedRole == roleValue;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: AppTheme.primaryColor.withValues(alpha: 0.18),
      labelStyle: TextStyle(
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        color: isSelected ? AppTheme.primaryColor : null,
      ),
      onSelected: (_) {
        setState(() {
          _selectedRole = roleValue;
        });
      },
    );
  }
}
