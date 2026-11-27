import 'package:bizos/features/business/data/models/business_model.dart';
import 'package:bizos/features/business/data/datasources/business_remote_datasource.dart';
import 'package:bizos/core/utils/app_logger.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class BusinessRemoteDatasourceImpl implements BusinessRemoteDatasource {
  final SupabaseClient supabaseClient;

  BusinessRemoteDatasourceImpl({required this.supabaseClient});

  @override
  Future<List<BusinessModel>> getBusinesses(String userStringId) async {
    AppLogger.warning("Repository Owner Id: $userStringId");
    if (userStringId.trim().isEmpty) return [];

    final uuidRegex = RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    );
    final isUuid = uuidRegex.hasMatch(userStringId.trim());

    // 1. Resolve user profile (support both UUID and auth_user_id username)
    final userQuery = supabaseClient.from('users').select();
    final userResponse = isUuid
        ? await userQuery.eq('auth_user_id', userStringId.trim()).maybeSingle()
        : await userQuery
              .eq('auth_user_id', userStringId.trim().toLowerCase())
              .maybeSingle();

    if (userResponse == null) return [];

    final String userUuid = userResponse['id'] as String;
    final String role = (userResponse['role'] as String).toLowerCase();

    final Map<String, Map<String, dynamic>> businessesById = {};
    final Set<String> memberBusinessIds = {};
    final Set<String> revokedBusinessIds = {};

    // 1. Fetch businesses directly owned by this user
    if (role == 'owner') {
      final ownedData = await supabaseClient
          .from('businesses')
          .select()
          .eq('owner_id', userUuid);
      for (final row in (ownedData as List<dynamic>)) {
        final map = Map<String, dynamic>.from(row as Map);
        businessesById[map['id'] as String] = map;
      }
    }

    // 2. Fetch active memberships from business_members (supports both owners invited to other businesses and staff)
    try {
      final memberRows = await supabaseClient
          .from('business_members')
          .select('business_id, status')
          .eq('user_id', userUuid);
      for (final row in (memberRows as List<dynamic>)) {
        final bId = row['business_id']?.toString() ?? '';
        final status = row['status']?.toString() ?? '';
        if (bId.isEmpty) continue;
        if (status == 'active') {
          memberBusinessIds.add(bId);
        } else if (status == 'removed' || status == 'inactive') {
          revokedBusinessIds.add(bId);
        }
      }
    } catch (_) {}

    // 3. Also check legacy staff_businesses table (excluding explicitly removed memberships)
    try {
      final assignedResponse = await supabaseClient
          .from('staff_businesses')
          .select('business_id')
          .eq('staff_id', userUuid);
      for (final row in (assignedResponse as List<dynamic>)) {
        final bId = row['business_id']?.toString() ?? '';
        if (bId.isNotEmpty && !revokedBusinessIds.contains(bId)) {
          memberBusinessIds.add(bId);
        }
      }
    } catch (_) {}

    final missingIds = memberBusinessIds
        .where((id) => !businessesById.containsKey(id))
        .toList();

    if (missingIds.isNotEmpty) {
      final memberBusinesses = await supabaseClient
          .from('businesses')
          .select()
          .inFilter('id', missingIds);
      for (final row in (memberBusinesses as List<dynamic>)) {
        final map = Map<String, dynamic>.from(row as Map);
        businessesById[map['id'] as String] = map;
      }
    }

    return businessesById.values.map((row) {
      return BusinessModel(
        id: row['id'] as String,
        name: (row['business_name'] as String?) ?? '',
        type: (row['business_type'] as String?) ?? '',
        phone: (row['phone_number'] as String?) ?? '',
        address: (row['address'] as String?) ?? '',
        notes: (row['notes'] as String?) ?? '',
        ownerId: (row['owner_id'] as String?) ?? userStringId,
        showInDashboard: (row['show_in_dashboard'] as bool?) ?? true,
      );
    }).toList();
  }

  @override
  Future<void> createBusiness(BusinessModel business) async {
    // 1. Resolve owner's UUID
    final ownerResponse = await supabaseClient
        .from('users')
        .select('id')
        .eq('auth_user_id', supabaseClient.auth.currentUser!.id)
        .maybeSingle();

    if (ownerResponse == null) {
      AppLogger.error("Owner not found in database. ${business.ownerId}");
      throw Exception('Owner not found in database.');
    }

    final ownerUuid = ownerResponse['id'] as String;

    await supabaseClient.from('businesses').insert({
      'id': business.id,
      'business_name': business.name,
      'business_type': business.type,
      'phone_number': business.phone,
      'address': business.address,
      'notes': business.notes,
      'owner_id': ownerUuid,
      'show_in_dashboard': business.showInDashboard,
    });

    // 2. Automatically grant permissions to all existing staff members belonging to this owner for this business
    final staffList = await supabaseClient
        .from('users')
        .select('id')
        .eq('role', 'Staff')
        .eq('owner_id', ownerUuid);

    if (staffList.isNotEmpty) {
      final permInserts = staffList
          .map(
            (staff) => {
              'id': const Uuid().v4(),
              'user_id': staff['id'],
              'business_id': business.id,
              'can_view_tasks': true,
              'can_add_tasks': true,
              'can_view_accounts': false,
            },
          )
          .toList();

      await supabaseClient.from('staff_permissions').insert(permInserts);
    }
  }

  @override
  Future<void> updateBusiness(BusinessModel business) async {
    await supabaseClient
        .from('businesses')
        .update({
          'business_name': business.name,
          'business_type': business.type,
          'phone_number': business.phone,
          'address': business.address,
          'notes': business.notes,
          'show_in_dashboard': business.showInDashboard,
        })
        .eq('id', business.id);
  }

  @override
  Future<BusinessModel?> deleteBusiness(String id) async {
    final response = await supabaseClient
        .from('businesses')
        .select()
        .eq('id', id)
        .maybeSingle();

    // Manual cascade delete for robust DB independence
    await supabaseClient
        .from('staff_permissions')
        .delete()
        .eq('business_id', id);
    await supabaseClient.from('tasks').delete().eq('business_id', id);
    await supabaseClient.from('incomes').delete().eq('business_id', id);
    await supabaseClient.from('expenses').delete().eq('business_id', id);
    await supabaseClient.from('activities').delete().eq('business_id', id);

    await supabaseClient.from('businesses').delete().eq('id', id);

    return response != null ? BusinessModel.fromMap(response) : null;
  }
}
