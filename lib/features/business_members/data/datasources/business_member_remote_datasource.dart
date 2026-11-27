import 'package:bizos/core/utils/app_logger.dart';
import 'package:bizos/features/business_members/data/models/business_invitation_model.dart';
import 'package:bizos/features/business_members/data/models/business_member_model.dart';
import 'package:bizos/features/business_members/domain/repositories/business_member_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class BusinessMemberRemoteDatasource {
  Future<List<SearchableUserModel>> searchUsersForInvitation({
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

  Future<List<BusinessInvitationModel>> getMyPendingInvitations({
    String? callerUserId,
  });

  Future<void> respondToInvitation({
    required String invitationId,
    required String action,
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

class BusinessMemberRemoteDatasourceImpl
    implements BusinessMemberRemoteDatasource {
  final SupabaseClient supabaseClient;

  BusinessMemberRemoteDatasourceImpl({required this.supabaseClient});

  String _normalizeAccessLevel(String level) {
    final lower = level.trim().toLowerCase();
    if (lower == 'full' || lower == 'full_access') return 'full_access';
    return 'custom_access';
  }

  String _normalizeRole(String role) {
    final lower = role.trim().toLowerCase();
    if (lower == 'admin' || lower == 'manager') return 'admin';
    if (lower == 'staff') return 'staff';
    return 'member';
  }

  String _cleanError(Object error) {
    if (error is PostgrestException) {
      return error.message;
    }
    var text = error.toString().trim();
    while (text.startsWith('Exception: ')) {
      text = text.substring(11).trim();
    }
    return text;
  }

  @override
  Future<List<SearchableUserModel>> searchUsersForInvitation({
    required String businessId,
    required String query,
    int limit = 20,
    int offset = 0,
    String? callerUserId,
  }) async {
    try {
      final response = await supabaseClient.rpc(
        'search_users_for_invitation',
        params: {
          'p_business_id': businessId,
          'p_query': query.trim(),
          'p_limit': limit,
          'p_offset': offset,
          'p_caller_user_id': callerUserId,
        },
      );

      if (response is List) {
        return response
            .whereType<Map>()
            .map(
              (row) => SearchableUserModel.fromJson(
                Map<String, dynamic>.from(row),
              ),
            )
            .toList();
      }
      return [];
    } catch (e) {
      AppLogger.error('Error searching users for invitation: $e');
      throw Exception(_cleanError(e));
    }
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
    try {
      final rpcResult = await supabaseClient.rpc(
        'send_business_invitation',
        params: {
          'p_business_id': businessId,
          'p_invited_user_id': invitedUserId,
          'p_invited_email': invitedEmail.trim().toLowerCase(),
          'p_role': _normalizeRole(role),
          'p_access_level': _normalizeAccessLevel(accessLevel),
          'p_permissions': permissions,
          'p_expires_in_days': expiresInDays,
          'p_caller_user_id': callerUserId,
        },
      );

      final resultMap = rpcResult is Map
          ? Map<String, dynamic>.from(rpcResult)
          : <String, dynamic>{};
      final invitationId = (resultMap['invitation_id'] ?? '').toString();
      final status = (resultMap['status'] ?? 'pending').toString();

      // Trigger email notification via Edge Function (graceful fallback if email provider not yet configured)
      bool emailSent = false;
      String emailDeliveryStatus = 'pending';
      String? emailMessage;

      if (invitationId.isNotEmpty) {
        try {
          final fnRes = await supabaseClient.functions.invoke(
            'send-business-invitation',
            body: {
              'invitation_id': invitationId,
              'caller_user_id': callerUserId,
            },
          );
          if (fnRes.data is Map) {
            final data = Map<String, dynamic>.from(fnRes.data as Map);
            emailSent = data['emailSent'] == true;
            emailDeliveryStatus =
                (data['status'] ?? 'pending').toString();
            emailMessage = data['message']?.toString();
          }
        } catch (emailErr) {
          AppLogger.warning(
            'In-app invitation created, but email Edge Function reported: $emailErr',
          );
          emailDeliveryStatus = 'in_app_only';
        }
      }

      return SendInvitationResult(
        invitationId: invitationId,
        status: status,
        emailSent: emailSent,
        emailDeliveryStatus: emailDeliveryStatus,
        message: emailMessage,
      );
    } catch (e) {
      AppLogger.error('Error sending business invitation: $e');
      throw Exception(_cleanError(e));
    }
  }

  @override
  Future<BusinessMembersAndInvitationsData> getBusinessMembersAndInvitations({
    required String businessId,
    String? callerUserId,
  }) async {
    try {
      final response = await supabaseClient.rpc(
        'get_business_members_and_invitations',
        params: {
          'p_business_id': businessId,
          'p_caller_user_id': callerUserId,
        },
      );

      final dataMap = response is Map
          ? Map<String, dynamic>.from(response)
          : <String, dynamic>{};

      final rawMembers = dataMap['members'];
      final rawInvitations = dataMap['invitations'];

      final members = <BusinessMemberModel>[];
      if (rawMembers is List) {
        for (final item in rawMembers) {
          if (item is Map) {
            members.add(
              BusinessMemberModel.fromJson(Map<String, dynamic>.from(item)),
            );
          }
        }
      }

      final invitations = <BusinessInvitationModel>[];
      if (rawInvitations is List) {
        for (final item in rawInvitations) {
          if (item is Map) {
            invitations.add(
              BusinessInvitationModel.fromJson(
                Map<String, dynamic>.from(item),
                fallbackBusinessId: businessId,
              ),
            );
          }
        }
      }

      return BusinessMembersAndInvitationsData(
        members: members,
        invitations: invitations,
      );
    } catch (e) {
      AppLogger.error('Error fetching business members & invitations: $e');
      throw Exception(_cleanError(e));
    }
  }

  @override
  Future<List<BusinessInvitationModel>> getMyPendingInvitations({
    String? callerUserId,
  }) async {
    try {
      final response = await supabaseClient.rpc(
        'get_my_pending_invitations',
        params: {'p_caller_user_id': callerUserId},
      );

      if (response is List) {
        return response
            .whereType<Map>()
            .map(
              (item) => BusinessInvitationModel.fromJson(
                Map<String, dynamic>.from(item),
              ),
            )
            .toList();
      }
      return [];
    } catch (e) {
      AppLogger.error('Error fetching pending invitations: $e');
      throw Exception(_cleanError(e));
    }
  }

  @override
  Future<void> respondToInvitation({
    required String invitationId,
    required String action,
    String? token,
    String? callerUserId,
  }) async {
    try {
      await supabaseClient.rpc(
        'respond_to_business_invitation',
        params: {
          'p_invitation_id': invitationId,
          'p_action': action,
          'p_token': token,
          'p_caller_user_id': callerUserId,
        },
      );
    } catch (e) {
      AppLogger.error('Error responding to invitation: $e');
      throw Exception(_cleanError(e));
    }
  }

  @override
  Future<void> cancelInvitation({
    required String invitationId,
    String? callerUserId,
  }) async {
    try {
      await supabaseClient.rpc(
        'cancel_business_invitation',
        params: {
          'p_invitation_id': invitationId,
          'p_caller_user_id': callerUserId,
        },
      );
    } catch (e) {
      AppLogger.error('Error cancelling invitation: $e');
      throw Exception(_cleanError(e));
    }
  }

  @override
  Future<SendInvitationResult> resendInvitation({
    required String invitationId,
    int expiresInDays = 7,
    String? callerUserId,
  }) async {
    try {
      final rpcResult = await supabaseClient.rpc(
        'resend_business_invitation',
        params: {
          'p_invitation_id': invitationId,
          'p_expires_in_days': expiresInDays,
          'p_caller_user_id': callerUserId,
        },
      );

      final resultMap = rpcResult is Map
          ? Map<String, dynamic>.from(rpcResult)
          : <String, dynamic>{};
      final status = (resultMap['status'] ?? 'pending').toString();

      bool emailSent = false;
      String emailDeliveryStatus = 'pending';
      String? emailMessage;

      try {
        final fnRes = await supabaseClient.functions.invoke(
          'send-business-invitation',
          body: {
            'invitation_id': invitationId,
            'caller_user_id': callerUserId,
          },
        );
        if (fnRes.data is Map) {
          final data = Map<String, dynamic>.from(fnRes.data as Map);
          emailSent = data['emailSent'] == true;
          emailDeliveryStatus = (data['status'] ?? 'pending').toString();
          emailMessage = data['message']?.toString();
        }
      } catch (emailErr) {
        AppLogger.warning(
          'Invitation expiration extended, but email Edge Function reported: $emailErr',
        );
        emailDeliveryStatus = 'in_app_only';
      }

      return SendInvitationResult(
        invitationId: invitationId,
        status: status,
        emailSent: emailSent,
        emailDeliveryStatus: emailDeliveryStatus,
        message: emailMessage,
      );
    } catch (e) {
      AppLogger.error('Error resending invitation: $e');
      throw Exception(_cleanError(e));
    }
  }

  @override
  Future<void> updateMemberPermissions({
    required String businessId,
    required String memberId,
    required String accessLevel,
    required List<String> permissions,
    String? role,
    String? callerUserId,
  }) async {
    try {
      await supabaseClient.rpc(
        'update_business_member_permissions',
        params: {
          'p_business_id': businessId,
          'p_member_id': memberId,
          'p_access_level': _normalizeAccessLevel(accessLevel),
          'p_permissions': permissions,
          'p_role': role != null ? _normalizeRole(role) : null,
          'p_caller_user_id': callerUserId,
        },
      );
    } catch (e) {
      AppLogger.error('Error updating member permissions: $e');
      throw Exception(_cleanError(e));
    }
  }

  @override
  Future<void> removeBusinessMember({
    required String businessId,
    required String memberId,
    String? callerUserId,
  }) async {
    try {
      await supabaseClient.rpc(
        'remove_business_member',
        params: {
          'p_business_id': businessId,
          'p_member_id': memberId,
          'p_caller_user_id': callerUserId,
        },
      );
    } catch (e) {
      AppLogger.error('Error removing business member: $e');
      throw Exception(_cleanError(e));
    }
  }
}
