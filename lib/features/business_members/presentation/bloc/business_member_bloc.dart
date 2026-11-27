import 'package:bizos/features/business_members/domain/entities/business_permission_entity.dart';
import 'package:bizos/features/business_members/domain/repositories/business_member_repository.dart';
import 'package:bizos/features/business_members/presentation/bloc/business_member_event.dart';
import 'package:bizos/features/business_members/presentation/bloc/business_member_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BusinessMemberBloc
    extends Bloc<BusinessMemberEvent, BusinessMemberState> {
  final BusinessMemberRepository repository;

  BusinessMemberBloc({required this.repository})
    : super(BusinessMemberState.initial()) {
    on<LoadPermissionsCatalogEvent>(_onLoadPermissionsCatalog);
    on<SearchUsersEvent>(_onSearchUsers);
    on<SelectUserEvent>(_onSelectUser);
    on<SelectFullAccessEvent>(_onSelectFullAccess);
    on<SelectCustomAccessEvent>(_onSelectCustomAccess);
    on<TogglePermissionEvent>(_onTogglePermission);
    on<TogglePermissionGroupEvent>(_onTogglePermissionGroup);
    on<SendInvitationEvent>(_onSendInvitation);
    on<LoadBusinessMembersEvent>(_onLoadBusinessMembers);
    on<LoadInvitationsEvent>(_onLoadInvitations);
    on<AcceptInvitationEvent>(_onAcceptInvitation);
    on<RejectInvitationEvent>(_onRejectInvitation);
    on<CancelInvitationEvent>(_onCancelInvitation);
    on<ResendInvitationEvent>(_onResendInvitation);
    on<UpdateMemberPermissionsEvent>(_onUpdateMemberPermissions);
    on<RemoveBusinessMemberEvent>(_onRemoveBusinessMember);
  }

  void _onLoadPermissionsCatalog(
    LoadPermissionsCatalogEvent event,
    Emitter<BusinessMemberState> emit,
  ) {
    final allKeys = BusinessPermissionCatalog.allPermissionKeys.toSet();
    final isFull = event.initialAccessLevel.toLowerCase() == 'full';
    final customSet = event.initialPermissions != null
        ? event.initialPermissions!.toSet()
        : state.preservedCustomPermissions;

    emit(
      state.copyWith(
        accessLevel: isFull ? 'full' : 'custom',
        selectedPermissions: isFull ? allKeys : customSet,
        preservedCustomPermissions: customSet,
        clearSelectedUser: true,
        searchQuery: '',
        searchResults: const [],
        clearError: true,
        clearActionSuccess: true,
        clearSearchError: true,
      ),
    );
  }

  Future<void> _onSearchUsers(
    SearchUsersEvent event,
    Emitter<BusinessMemberState> emit,
  ) async {
    final trimmed = event.query.trim();
    if (trimmed.isEmpty) {
      emit(
        state.copyWith(
          isSearchingUsers: false,
          searchQuery: '',
          searchResults: const [],
          clearSearchError: true,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        isSearchingUsers: true,
        searchQuery: trimmed,
        clearSearchError: true,
      ),
    );

    try {
      final results = await repository.searchUsersForInvitation(
        businessId: event.businessId,
        query: trimmed,
        callerUserId: event.callerUserId,
      );
      emit(
        state.copyWith(
          isSearchingUsers: false,
          searchResults: results,
          clearSearchError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSearchingUsers: false,
          searchError: e.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }

  void _onSelectUser(
    SelectUserEvent event,
    Emitter<BusinessMemberState> emit,
  ) {
    if (event.user == null) {
      emit(state.copyWith(clearSelectedUser: true));
      return;
    }
    if (!event.user!.canBeSelected) {
      return;
    }
    emit(
      state.copyWith(
        selectedUser: event.user,
        clearError: true,
        clearActionSuccess: true,
      ),
    );
  }

  void _onSelectFullAccess(
    SelectFullAccessEvent event,
    Emitter<BusinessMemberState> emit,
  ) {
    final allKeys = BusinessPermissionCatalog.allPermissionKeys.toSet();
    final preserved = state.accessLevel == 'custom'
        ? Set<String>.from(state.selectedPermissions)
        : state.preservedCustomPermissions;
    emit(
      state.copyWith(
        accessLevel: 'full',
        selectedPermissions: allKeys,
        preservedCustomPermissions: preserved,
      ),
    );
  }

  void _onSelectCustomAccess(
    SelectCustomAccessEvent event,
    Emitter<BusinessMemberState> emit,
  ) {
    emit(
      state.copyWith(
        accessLevel: 'custom',
        selectedPermissions: Set<String>.from(state.preservedCustomPermissions),
      ),
    );
  }

  void _onTogglePermission(
    TogglePermissionEvent event,
    Emitter<BusinessMemberState> emit,
  ) {
    // If currently in Full Access mode and user unchecks a box, automatically switch to Custom Access
    final workingSet = state.isFullAccess
        ? BusinessPermissionCatalog.allPermissionKeys.toSet()
        : Set<String>.from(state.selectedPermissions);

    if (workingSet.contains(event.permissionKey)) {
      workingSet.remove(event.permissionKey);
    } else {
      workingSet.add(event.permissionKey);
    }

    emit(
      state.copyWith(
        accessLevel: 'custom',
        selectedPermissions: workingSet,
        preservedCustomPermissions: workingSet,
      ),
    );
  }

  void _onTogglePermissionGroup(
    TogglePermissionGroupEvent event,
    Emitter<BusinessMemberState> emit,
  ) {
    final workingSet = state.isFullAccess
        ? BusinessPermissionCatalog.allPermissionKeys.toSet()
        : Set<String>.from(state.selectedPermissions);

    if (event.selectAll) {
      workingSet.addAll(event.groupPermissionKeys);
    } else {
      workingSet.removeAll(event.groupPermissionKeys);
    }

    emit(
      state.copyWith(
        accessLevel: 'custom',
        selectedPermissions: workingSet,
        preservedCustomPermissions: workingSet,
      ),
    );
  }

  Future<void> _onSendInvitation(
    SendInvitationEvent event,
    Emitter<BusinessMemberState> emit,
  ) async {
    final effectiveAccessLevel =
        event.accessLevelOverride ?? state.accessLevel;
    final effectivePermissions = event.permissionsOverride ??
        (effectiveAccessLevel == 'full'
            ? BusinessPermissionCatalog.allPermissionKeys
            : state.selectedPermissions.toList());

    if (effectiveAccessLevel == 'custom' && effectivePermissions.isEmpty) {
      emit(
        state.copyWith(
          errorMessage:
              'Please select at least one permission for Custom Access.',
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
        clearActionSuccess: true,
      ),
    );

    try {
      final result = await repository.sendInvitation(
        businessId: event.businessId,
        invitedUserId: event.invitedUserId ?? state.selectedUser?.id,
        invitedEmail: event.invitedEmail,
        role: event.role,
        accessLevel: effectiveAccessLevel,
        permissions: effectivePermissions,
        expiresInDays: event.expiresInDays,
        callerUserId: event.callerUserId,
      );

      final data = await repository.getBusinessMembersAndInvitations(
        businessId: event.businessId,
        callerUserId: event.callerUserId,
      );

      final successMsg = result.emailSent
          ? 'Invitation sent to ${event.invitedEmail} via in-app & email!'
          : 'Invitation sent to ${event.invitedEmail} (active in-app).';

      emit(
        state.copyWith(
          isSubmitting: false,
          members: data.members,
          businessInvitations: data.invitations,
          clearSelectedUser: true,
          actionSuccessMessage: successMsg,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: e.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }

  Future<void> _onLoadBusinessMembers(
    LoadBusinessMembersEvent event,
    Emitter<BusinessMemberState> emit,
  ) async {
    emit(
      state.copyWith(
        isLoadingMembers: true,
        clearError: true,
        clearActionSuccess: true,
      ),
    );

    try {
      final data = await repository.getBusinessMembersAndInvitations(
        businessId: event.businessId,
        callerUserId: event.callerUserId,
      );
      emit(
        state.copyWith(
          isLoadingMembers: false,
          members: data.members,
          businessInvitations: data.invitations,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoadingMembers: false,
          errorMessage: e.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }

  Future<void> _onLoadInvitations(
    LoadInvitationsEvent event,
    Emitter<BusinessMemberState> emit,
  ) async {
    emit(state.copyWith(isLoadingMyInvitations: true, clearError: true));
    try {
      final invitations = await repository.getMyPendingInvitations(
        callerUserId: event.callerUserId,
      );
      emit(
        state.copyWith(
          isLoadingMyInvitations: false,
          myPendingInvitations: invitations,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoadingMyInvitations: false,
          errorMessage: e.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }

  Future<void> _onAcceptInvitation(
    AcceptInvitationEvent event,
    Emitter<BusinessMemberState> emit,
  ) async {
    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
        clearActionSuccess: true,
      ),
    );
    try {
      await repository.respondToInvitation(
        invitationId: event.invitationId,
        action: 'accept',
        token: event.token,
        callerUserId: event.callerUserId,
      );
      final updated = await repository.getMyPendingInvitations(
        callerUserId: event.callerUserId,
      );
      emit(
        state.copyWith(
          isSubmitting: false,
          myPendingInvitations: updated,
          actionSuccessMessage:
              'Invitation accepted! The business is now available in your business switcher.',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: e.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }

  Future<void> _onRejectInvitation(
    RejectInvitationEvent event,
    Emitter<BusinessMemberState> emit,
  ) async {
    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
        clearActionSuccess: true,
      ),
    );
    try {
      await repository.respondToInvitation(
        invitationId: event.invitationId,
        action: 'reject',
        token: event.token,
        callerUserId: event.callerUserId,
      );
      final updated = await repository.getMyPendingInvitations(
        callerUserId: event.callerUserId,
      );
      emit(
        state.copyWith(
          isSubmitting: false,
          myPendingInvitations: updated,
          actionSuccessMessage: 'Invitation declined.',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: e.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }

  Future<void> _onCancelInvitation(
    CancelInvitationEvent event,
    Emitter<BusinessMemberState> emit,
  ) async {
    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
        clearActionSuccess: true,
      ),
    );
    try {
      await repository.cancelInvitation(
        invitationId: event.invitationId,
        callerUserId: event.callerUserId,
      );
      final data = await repository.getBusinessMembersAndInvitations(
        businessId: event.businessId,
        callerUserId: event.callerUserId,
      );
      emit(
        state.copyWith(
          isSubmitting: false,
          members: data.members,
          businessInvitations: data.invitations,
          actionSuccessMessage: 'Invitation cancelled.',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: e.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }

  Future<void> _onResendInvitation(
    ResendInvitationEvent event,
    Emitter<BusinessMemberState> emit,
  ) async {
    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
        clearActionSuccess: true,
      ),
    );
    try {
      await repository.resendInvitation(
        invitationId: event.invitationId,
        callerUserId: event.callerUserId,
      );
      final data = await repository.getBusinessMembersAndInvitations(
        businessId: event.businessId,
        callerUserId: event.callerUserId,
      );
      emit(
        state.copyWith(
          isSubmitting: false,
          members: data.members,
          businessInvitations: data.invitations,
          actionSuccessMessage: 'Invitation resent and expiry extended by 7 days.',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: e.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }

  Future<void> _onUpdateMemberPermissions(
    UpdateMemberPermissionsEvent event,
    Emitter<BusinessMemberState> emit,
  ) async {
    if (event.accessLevel == 'custom' && event.permissions.isEmpty) {
      emit(
        state.copyWith(
          errorMessage:
              'Please select at least one permission for Custom Access.',
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
        clearActionSuccess: true,
      ),
    );
    try {
      await repository.updateMemberPermissions(
        businessId: event.businessId,
        memberId: event.memberId,
        accessLevel: event.accessLevel,
        permissions: event.permissions,
        role: event.role,
        callerUserId: event.callerUserId,
      );
      final data = await repository.getBusinessMembersAndInvitations(
        businessId: event.businessId,
        callerUserId: event.callerUserId,
      );
      emit(
        state.copyWith(
          isSubmitting: false,
          members: data.members,
          businessInvitations: data.invitations,
          actionSuccessMessage: 'Member permissions updated successfully.',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: e.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }

  Future<void> _onRemoveBusinessMember(
    RemoveBusinessMemberEvent event,
    Emitter<BusinessMemberState> emit,
  ) async {
    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
        clearActionSuccess: true,
      ),
    );
    try {
      await repository.removeBusinessMember(
        businessId: event.businessId,
        memberId: event.memberId,
        callerUserId: event.callerUserId,
      );
      final data = await repository.getBusinessMembersAndInvitations(
        businessId: event.businessId,
        callerUserId: event.callerUserId,
      );
      emit(
        state.copyWith(
          isSubmitting: false,
          members: data.members,
          businessInvitations: data.invitations,
          actionSuccessMessage: 'Member removed from this business.',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: e.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }
}
