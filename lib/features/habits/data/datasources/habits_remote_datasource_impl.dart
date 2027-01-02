import 'package:bizos/core/exceptions/auth_exceptions.dart';
import 'package:bizos/features/habits/data/datasources/habits_remote_datasource.dart';
import 'package:bizos/features/habits/data/models/personal_habit_model.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HabitsRemoteDataSourceImpl implements HabitsRemoteDataSource {
  final SupabaseClient supabaseClient;

  const HabitsRemoteDataSourceImpl({required this.supabaseClient});

  Future<void> _ensureAuthenticatedOwner(String ownerId) async {
    if (ownerId.trim().isEmpty) {
      throw ServerException('User session is required to access habits.');
    }
    final session = supabaseClient.auth.currentSession;
    if (session == null) {
      throw ServerException('Please sign in again to sync your habits.');
    }
  }

  @override
  Future<List<PersonalHabitModel>> fetchHabits(String ownerId) async {
    await _ensureAuthenticatedOwner(ownerId);
    try {
      final response = await supabaseClient
          .from('personal_habits')
          .select()
          .eq('owner_id', ownerId)
          .order('created_at', ascending: true);

      final rows = response as List<dynamic>? ?? const [];
      return rows
          .map(
            (row) => PersonalHabitModel.fromJson(
              Map<String, dynamic>.from(row as Map),
            ),
          )
          .toList();
    } on PostgrestException catch (e) {
      throw ServerException('Unable to load habits: ${e.message}');
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException('Failed to load habits: $e');
    }
  }

  @override
  Future<List<PersonalHabitCompletionModel>> fetchCompletions(
    String ownerId,
  ) async {
    await _ensureAuthenticatedOwner(ownerId);
    try {
      final cutoff = DateTime.now().subtract(const Duration(days: 400));
      final cutoffStr = DateFormat('yyyy-MM-dd').format(cutoff);
      final response = await supabaseClient
          .from('personal_habit_completions')
          .select()
          .eq('owner_id', ownerId)
          .gte('completed_on', cutoffStr)
          .order('completed_on', ascending: false);

      final rows = response as List<dynamic>? ?? const [];
      return rows
          .map(
            (row) => PersonalHabitCompletionModel.fromJson(
              Map<String, dynamic>.from(row as Map),
            ),
          )
          .toList();
    } on PostgrestException catch (e) {
      throw ServerException('Unable to load habit activity: ${e.message}');
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException('Failed to load habit activity: $e');
    }
  }

  @override
  Future<PersonalHabitModel> createHabit(PersonalHabitModel draft) async {
    await _ensureAuthenticatedOwner(draft.ownerId);
    final trimmedName = draft.name.trim();
    if (trimmedName.isEmpty) {
      throw ServerException('Habit name cannot be empty.');
    }

    try {
      final insertData = draft.toInsertJson();
      final response = await supabaseClient
          .from('personal_habits')
          .insert(insertData)
          .select()
          .single();

      return PersonalHabitModel.fromJson(Map<String, dynamic>.from(response));
    } on PostgrestException catch (e) {
      throw ServerException('Could not create habit: ${e.message}');
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException('Failed to create habit: $e');
    }
  }

  @override
  Future<PersonalHabitModel> updateHabit(PersonalHabitModel habit) async {
    await _ensureAuthenticatedOwner(habit.ownerId);
    final trimmedName = habit.name.trim();
    if (trimmedName.isEmpty) {
      throw ServerException('Habit name cannot be empty.');
    }

    try {
      final payload = habit.toInsertJson()..remove('owner_id');
      final response = await supabaseClient
          .from('personal_habits')
          .update(payload)
          .eq('id', habit.id)
          .eq('owner_id', habit.ownerId)
          .select()
          .single();

      return PersonalHabitModel.fromJson(Map<String, dynamic>.from(response));
    } on PostgrestException catch (e) {
      throw ServerException('Could not update habit: ${e.message}');
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException('Failed to update habit: $e');
    }
  }

  @override
  Future<bool> toggleCompletion({
    required String habitId,
    required String ownerId,
    required DateTime completedOn,
  }) async {
    await _ensureAuthenticatedOwner(ownerId);
    final dateStr = DateFormat('yyyy-MM-dd').format(completedOn);

    try {
      final rpcResult = await supabaseClient.rpc(
        'toggle_personal_habit_completion',
        params: {'p_habit_id': habitId, 'p_completed_on': dateStr},
      );

      if (rpcResult is Map) {
        return rpcResult['is_completed'] == true;
      }
      return true;
    } on PostgrestException catch (e) {
      throw ServerException('Could not update completion: ${e.message}');
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException('Failed to toggle habit completion: $e');
    }
  }

  @override
  Future<void> deleteHabit({
    required String habitId,
    required String ownerId,
  }) async {
    await _ensureAuthenticatedOwner(ownerId);
    if (habitId.trim().isEmpty) {
      throw ServerException('Invalid habit selected for deletion.');
    }

    try {
      final deletedRows = await supabaseClient
          .from('personal_habits')
          .delete()
          .eq('id', habitId)
          .eq('owner_id', ownerId)
          .select('id');

      final rows = deletedRows as List<dynamic>? ?? const [];
      if (rows.isEmpty) {
        throw ServerException('Habit not found or already deleted.');
      }
    } on PostgrestException catch (e) {
      if (e.message.contains('HABIT_LEVEL_LOCKED')) {
        throw ServerException(
          'Only Level 1 (Starter) habits under 300 XP can be deleted.',
        );
      }
      throw ServerException('Could not delete habit: ${e.message}');
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException('Failed to delete habit: $e');
    }
  }
}
