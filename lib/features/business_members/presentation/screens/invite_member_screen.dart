import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_state.dart';
import 'package:bizos/features/business_members/domain/entities/business_invitation_entity.dart';
import 'package:bizos/features/business_members/domain/entities/business_permission_entity.dart';
import 'package:bizos/features/business_members/presentation/bloc/business_member_bloc.dart';
import 'package:bizos/features/business_members/presentation/bloc/business_member_event.dart';
import 'package:bizos/features/business_members/presentation/bloc/business_member_state.dart';
import 'package:bizos/features/business_members/presentation/widgets/access_level_selector_widget.dart';
import 'package:bizos/features/business_members/presentation/widgets/permission_selector_widget.dart';
import 'package:bizos/features/business_members/presentation/widgets/user_search_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class InviteMemberScreen extends StatefulWidget {
  final String businessId;
  final String businessName;

  const InviteMemberScreen({
    super.key,
    required this.businessId,
    required this.businessName,
  });

  @override
  State<InviteMemberScreen> createState() => _InviteMemberScreenState();
}

class _InviteMemberScreenState extends State<InviteMemberScreen> {
  String _selectedRole = 'member';
  String _manualEmail = '';

  @override
  void initState() {
    super.initState();
    context.read<BusinessMemberBloc>().add(
      const LoadPermissionsCatalogEvent(initialAccessLevel: 'full'),
    );
  }

  String? _resolveCallerId(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      return authState.user.id;
    }
    return null;
  }

  void _confirmAndSendInvitation(
    BuildContext context,
    BusinessMemberState state,
  ) {
    final selectedUser = state.selectedUser;
    final targetEmail = selectedUser?.email.trim().toLowerCase() ??
        _manualEmail.trim().toLowerCase();

    if (targetEmail.isEmpty || !targetEmail.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please search and select a user or enter a valid email address.',
          ),
          backgroundColor: AppTheme.error,
        ),
      );
      return;
    }

    if (!state.isFullAccess && state.selectedPermissions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select at least one permission for Custom Access.',
          ),
          backgroundColor: AppTheme.error,
        ),
      );
      return;
    }

    final displayRecipient = selectedUser != null
        ? '${selectedUser.name} (${selectedUser.email})'
        : targetEmail;
    final permCount = state.selectedPermissionCount;
    final totalCount = BusinessPermissionCatalog.totalPermissionsCount;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Review & Confirm Invitation'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSummaryRow('Business', widget.businessName),
            const SizedBox(height: 8),
            _buildSummaryRow('Recipient', displayRecipient),
            const SizedBox(height: 8),
            _buildSummaryRow('Role', _selectedRole.toUpperCase()),
            const SizedBox(height: 8),
            _buildSummaryRow(
              'Access Level',
              state.isFullAccess ? 'Full Access' : 'Custom Access',
            ),
            const SizedBox(height: 8),
            _buildSummaryRow(
              'Permissions',
              '$permCount of $totalCount modules/actions enabled',
            ),
            const SizedBox(height: 12),
            const Text(
              'The user will receive an invitation and will only gain access to this business after accepting it.',
              style: TextStyle(fontSize: 12.5, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Back'),
          ),
          ElevatedButton.icon(
            key: const Key('confirm_send_invitation_btn'),
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<BusinessMemberBloc>().add(
                SendInvitationEvent(
                  businessId: widget.businessId,
                  invitedUserId: selectedUser?.id,
                  invitedEmail: targetEmail,
                  role: _selectedRole,
                  callerUserId: _resolveCallerId(context),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.send_rounded, size: 16),
            label: const Text('Send Invitation'),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 95,
          child: Text(
            '$label:',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 13),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final callerId = _resolveCallerId(context);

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
                const Text('Invite Business Member'),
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
                key: const Key('review_send_invitation_btn'),
                onPressed: state.isSubmitting
                    ? null
                    : () => _confirmAndSendInvitation(context, state),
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
                    : const Icon(Icons.person_add_alt_1_rounded),
                label: Text(
                  state.isSubmitting
                      ? 'Sending Invitation...'
                      : 'Review & Send Invitation (${state.isFullAccess ? 'Full Access' : '${state.selectedPermissionCount} Permissions'})',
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
                    // Step 1: Search User
                    Text(
                      '1. Select User to Invite',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Search existing Haptic users by full name or email address.',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    UserSearchWidget(
                      businessId: widget.businessId,
                      callerUserId: callerId,
                      onManualEmailChanged: (val) {
                        _manualEmail = val;
                      },
                      onUserSelected: (SearchableUserEntity? user) {
                        if (user != null) {
                          _manualEmail = user.email;
                        }
                      },
                    ),
                    const SizedBox(height: 20),

                    // Step 2: Role Selector
                    Text(
                      '2. Member Role Label',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: [
                        _buildRoleChip('member', 'Member'),
                        _buildRoleChip('staff', 'Staff'),
                        _buildRoleChip('manager', 'Manager'),
                        _buildRoleChip('admin', 'Admin'),
                      ],
                    ),
                    const SizedBox(height: 22),

                    // Step 3: Access Level Selector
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

                    // Step 4: Granular Permissions Catalog
                    Text(
                      '3. Module Permissions',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Configure exact module access and action permissions for this business.',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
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
                    const SizedBox(height: 24),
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
