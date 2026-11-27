import 'package:bizos/features/business_members/domain/entities/business_invitation_entity.dart';
import 'package:bizos/features/business_members/domain/entities/business_member_entity.dart';
import 'package:bizos/features/business_members/domain/entities/business_permission_entity.dart';
import 'package:equatable/equatable.dart';

class BusinessMemberState extends Equatable {
  // Members & Invitations for a specific business
  final bool isLoadingMembers;
  final List<BusinessMemberEntity> members;
  final List<BusinessInvitationEntity> businessInvitations;

  // Pending invitations for the currently logged-in user
  final bool isLoadingMyInvitations;
  final List<BusinessInvitationEntity> myPendingInvitations;

  // User search state
  final bool isSearchingUsers;
  final String searchQuery;
  final List<SearchableUserEntity> searchResults;
  final SearchableUserEntity? selectedUser;
  final String? searchError;

  // Access Level & Permission configuration state
  final String accessLevel; // 'full' or 'custom'
  final Set<String> selectedPermissions;
  final Set<String> preservedCustomPermissions;

  // Action submission state
  final bool isSubmitting;
  final String? actionSuccessMessage;
  final String? errorMessage;

  const BusinessMemberState({
    this.isLoadingMembers = false,
    this.members = const [],
    this.businessInvitations = const [],
    this.isLoadingMyInvitations = false,
    this.myPendingInvitations = const [],
    this.isSearchingUsers = false,
    this.searchQuery = '',
    this.searchResults = const [],
    this.selectedUser,
    this.searchError,
    this.accessLevel = 'full',
    this.selectedPermissions = const {},
    this.preservedCustomPermissions = const {},
    this.isSubmitting = false,
    this.actionSuccessMessage,
    this.errorMessage,
  });

  factory BusinessMemberState.initial() {
    final allKeys = BusinessPermissionCatalog.allPermissionKeys.toSet();
    return BusinessMemberState(
      accessLevel: 'full',
      selectedPermissions: allKeys,
      preservedCustomPermissions: const {
        'view_dashboard',
        'view_invoices',
        'view_customers',
        'view_products',
        'view_tasks',
        'add_tasks',
      },
    );
  }

  bool get isFullAccess => accessLevel == 'full';

  int get selectedPermissionCount => isFullAccess
      ? BusinessPermissionCatalog.totalPermissionsCount
      : selectedPermissions.length;

  List<BusinessInvitationEntity> get pendingBusinessInvitations =>
      businessInvitations.where((inv) => inv.isPending).toList();

  List<BusinessInvitationEntity> get historyBusinessInvitations =>
      businessInvitations.where((inv) => !inv.isPending).toList();

  BusinessMemberState copyWith({
    bool? isLoadingMembers,
    List<BusinessMemberEntity>? members,
    List<BusinessInvitationEntity>? businessInvitations,
    bool? isLoadingMyInvitations,
    List<BusinessInvitationEntity>? myPendingInvitations,
    bool? isSearchingUsers,
    String? searchQuery,
    List<SearchableUserEntity>? searchResults,
    SearchableUserEntity? selectedUser,
    bool clearSelectedUser = false,
    String? searchError,
    bool clearSearchError = false,
    String? accessLevel,
    Set<String>? selectedPermissions,
    Set<String>? preservedCustomPermissions,
    bool? isSubmitting,
    String? actionSuccessMessage,
    bool clearActionSuccess = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return BusinessMemberState(
      isLoadingMembers: isLoadingMembers ?? this.isLoadingMembers,
      members: members ?? this.members,
      businessInvitations: businessInvitations ?? this.businessInvitations,
      isLoadingMyInvitations:
          isLoadingMyInvitations ?? this.isLoadingMyInvitations,
      myPendingInvitations: myPendingInvitations ?? this.myPendingInvitations,
      isSearchingUsers: isSearchingUsers ?? this.isSearchingUsers,
      searchQuery: searchQuery ?? this.searchQuery,
      searchResults: searchResults ?? this.searchResults,
      selectedUser: clearSelectedUser
          ? null
          : (selectedUser ?? this.selectedUser),
      searchError: clearSearchError ? null : (searchError ?? this.searchError),
      accessLevel: accessLevel ?? this.accessLevel,
      selectedPermissions: selectedPermissions ?? this.selectedPermissions,
      preservedCustomPermissions:
          preservedCustomPermissions ?? this.preservedCustomPermissions,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      actionSuccessMessage: clearActionSuccess
          ? null
          : (actionSuccessMessage ?? this.actionSuccessMessage),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    isLoadingMembers,
    members,
    businessInvitations,
    isLoadingMyInvitations,
    myPendingInvitations,
    isSearchingUsers,
    searchQuery,
    searchResults,
    selectedUser,
    searchError,
    accessLevel,
    selectedPermissions,
    preservedCustomPermissions,
    isSubmitting,
    actionSuccessMessage,
    errorMessage,
  ];
}
