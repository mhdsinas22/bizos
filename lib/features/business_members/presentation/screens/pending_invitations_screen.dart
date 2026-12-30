import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_event.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_state.dart';
import 'package:bizos/features/business/presentation/bloc/business_bloc.dart';
import 'package:bizos/features/business/presentation/bloc/business_event.dart';
import 'package:bizos/features/business_members/domain/entities/business_invitation_entity.dart';
import 'package:bizos/features/business_members/domain/entities/business_permission_entity.dart';
import 'package:bizos/features/business_members/presentation/bloc/business_member_bloc.dart';
import 'package:bizos/features/business_members/presentation/bloc/business_member_event.dart';
import 'package:bizos/features/business_members/presentation/bloc/business_member_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PendingInvitationsScreen extends StatefulWidget {
  const PendingInvitationsScreen({super.key});

  @override
  State<PendingInvitationsScreen> createState() =>
      _PendingInvitationsScreenState();
}

class _PendingInvitationsScreenState extends State<PendingInvitationsScreen> {
  @override
  void initState() {
    super.initState();
    _loadInvitations();
  }

  String? _resolveCallerId() {
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      return authState.user.id;
    }
    return null;
  }

  void _loadInvitations() {
    context.read<BusinessMemberBloc>().add(
      LoadInvitationsEvent(callerUserId: _resolveCallerId()),
    );
  }

  void _refreshAuthAndBusinesses() {
    final authState = context.read<AuthBloc>().state;
    context.read<AuthBloc>().add(CheckAuthStatus());
    if (authState is Authenticated) {
      context.read<BusinessBloc>().add(
        FetchBusinessesEvent(authState.user.authUserId),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocConsumer<BusinessMemberBloc, BusinessMemberState>(
      listener: (context, state) {
        if (state.actionSuccessMessage != null) {
          _refreshAuthAndBusinesses();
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
        return Scaffold(
          appBar: AppBar(
            title: const Text('Business Invitations'),
            actions: [
              IconButton(
                onPressed: _loadInvitations,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          body: state.isLoadingMyInvitations
              ? const Center(child: CircularProgressIndicator())
              : state.myPendingInvitations.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.inbox_outlined,
                          size: 56,
                          color: theme.disabledColor,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No Pending Invitations',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'When a business owner invites you to collaborate, the invitation will appear here.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.myPendingInvitations.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final inv = state.myPendingInvitations[index];
                    return _buildPendingInvitationCard(
                      context,
                      inv,
                      isDark: isDark,
                      isSubmitting: state.isSubmitting,
                    );
                  },
                ),
        );
      },
    );
  }

  Widget _buildPendingInvitationCard(
    BuildContext context,
    BusinessInvitationEntity inv, {
    required bool isDark,
    required bool isSubmitting,
  }) {
    final theme = Theme.of(context);
    final totalCount = BusinessPermissionCatalog.totalPermissionsCount;
    final permCount = inv.isFullAccess ? totalCount : inv.permissions.length;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppTheme.primaryColor.withValues(alpha: 0.25),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(
                    inv.businessName.isNotEmpty
                        ? inv.businessName[0].toUpperCase()
                        : 'B',
                    style: const TextStyle(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.w800,
                      fontSize: 20,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      inv.businessName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Invited by ${inv.invitedByName}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isDark ? Colors.white70 : Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color:
                      (inv.isFullAccess
                              ? AppTheme.success
                              : const Color(0xFFF59E0B))
                          .withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  inv.displayAccessLevel,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: inv.isFullAccess
                        ? AppTheme.success
                        : const Color(0xFFF59E0B),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(
              'Included Permissions ($permCount of $totalCount)',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children:
                      (inv.isFullAccess
                              ? BusinessPermissionCatalog.allPermissionKeys
                              : inv.permissions)
                          .map(
                            (key) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryColor.withValues(
                                  alpha: 0.09,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                BusinessPermissionCatalog.formatPermissionLabel(
                                  key,
                                ),
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  key: Key('reject_invitation_${inv.id}'),
                  onPressed: isSubmitting
                      ? null
                      : () {
                          context.read<BusinessMemberBloc>().add(
                            RejectInvitationEvent(
                              invitationId: inv.id,
                              callerUserId: _resolveCallerId(),
                            ),
                          );
                        },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.error,
                    side: const BorderSide(color: AppTheme.error),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.close_rounded, size: 18),
                  label: const Text(
                    'Decline',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  key: Key('accept_invitation_${inv.id}'),
                  onPressed: isSubmitting
                      ? null
                      : () {
                          context.read<BusinessMemberBloc>().add(
                            AcceptInvitationEvent(
                              invitationId: inv.id,
                              callerUserId: _resolveCallerId(),
                            ),
                          );
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.success,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.check_rounded, size: 18),
                  label: const Text(
                    'Accept Invitation',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
