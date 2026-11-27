import 'package:bizos/features/activity/domain/repositories/activity_repository.dart';
import 'package:bizos/features/business_members/data/datasources/business_member_remote_datasource.dart';
import 'package:bizos/features/business_members/domain/entities/business_invitation_entity.dart';
import 'package:bizos/features/business_members/domain/repositories/business_member_repository.dart';

class BusinessMemberRepositoryImpl implements BusinessMemberRepository {
  final BusinessMemberRemoteDatasource remoteDatasource;
  final ActivityRepository? activityRepository;

  BusinessMemberRepositoryImpl({
    required this.remoteDatasource,
    this.activityRepository,
  });

  @override
  Future<List<SearchableUserEntity>> searchUsersForInvitation({
    required String businessId,
    required String query,
    int limit = 20,
    int offset = 0,
    String? callerUserId,
  }) {
    return remoteDatasource.searchUsersForInvitation(
      businessId: businessId,
      query: query,
      limit: limit,
      offset: offset,
      callerUserId: callerUserId,
    );
  }

  @override
  Future<SendInvitationResult> sendInvitation({
    required String businessId,
    String? invitedUserId,
    required String invitedEmail,
    String role = 'member',
    required String accessLevel,
    required List<String> permissions,
    int expiresInDays = 7,
    String? callerUserId,
  }) async {
    final result = await remoteDatasource.sendInvitation(
      businessId: businessId,
      invitedUserId: invitedUserId,
      invitedEmail: invitedEmail,
      role: role,
      accessLevel: accessLevel,
      permissions: permissions,
      expiresInDays: expiresInDays,
      callerUserId: callerUserId,
    );

    try {
      final isFull =
          accessLevel.toLowerCase() == 'full' ||
          accessLevel.toLowerCase() == 'full_access';
      await activityRepository?.logActivity(
        businessId: businessId,
        module: 'staff',
        action: 'created',
        title: 'Business Member Invited',
        description:
            'Invited $invitedEmail with ${isFull ? 'Full Access' : 'Custom Access'}',
        referenceId: result.invitationId,
        createdBy: callerUserId,
      );
    } catch (_) {}

    return result;
  }

  @override
  Future<BusinessMembersAndInvitationsData> getBusinessMembersAndInvitations({
    required String businessId,
    String? callerUserId,
  }) {
    return remoteDatasource.getBusinessMembersAndInvitations(
      businessId: businessId,
      callerUserId: callerUserId,
    );
  }

  @override
  Future<List<BusinessInvitationEntity>> getMyPendingInvitations({
    String? callerUserId,
  }) {
    return remoteDatasource.getMyPendingInvitations(callerUserId: callerUserId);
  }

  @override
  Future<void> respondToInvitation({
    required String invitationId,
    required String action,
    String? token,
    String? callerUserId,
  }) {
    return remoteDatasource.respondToInvitation(
      invitationId: invitationId,
      action: action,
      token: token,
      callerUserId: callerUserId,
    );
  }

  @override
  Future<void> cancelInvitation({
    required String invitationId,
    String? callerUserId,
  }) {
    return remoteDatasource.cancelInvitation(
      invitationId: invitationId,
      callerUserId: callerUserId,
    );
  }

  @override
  Future<SendInvitationResult> resendInvitation({
    required String invitationId,
    int expiresInDays = 7,
    String? callerUserId,
  }) {
    return remoteDatasource.resendInvitation(
      invitationId: invitationId,
      expiresInDays: expiresInDays,
      callerUserId: callerUserId,
    );
  }

  @override
  Future<void> updateMemberPermissions({
    required String businessId,
    required String memberId,
    required String accessLevel,
    required List<String> permissions,
    String? role,
    String? callerUserId,
  }) {
    return remoteDatasource.updateMemberPermissions(
      businessId: businessId,
      memberId: memberId,
      accessLevel: accessLevel,
      permissions: permissions,
      role: role,
      callerUserId: callerUserId,
    );
  }

  @override
  Future<void> removeBusinessMember({
    required String businessId,
    required String memberId,
    String? callerUserId,
  }) {
    return remoteDatasource.removeBusinessMember(
      businessId: businessId,
      memberId: memberId,
      callerUserId: callerUserId,
    );
  }
}
