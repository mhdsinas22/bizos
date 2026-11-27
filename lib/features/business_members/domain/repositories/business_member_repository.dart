import 'package:bizos/features/business_members/domain/entities/business_invitation_entity.dart';
import 'package:bizos/features/business_members/domain/entities/business_member_entity.dart';

class BusinessMembersAndInvitationsData {
  final List<BusinessMemberEntity> members;
  final List<BusinessInvitationEntity> invitations;

  const BusinessMembersAndInvitationsData({
    required this.members,
    required this.invitations,
  });
}

class SendInvitationResult {
  final String invitationId;
  final String status;
  final bool emailSent;
  final String emailDeliveryStatus;
  final String? message;

  const SendInvitationResult({
    required this.invitationId,
    required this.status,
    required this.emailSent,
    required this.emailDeliveryStatus,
    this.message,
  });
}

abstract class BusinessMemberRepository {
  Future<List<SearchableUserEntity>> searchUsersForInvitation({
    required String businessId,
    required String query,
    int limit = 20,
    int offset = 0,
    String? callerUserId,
  });

  Future<SendInvitationResult> sendInvitation({
    required String businessId,
    String? invitedUserId,
    required String invitedEmail,
    String role = 'member',
    required String accessLevel,
    required List<String> permissions,
    int expiresInDays = 7,
    String? callerUserId,
  });

  Future<BusinessMembersAndInvitationsData> getBusinessMembersAndInvitations({
    required String businessId,
    String? callerUserId,
  });

  Future<List<BusinessInvitationEntity>> getMyPendingInvitations({
    String? callerUserId,
  });

  Future<void> respondToInvitation({
    required String invitationId,
    required String action, // 'accept' or 'reject'
    String? token,
    String? callerUserId,
  });

  Future<void> cancelInvitation({
    required String invitationId,
    String? callerUserId,
  });

  Future<SendInvitationResult> resendInvitation({
    required String invitationId,
    int expiresInDays = 7,
    String? callerUserId,
  });

  Future<void> updateMemberPermissions({
    required String businessId,
    required String memberId,
    required String accessLevel,
    required List<String> permissions,
    String? role,
    String? callerUserId,
  });

  Future<void> removeBusinessMember({
    required String businessId,
    required String memberId,
    String? callerUserId,
  });
}
