import 'package:equatable/equatable.dart';

class SearchableUserEntity extends Equatable {
  final String id;
  final String name;
  final String email;
  final String? avatarUrl;
  final bool isExistingMember;
  final bool hasPendingInvitation;

  const SearchableUserEntity({
    required this.id,
    required this.name,
    required this.email,
    this.avatarUrl,
    this.isExistingMember = false,
    this.hasPendingInvitation = false,
  });

  bool get canBeSelected => !isExistingMember && !hasPendingInvitation;

  @override
  List<Object?> get props => [
    id,
    name,
    email,
    avatarUrl,
    isExistingMember,
    hasPendingInvitation,
  ];
}

class BusinessInvitationEntity extends Equatable {
  final String id;
  final String businessId;
  final String businessName;
  final String businessType;
  final String? invitedUserId;
  final String? invitedUserName;
  final String? invitedUserAvatarUrl;
  final String invitedEmail;
  final String invitedBy;
  final String invitedByName;
  final String? invitedByEmail;
  final String role;
  final String accessLevel; // 'full' or 'custom'
  final List<String> permissions;
  final String status; // 'pending', 'accepted', 'rejected', 'expired', 'cancelled'
  final DateTime expiresAt;
  final DateTime? acceptedAt;
  final String emailDeliveryStatus;
  final String? emailDeliveryError;
  final DateTime createdAt;

  const BusinessInvitationEntity({
    required this.id,
    required this.businessId,
    required this.businessName,
    this.businessType = '',
    this.invitedUserId,
    this.invitedUserName,
    this.invitedUserAvatarUrl,
    required this.invitedEmail,
    required this.invitedBy,
    required this.invitedByName,
    this.invitedByEmail,
    required this.role,
    required this.accessLevel,
    required this.permissions,
    required this.status,
    required this.expiresAt,
    this.acceptedAt,
    this.emailDeliveryStatus = 'pending',
    this.emailDeliveryError,
    required this.createdAt,
  });

  bool get isPending => status.toLowerCase() == 'pending' && !isExpired;

  bool get isExpired =>
      status.toLowerCase() == 'expired' ||
      (status.toLowerCase() == 'pending' &&
          expiresAt.isBefore(DateTime.now()));

  bool get isFullAccess =>
      accessLevel.toLowerCase() == 'full' ||
      accessLevel.toLowerCase() == 'full_access';

  String get displayAccessLevel =>
      isFullAccess ? 'Full Access' : 'Custom Access';

  String get displayStatus {
    if (isExpired && status.toLowerCase() == 'pending') return 'Expired';
    final s = status.toLowerCase();
    if (s.isEmpty) return 'Pending';
    return '${s[0].toUpperCase()}${s.substring(1)}';
  }

  @override
  List<Object?> get props => [
    id,
    businessId,
    businessName,
    businessType,
    invitedUserId,
    invitedUserName,
    invitedUserAvatarUrl,
    invitedEmail,
    invitedBy,
    invitedByName,
    invitedByEmail,
    role,
    accessLevel,
    permissions,
    status,
    expiresAt,
    acceptedAt,
    emailDeliveryStatus,
    emailDeliveryError,
    createdAt,
  ];
}
