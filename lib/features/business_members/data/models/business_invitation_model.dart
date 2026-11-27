import 'package:bizos/features/business_members/domain/entities/business_invitation_entity.dart';

class SearchableUserModel extends SearchableUserEntity {
  const SearchableUserModel({
    required super.id,
    required super.name,
    required super.email,
    super.avatarUrl,
    super.isExistingMember,
    super.hasPendingInvitation,
  });

  factory SearchableUserModel.fromJson(Map<String, dynamic> json) {
    return SearchableUserModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      avatarUrl: json['avatar_url'] as String?,
      isExistingMember: json['is_existing_member'] == true,
      hasPendingInvitation: json['has_pending_invitation'] == true,
    );
  }
}

class BusinessInvitationModel extends BusinessInvitationEntity {
  const BusinessInvitationModel({
    required super.id,
    required super.businessId,
    required super.businessName,
    super.businessType,
    super.invitedUserId,
    super.invitedUserName,
    super.invitedUserAvatarUrl,
    required super.invitedEmail,
    required super.invitedBy,
    required super.invitedByName,
    super.invitedByEmail,
    required super.role,
    required super.accessLevel,
    required super.permissions,
    required super.status,
    required super.expiresAt,
    super.acceptedAt,
    super.emailDeliveryStatus,
    super.emailDeliveryError,
    required super.createdAt,
  });

  factory BusinessInvitationModel.fromJson(
    Map<String, dynamic> json, {
    String? fallbackBusinessId,
    String? fallbackBusinessName,
  }) {
    final rawPerms = json['permissions'];
    final permsList = <String>[];
    if (rawPerms is List) {
      for (final p in rawPerms) {
        if (p != null) permsList.add(p.toString());
      }
    }

    return BusinessInvitationModel(
      id: (json['id'] ?? '').toString(),
      businessId:
          (json['business_id'] ?? fallbackBusinessId ?? '').toString(),
      businessName:
          (json['business_name'] ?? fallbackBusinessName ?? 'Business')
              .toString(),
      businessType: (json['business_type'] ?? '').toString(),
      invitedUserId: json['invited_user_id']?.toString(),
      invitedUserName: json['invited_user_name']?.toString(),
      invitedUserAvatarUrl: json['invited_user_avatar_url'] as String?,
      invitedEmail: (json['invited_email'] ?? '').toString(),
      invitedBy: (json['invited_by'] ?? '').toString(),
      invitedByName:
          (json['invited_by_name'] ?? 'Business Owner').toString(),
      invitedByEmail: json['invited_by_email']?.toString(),
      role: (json['role'] ?? 'member').toString(),
      accessLevel: (json['access_level'] ?? 'custom').toString(),
      permissions: permsList,
      status: (json['status'] ?? 'pending').toString(),
      expiresAt: json['expires_at'] != null
          ? DateTime.tryParse(json['expires_at'].toString()) ??
                DateTime.now().add(const Duration(days: 7))
          : DateTime.now().add(const Duration(days: 7)),
      acceptedAt: json['accepted_at'] != null
          ? DateTime.tryParse(json['accepted_at'].toString())
          : null,
      emailDeliveryStatus:
          (json['email_delivery_status'] ?? 'pending').toString(),
      emailDeliveryError: json['email_delivery_error']?.toString(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
