import 'package:equatable/equatable.dart';

class BusinessMemberEntity extends Equatable {
  final String id;
  final String businessId;
  final String userId;
  final String userName;
  final String userEmail;
  final String? avatarUrl;
  final String role; // 'owner', 'admin', 'manager', 'staff', 'member'
  final String accessLevel; // 'full' or 'custom'
  final String status; // 'active', 'suspended', 'removed'
  final String? invitedBy;
  final String? invitedByName;
  final DateTime joinedAt;
  final bool isPrimaryOwner;
  final List<String> permissions;

  const BusinessMemberEntity({
    required this.id,
    required this.businessId,
    required this.userId,
    required this.userName,
    required this.userEmail,
    this.avatarUrl,
    required this.role,
    required this.accessLevel,
    required this.status,
    this.invitedBy,
    this.invitedByName,
    required this.joinedAt,
    required this.isPrimaryOwner,
    required this.permissions,
  });

  bool get isFullAccess =>
      isPrimaryOwner ||
      role.toLowerCase() == 'owner' ||
      accessLevel.toLowerCase() == 'full' ||
      accessLevel.toLowerCase() == 'full_access';

  String get displayRole {
    if (isPrimaryOwner) return 'Primary Owner';
    switch (role.toLowerCase()) {
      case 'owner':
        return 'Owner';
      case 'admin':
        return 'Admin';
      case 'manager':
        return 'Manager';
      case 'staff':
        return 'Staff';
      default:
        return 'Member';
    }
  }

  String get displayAccessLevel =>
      isFullAccess ? 'Full Access' : 'Custom Access';

  @override
  List<Object?> get props => [
    id,
    businessId,
    userId,
    userName,
    userEmail,
    avatarUrl,
    role,
    accessLevel,
    status,
    invitedBy,
    invitedByName,
    joinedAt,
    isPrimaryOwner,
    permissions,
  ];
}
