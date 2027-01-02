import 'package:bizos/features/habits/domain/entities/personal_habit_entity.dart';
import 'package:bizos/features/habits/domain/repositories/habits_repository.dart';
import 'package:bizos/features/habits/domain/services/habit_analytics_calculator.dart';
import 'package:bizos/features/habits/presentation/bloc/habits_event.dart';
import 'package:bizos/features/habits/presentation/bloc/habits_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class HabitsBloc extends Bloc<HabitsEvent, HabitsState> {
  final HabitsRepository repository;

  HabitsBloc({required this.repository}) : super(const HabitsState()) {
    on<LoadHabitsDashboardEvent>(_onLoadDashboard);
    on<CreatePersonalHabitEvent>(_onCreateHabit);
    on<UpdatePersonalHabitEvent>(_onUpdateHabit);
    on<TogglePersonalHabitCompletionEvent>(_onToggleCompletion);
    on<DeletePersonalHabitEvent>(_onDeleteHabit);
  }

  Future<void> _onLoadDashboard(
    LoadHabitsDashboardEvent event,
    Emitter<HabitsState> emit,
  ) async {
    if (event.ownerId.trim().isEmpty) return;

    final shouldShowLoading =
        !event.silent &&
        (state.snapshot == null || state.ownerId != event.ownerId);

    if (shouldShowLoading) {
      emit(
        state.copyWith(
          status: HabitsStatus.loading,
          ownerId: event.ownerId,
          clearError: true,
          clearSuccess: true,
        ),
      );
    }

    try {
      final snapshot = await repository.loadDashboard(event.ownerId);
      emit(
        state.copyWith(
          status: HabitsStatus.loaded,
          ownerId: event.ownerId,
          snapshot: snapshot,
          clearError: true,
          clearSuccess: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: HabitsStatus.error,
          ownerId: event.ownerId,
          errorMessage: _cleanMessage(e),
          clearSuccess: true,
        ),
      );
    }
  }

  Future<void> _onCreateHabit(
    CreatePersonalHabitEvent event,
    Emitter<HabitsState> emit,
  ) async {
    emit(
      state.copyWith(
        status: HabitsStatus.submitting,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      await repository.createHabit(
        ownerId: event.ownerId,
        name: event.name,
        iconKey: event.iconKey,
        colorHex: event.colorHex,
        frequencyType: event.frequencyType,
        scheduledDays: event.scheduledDays,
        targetLabel: event.targetLabel,
        startDate: event.startDate,
      );

      final refreshed = await repository.loadDashboard(event.ownerId);
      emit(
        state.copyWith(
          status: HabitsStatus.loaded,
          ownerId: event.ownerId,
          snapshot: refreshed,
          actionSuccessMessage: 'Habit created! Stay consistent to level up.',
          clearError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: state.snapshot != null
              ? HabitsStatus.loaded
              : HabitsStatus.error,
          errorMessage: _cleanMessage(e),
          clearSuccess: true,
        ),
      );
    }
  }

  Future<void> _onUpdateHabit(
    UpdatePersonalHabitEvent event,
    Emitter<HabitsState> emit,
  ) async {
    emit(
      state.copyWith(
        status: HabitsStatus.submitting,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      await repository.updateHabit(
        habitId: event.habitId,
        ownerId: event.ownerId,
        name: event.name,
        iconKey: event.iconKey,
        colorHex: event.colorHex,
        frequencyType: event.frequencyType,
        scheduledDays: event.scheduledDays,
        targetLabel: event.targetLabel,
        startDate: event.startDate,
      );

      final refreshed = await repository.loadDashboard(event.ownerId);
      emit(
        state.copyWith(
          status: HabitsStatus.loaded,
          ownerId: event.ownerId,
          snapshot: refreshed,
          actionSuccessMessage: 'Habit updated successfully.',
          clearError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: state.snapshot != null
              ? HabitsStatus.loaded
              : HabitsStatus.error,
          errorMessage: _cleanMessage(e),
          clearSuccess: true,
        ),
      );
    }
  }

  Future<void> _onToggleCompletion(
    TogglePersonalHabitCompletionEvent event,
    Emitter<HabitsState> emit,
  ) async {
    if (state.togglingHabitIds.contains(event.habitId)) return;

    final targetDate = event.date ?? DateTime.now();
    final normalizedDate = DateTime(
      targetDate.year,
      targetDate.month,
      targetDate.day,
    );
    final dateKey = DateFormat('yyyy-MM-dd').format(normalizedDate);

    final previousSnapshot = state.snapshot;
    HabitsDashboardSnapshot? optimisticSnapshot;

    if (previousSnapshot != null) {
      final rawHabits = previousSnapshot.habits.map((h) => h.habit).toList();
      final currentCompletions = List<PersonalHabitCompletionEntity>.from(
        previousSnapshot.completions,
      );
      final existingIdx = currentCompletions.indexWhere(
        (c) => c.habitId == event.habitId && c.dateKey == dateKey,
      );
      if (existingIdx >= 0) {
        currentCompletions.removeAt(existingIdx);
      } else {
        final targetHabit = previousSnapshot.findHabit(event.habitId)?.habit;
        currentCompletions.insert(
          0,
          PersonalHabitCompletionEntity(
            id: 'optimistic-${event.habitId}-$dateKey',
            habitId: event.habitId,
            ownerId: event.ownerId,
            completedOn: normalizedDate,
            durationMinutes: targetHabit?.targetMinutes ?? 0,
            xpEarned: 50,
            createdAt: DateTime.now(),
          ),
        );
      }
      optimisticSnapshot = HabitAnalyticsCalculator.buildSnapshot(
        habits: rawHabits,
        completions: currentCompletions,
      );
    }

    emit(
      state.copyWith(
        snapshot: optimisticSnapshot ?? previousSnapshot,
        togglingHabitIds: {...state.togglingHabitIds, event.habitId},
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      await repository.toggleCompletion(
        habitId: event.habitId,
        ownerId: event.ownerId,
        date: normalizedDate,
      );
      final refreshed = await repository.loadDashboard(event.ownerId);
      final nextToggling = {...state.togglingHabitIds}..remove(event.habitId);
      emit(
        state.copyWith(
          status: HabitsStatus.loaded,
          snapshot: refreshed,
          togglingHabitIds: nextToggling,
          clearError: true,
        ),
      );
    } catch (e) {
      final nextToggling = {...state.togglingHabitIds}..remove(event.habitId);
      emit(
        state.copyWith(
          status: HabitsStatus.loaded,
          snapshot: previousSnapshot,
          togglingHabitIds: nextToggling,
          errorMessage: _cleanMessage(e),
        ),
      );
    }
  }

  Future<void> _onDeleteHabit(
    DeletePersonalHabitEvent event,
    Emitter<HabitsState> emit,
  ) async {
    final targetStats = state.snapshot?.findHabit(event.habitId);
    if (targetStats != null && !targetStats.canDelete) {
      emit(
        state.copyWith(
          errorMessage:
              'Only Level 1 (Starter) habits under 300 XP can be deleted.',
          clearSuccess: true,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: HabitsStatus.submitting,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      await repository.deleteHabit(
        habitId: event.habitId,
        ownerId: event.ownerId,
      );
      final refreshed = await repository.loadDashboard(event.ownerId);
      emit(
        state.copyWith(
          status: HabitsStatus.loaded,
          ownerId: event.ownerId,
          snapshot: refreshed,
          actionSuccessMessage: 'Habit deleted successfully.',
          clearError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: state.snapshot != null
              ? HabitsStatus.loaded
              : HabitsStatus.error,
          errorMessage: _cleanMessage(e),
          clearSuccess: true,
        ),
      );
    }
  }

  String _cleanMessage(Object error) {
    return error
        .toString()
        .replaceFirst('ServerException: ', '')
        .replaceFirst('Exception: ', '')
        .trim();
  }
}
