import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_event.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_state.dart';
import 'package:bizos/features/business_members/domain/entities/business_invitation_entity.dart';
import 'package:bizos/features/business_members/domain/entities/business_member_entity.dart';
import 'package:bizos/features/business_members/domain/entities/business_permission_entity.dart';
import 'package:bizos/features/business_members/presentation/bloc/business_member_bloc.dart';
import 'package:bizos/features/business_members/presentation/bloc/business_member_event.dart';
import 'package:bizos/features/business_members/presentation/bloc/business_member_state.dart';
import 'package:bizos/features/business_members/presentation/screens/edit_member_permissions_screen.dart';
import 'package:bizos/features/business_members/presentation/screens/invite_member_screen.dart';
import 'package:bizos/features/staff/presentation/screens/staff_list_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BusinessMembersScreen extends StatefulWidget {
  final String businessId;
  final String businessName;
  final bool showAppBar;

  const BusinessMembersScreen({
    super.key,
    required this.businessId,
    this.businessName = 'Business Team',
    this.showAppBar = true,
  });

  @override
  State<BusinessMembersScreen> createState() => _BusinessMembersScreenState();
}

class _BusinessMembersScreenState extends State<BusinessMembersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String? _resolveCallerId() {
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      return authState.user.id;
    }
    return null;
  }

  void _loadData() {
    context.read<BusinessMemberBloc>().add(
      LoadBusinessMembersEvent(
        businessId: widget.businessId,
        callerUserId: _resolveCallerId(),
      ),
    );
  }

  Future<void> _openInviteScreen() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => InviteMemberScreen(
          businessId: widget.businessId,
          businessName: widget.businessName,
        ),
      ),
    );
    if (!mounted) return;
    _loadData();
  }

  Future<void> _openEditPermissions(BusinessMemberEntity member) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditMemberPermissionsScreen(
          businessId: widget.businessId,
          businessName: widget.businessName,
          member: member,
        ),
      ),
    );
    if (!mounted) return;
    _loadData();
    context.read<AuthBloc>().add(CheckAuthStatus());
  }

  void _confirmRemoveMember(BusinessMemberEntity member) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove Business Member?'),
        content: Text(
          'Are you sure you want to remove "${member.userName}" (${member.userEmail}) from ${widget.businessName}?\n\nThis immediately revokes their access and permissions for this business without deleting their user account.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<BusinessMemberBloc>().add(
                RemoveBusinessMemberEvent(
                  businessId: widget.businessId,
                  memberId: member.id,
                  callerUserId: _resolveCallerId(),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Remove Member'),
          ),
        ],
      ),
    );
  }

  void _showMemberPermissionsDetails(BusinessMemberEntity member) {
    final total = BusinessPermissionCatalog.totalPermissionsCount;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          initialChildSize: 0.65,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (_, scrollController) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: AppTheme.primaryColor.withValues(
                          alpha: 0.15,
                        ),
                        child: Text(
                          member.userName.isNotEmpty
                              ? member.userName[0].toUpperCase()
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
                              member.userName,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              member.userEmail,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      _buildAccessBadge(member.isFullAccess),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    member.isFullAccess
                        ? 'Full Access ($total of $total permissions enabled)'
                        : 'Custom Access (${member.permissions.length} of $total permissions enabled)',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      children: BusinessPermissionCatalog.groups.map((group) {
                        final enabledPerms = member.isFullAccess
                            ? group.permissions
                            : group.permissions
                                  .where(
                                    (p) => member.permissions.contains(p.key),
                                  )
                                  .toList();
                        if (enabledPerms.isEmpty) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                group.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: AppTheme.primaryColor,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: enabledPerms
                                    .map(
                                      (p) => Chip(
                                        label: Text(
                                          p.title,
                                          style: const TextStyle(fontSize: 11.5),
                                        ),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                    )
                                    .toList(),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = context.watch<AuthBloc>().state;
    final currentUser = authState is Authenticated ? authState.user : null;

    final canInvite =
        currentUser != null &&
        (currentUser.isBusinessOwner(widget.businessId) ||
            currentUser.hasPermission(
              'invite_business_members',
              businessId: widget.businessId,
            ));
    final canManagePermissions =
        currentUser != null &&
        (currentUser.isBusinessOwner(widget.businessId) ||
            currentUser.hasPermission(
              'manage_staff_permissions',
              businessId: widget.businessId,
            ));
    final canRemoveMember =
        currentUser != null &&
        (currentUser.isBusinessOwner(widget.businessId) ||
            currentUser.hasPermission(
              'remove_staff',
              businessId: widget.businessId,
            ));

    return BlocConsumer<BusinessMemberBloc, BusinessMemberState>(
      listener: (context, state) {
        if (state.actionSuccessMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.actionSuccessMessage!),
              backgroundColor: AppTheme.success,
            ),
          );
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
        final tabBar = TabBar(
          controller: _tabController,
          labelColor: AppTheme.primaryColor,
          indicatorColor: AppTheme.primaryColor,
          tabs: [
            Tab(text: 'Members (${state.members.length})'),
            Tab(
              text:
                  'Invitations (${state.pendingBusinessInvitations.length} Pending)',
            ),
          ],
        );

        final bodyContent = Column(
          children: [
            if (!widget.showAppBar)
              Material(color: theme.scaffoldBackgroundColor, child: tabBar),
            Expanded(
              child: state.isLoadingMembers
                  ? const Center(child: CircularProgressIndicator())
                  : TabBarView(
                      controller: _tabController,
                      children: [
                        _buildMembersTab(
                          context,
                          state,
                          canManagePermissions: canManagePermissions,
                          canRemoveMember: canRemoveMember,
                        ),
                        _buildInvitationsTab(
                          context,
                          state,
                          canInvite: canInvite,
                        ),
                      ],
                    ),
            ),
          ],
        );

        final fab = canInvite
            ? FloatingActionButton.extended(
                key: const Key('invite_member_fab'),
                onPressed: _openInviteScreen,
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                icon: const Icon(Icons.person_add_alt_1_rounded),
                label: const Text(
                  'Invite Member',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              )
            : null;

        if (!widget.showAppBar) {
          return Scaffold(
            backgroundColor: Colors.transparent,
            floatingActionButton: fab,
            body: bodyContent,
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Business Members & Access'),
                Text(
                  widget.businessName,
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 12),
                ),
              ],
            ),
            actions: [
              if (currentUser != null &&
                  (currentUser.isBusinessOwner(widget.businessId) ||
                      currentUser.hasPermission(
                        'add_staff',
                        businessId: widget.businessId,
                      )))
                TextButton.icon(
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => StaffListView(
                          businessId: widget.businessId,
                          showAppBar: true,
                        ),
                      ),
                    );
                    if (!mounted) return;
                    _loadData();
                  },
                  icon: const Icon(Icons.badge_outlined, size: 18),
                  label: const Text('Staff Accounts'),
                ),
              IconButton(
                tooltip: 'Refresh',
                onPressed: _loadData,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
            bottom: tabBar,
          ),
          floatingActionButton: fab,
          body: bodyContent,
        );
      },
    );
  }

  Widget _buildMembersTab(
    BuildContext context,
    BusinessMemberState state, {
    required bool canManagePermissions,
    required bool canRemoveMember,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (state.members.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.group_outlined,
                size: 56,
                color: theme.disabledColor,
              ),
              const SizedBox(height: 12),
              Text(
                'No Active Members Found',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Invite existing Haptic One users and grant Full Access or Custom module permissions.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => _loadData(),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        itemCount: state.members.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final member = state.members[index];
          final totalPerms = BusinessPermissionCatalog.totalPermissionsCount;
          final activePermsCount = member.isFullAccess
              ? totalPerms
              : member.permissions.length;

          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.07)
                    : Colors.black.withValues(alpha: 0.07),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: AppTheme.primaryColor.withValues(
                        alpha: 0.14,
                      ),
                      child: Text(
                        member.userName.isNotEmpty
                            ? member.userName[0].toUpperCase()
                            : 'U',
                        style: const TextStyle(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  member.userName,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              _buildRoleBadge(member),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            member.userEmail,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: isDark ? Colors.white70 : Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!member.isPrimaryOwner &&
                        (canManagePermissions || canRemoveMember))
                      PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'view_perms') {
                            _showMemberPermissionsDetails(member);
                          } else if (value == 'edit_perms') {
                            _openEditPermissions(member);
                          } else if (value == 'switch_full') {
                            context.read<BusinessMemberBloc>().add(
                              UpdateMemberPermissionsEvent(
                                businessId: widget.businessId,
                                memberId: member.id,
                                accessLevel: 'full',
                                permissions:
                                    BusinessPermissionCatalog.allPermissionKeys,
                                role: member.role,
                                callerUserId: _resolveCallerId(),
                              ),
                            );
                          } else if (value == 'remove') {
                            _confirmRemoveMember(member);
                          }
                        },
                        itemBuilder: (_) => [
                          const PopupMenuItem(
                            value: 'view_perms',
                            child: Row(
                              children: [
                                Icon(Icons.visibility_outlined, size: 18),
                                SizedBox(width: 10),
                                Text('View Permissions'),
                              ],
                            ),
                          ),
                          if (canManagePermissions) ...[
                            const PopupMenuItem(
                              value: 'edit_perms',
                              child: Row(
                                children: [
                                  Icon(Icons.tune_rounded, size: 18),
                                  SizedBox(width: 10),
                                  Text('Edit Custom Permissions'),
                                ],
                              ),
                            ),
                            if (!member.isFullAccess)
                              const PopupMenuItem(
                                value: 'switch_full',
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.verified_user_outlined,
                                      size: 18,
                                    ),
                                    SizedBox(width: 10),
                                    Text('Grant Full Access'),
                                  ],
                                ),
                              ),
                          ],
                          if (canRemoveMember)
                            const PopupMenuItem(
                              value: 'remove',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.person_remove_outlined,
                                    size: 18,
                                    color: AppTheme.error,
                                  ),
                                  SizedBox(width: 10),
                                  Text(
                                    'Remove from Business',
                                    style: TextStyle(color: AppTheme.error),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        _buildAccessBadge(member.isFullAccess),
                        const SizedBox(width: 8),
                        Text(
                          '$activePermsCount / $totalPerms permissions',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    TextButton.icon(
                      onPressed: () => member.isPrimaryOwner || !canManagePermissions
                          ? _showMemberPermissionsDetails(member)
                          : _openEditPermissions(member),
                      icon: Icon(
                        member.isPrimaryOwner || !canManagePermissions
                            ? Icons.info_outline_rounded
                            : Icons.edit_outlined,
                        size: 16,
                      ),
                      label: Text(
                        member.isPrimaryOwner || !canManagePermissions
                            ? 'Details'
                            : 'Manage Access',
                        style: const TextStyle(fontSize: 12.5),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInvitationsTab(
    BuildContext context,
    BusinessMemberState state, {
    required bool canInvite,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (state.businessInvitations.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.mark_email_unread_outlined,
                size: 56,
                color: theme.disabledColor,
              ),
              const SizedBox(height: 12),
              Text(
                'No Invitations Yet',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Tap "Invite Member" to search existing users and send an invitation with Full or Custom Access.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => _loadData(),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        itemCount: state.businessInvitations.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final inv = state.businessInvitations[index];
          return _buildInvitationCard(
            context,
            inv,
            isDark: isDark,
            canInvite: canInvite,
          );
        },
      ),
    );
  }

  Widget _buildInvitationCard(
    BuildContext context,
    BusinessInvitationEntity inv, {
    required bool isDark,
    required bool canInvite,
  }) {
    final theme = Theme.of(context);
    final totalPerms = BusinessPermissionCatalog.totalPermissionsCount;
    final permCount = inv.isFullAccess ? totalPerms : inv.permissions.length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.07)
              : Colors.black.withValues(alpha: 0.07),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.12),
                child: const Icon(
                  Icons.mail_outline_rounded,
                  color: AppTheme.primaryColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      inv.invitedUserName != null &&
                              inv.invitedUserName!.isNotEmpty
                          ? inv.invitedUserName!
                          : inv.invitedEmail,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      inv.invitedEmail,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isDark ? Colors.white70 : Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              _buildInvitationStatusBadge(inv),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _buildAccessBadge(inv.isFullAccess),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$permCount / $totalPerms permissions',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Expires: ${inv.expiresAt.toLocal().toString().split(' ').first}',
                  style: const TextStyle(fontSize: 11.5),
                ),
              ),
            ],
          ),
          if (canInvite &&
              (inv.isPending ||
                  inv.status.toLowerCase() == 'expired' ||
                  inv.status.toLowerCase() == 'cancelled')) ...[
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () {
                    context.read<BusinessMemberBloc>().add(
                      ResendInvitationEvent(
                        businessId: widget.businessId,
                        invitationId: inv.id,
                        callerUserId: _resolveCallerId(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.send_rounded, size: 16),
                  label: const Text('Resend'),
                ),
                if (inv.isPending) ...[
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: () {
                      context.read<BusinessMemberBloc>().add(
                        CancelInvitationEvent(
                          businessId: widget.businessId,
                          invitationId: inv.id,
                          callerUserId: _resolveCallerId(),
                        ),
                      );
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.error,
                    ),
                    icon: const Icon(Icons.cancel_outlined, size: 16),
                    label: const Text('Cancel'),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRoleBadge(BusinessMemberEntity member) {
    final color = member.isPrimaryOwner
        ? const Color(0xFF7C3AED)
        : AppTheme.primaryColor;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        member.displayRole,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  Widget _buildAccessBadge(bool isFullAccess) {
    final color = isFullAccess ? AppTheme.success : const Color(0xFFF59E0B);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        isFullAccess ? 'Full Access' : 'Custom Access',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  Widget _buildInvitationStatusBadge(BusinessInvitationEntity inv) {
    final statusLabel = inv.displayStatus;
    Color color;
    switch (statusLabel.toLowerCase()) {
      case 'accepted':
        color = AppTheme.success;
        break;
      case 'rejected':
      case 'cancelled':
        color = AppTheme.error;
        break;
      case 'expired':
        color = Colors.grey;
        break;
      default:
        color = Colors.orange;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        statusLabel,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
