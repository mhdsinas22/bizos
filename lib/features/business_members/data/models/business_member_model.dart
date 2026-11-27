import 'package:bizos/features/business_members/domain/entities/business_member_entity.dart';

class BusinessMemberModel extends BusinessMemberEntity {
  const BusinessMemberModel({
    required super.id,
    required super.businessId,
    required super.userId,
    required super.userName,
    required super.userEmail,
    super.avatarUrl,
    required super.role,
    required super.accessLevel,
    required super.status,
    super.invitedBy,
    super.invitedByName,
    required super.joinedAt,
    required super.isPrimaryOwner,
    required super.permissions,
  });

  factory BusinessMemberModel.fromJson(Map<String, dynamic> json) {
    final rawPerms = json['permissions'];
    final permsList = <String>[];
    if (rawPerms is List) {
      for (final p in rawPerms) {
        if (p != null) permsList.add(p.toString());
      }
    }

    return BusinessMemberModel(
      id: (json['id'] ?? '').toString(),
      businessId: (json['business_id'] ?? '').toString(),
      userId: (json['user_id'] ?? '').toString(),
      userName: (json['user_name'] ?? json['name'] ?? 'Unknown User')
          .toString(),
      userEmail: (json['user_email'] ?? json['email'] ?? '').toString(),
      avatarUrl: json['avatar_url'] as String?,
      role: (json['role'] ?? 'member').toString(),
      accessLevel: (json['access_level'] ?? 'custom').toString(),
      status: (json['status'] ?? 'active').toString(),
      invitedBy: json['invited_by']?.toString(),
      invitedByName: json['invited_by_name']?.toString(),
      joinedAt: json['joined_at'] != null
          ? DateTime.tryParse(json['joined_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
      isPrimaryOwner: json['is_primary_owner'] == true,
      permissions: permsList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'business_id': businessId,
      'user_id': userId,
      'user_name': userName,
      'user_email': userEmail,
      'avatar_url': avatarUrl,
      'role': role,
      'access_level': accessLevel,
      'status': status,
      'invited_by': invitedBy,
      'invited_by_name': invitedByName,
      'joined_at': joinedAt.toIso8601String(),
      'is_primary_owner': isPrimaryOwner,
      'permissions': permissions,
    };
  }
}
