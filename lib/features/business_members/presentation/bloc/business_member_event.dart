import 'package:bizos/features/business_members/domain/entities/business_invitation_entity.dart';
import 'package:equatable/equatable.dart';

abstract class BusinessMemberEvent extends Equatable {
  const BusinessMemberEvent();

  @override
  List<Object?> get props => [];
}

class LoadPermissionsCatalogEvent extends BusinessMemberEvent {
  final String initialAccessLevel;
  final List<String>? initialPermissions;

  const LoadPermissionsCatalogEvent({
    this.initialAccessLevel = 'full',
    this.initialPermissions,
  });

  @override
  List<Object?> get props => [initialAccessLevel, initialPermissions];
}

class SearchUsersEvent extends BusinessMemberEvent {
  final String businessId;
  final String query;
  final String? callerUserId;

  const SearchUsersEvent({
    required this.businessId,
    required this.query,
    this.callerUserId,
  });

  @override
  List<Object?> get props => [businessId, query, callerUserId];
}

class SelectUserEvent extends BusinessMemberEvent {
  final SearchableUserEntity? user;

  const SelectUserEvent(this.user);

  @override
  List<Object?> get props => [user];
}

class SelectFullAccessEvent extends BusinessMemberEvent {
  const SelectFullAccessEvent();
}

class SelectCustomAccessEvent extends BusinessMemberEvent {
  const SelectCustomAccessEvent();
}

class TogglePermissionEvent extends BusinessMemberEvent {
  final String permissionKey;

  const TogglePermissionEvent(this.permissionKey);

  @override
  List<Object?> get props => [permissionKey];
}

class TogglePermissionGroupEvent extends BusinessMemberEvent {
  final String moduleKey;
  final List<String> groupPermissionKeys;
  final bool selectAll;

  const TogglePermissionGroupEvent({
    required this.moduleKey,
    required this.groupPermissionKeys,
    required this.selectAll,
  });

  @override
  List<Object?> get props => [moduleKey, groupPermissionKeys, selectAll];
}

class SendInvitationEvent extends BusinessMemberEvent {
  final String businessId;
  final String? invitedUserId;
  final String invitedEmail;
  final String role;
  final String? accessLevelOverride;
  final List<String>? permissionsOverride;
  final int expiresInDays;
  final String? callerUserId;

  const SendInvitationEvent({
    required this.businessId,
    this.invitedUserId,
    required this.invitedEmail,
    this.role = 'member',
    this.accessLevelOverride,
    this.permissionsOverride,
    this.expiresInDays = 7,
    this.callerUserId,
  });

  @override
  List<Object?> get props => [
    businessId,
    invitedUserId,
    invitedEmail,
    role,
    accessLevelOverride,
    permissionsOverride,
    expiresInDays,
    callerUserId,
  ];
}

class LoadBusinessMembersEvent extends BusinessMemberEvent {
  final String businessId;
  final String? callerUserId;

  const LoadBusinessMembersEvent({
    required this.businessId,
    this.callerUserId,
  });

  @override
  List<Object?> get props => [businessId, callerUserId];
}

class LoadInvitationsEvent extends BusinessMemberEvent {
  final String? callerUserId;

  const LoadInvitationsEvent({this.callerUserId});

  @override
  List<Object?> get props => [callerUserId];
}

class AcceptInvitationEvent extends BusinessMemberEvent {
  final String invitationId;
  final String? token;
  final String? callerUserId;

  const AcceptInvitationEvent({
    required this.invitationId,
    this.token,
    this.callerUserId,
  });

  @override
  List<Object?> get props => [invitationId, token, callerUserId];
}

class RejectInvitationEvent extends BusinessMemberEvent {
  final String invitationId;
  final String? token;
  final String? callerUserId;

  const RejectInvitationEvent({
    required this.invitationId,
    this.token,
    this.callerUserId,
  });

  @override
  List<Object?> get props => [invitationId, token, callerUserId];
}

class CancelInvitationEvent extends BusinessMemberEvent {
  final String businessId;
  final String invitationId;
  final String? callerUserId;

  const CancelInvitationEvent({
    required this.businessId,
    required this.invitationId,
    this.callerUserId,
  });

  @override
  List<Object?> get props => [businessId, invitationId, callerUserId];
}

class ResendInvitationEvent extends BusinessMemberEvent {
  final String businessId;
  final String invitationId;
  final String? callerUserId;

  const ResendInvitationEvent({
    required this.businessId,
    required this.invitationId,
    this.callerUserId,
  });

  @override
  List<Object?> get props => [businessId, invitationId, callerUserId];
}

class UpdateMemberPermissionsEvent extends BusinessMemberEvent {
  final String businessId;
  final String memberId;
  final String accessLevel;
  final List<String> permissions;
  final String? role;
  final String? callerUserId;

  const UpdateMemberPermissionsEvent({
    required this.businessId,
    required this.memberId,
    required this.accessLevel,
    required this.permissions,
    this.role,
    this.callerUserId,
  });

  @override
  List<Object?> get props => [
    businessId,
    memberId,
    accessLevel,
    permissions,
    role,
    callerUserId,
  ];
}

class RemoveBusinessMemberEvent extends BusinessMemberEvent {
  final String businessId;
  final String memberId;
  final String? callerUserId;

  const RemoveBusinessMemberEvent({
    required this.businessId,
    required this.memberId,
    this.callerUserId,
  });

  @override
  List<Object?> get props => [businessId, memberId, callerUserId];
}
