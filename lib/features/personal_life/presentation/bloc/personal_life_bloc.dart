import 'package:bizos/features/personal_life/domain/usecases/get_personal_life_overview_usecase.dart';
import 'package:bizos/features/personal_life/domain/usecases/manage_diary_entries_usecase.dart';
import 'package:bizos/features/personal_life/domain/usecases/manage_habits_usecase.dart';
import 'package:bizos/features/personal_life/domain/usecases/manage_personal_preferences_usecase.dart';
import 'package:bizos/features/personal_life/domain/usecases/manage_time_marks_usecase.dart';
import 'package:bizos/features/personal_life/domain/usecases/manage_water_intake_usecase.dart';
import 'package:bizos/features/personal_life/presentation/bloc/personal_life_event.dart';
import 'package:bizos/features/personal_life/presentation/bloc/personal_life_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PersonalLifeBloc extends Bloc<PersonalLifeEvent, PersonalLifeState> {
  final GetPersonalLifeOverviewUseCase getOverviewUseCase;
  final ManageHabitsUseCase manageHabitsUseCase;
  final ManageWaterIntakeUseCase manageWaterIntakeUseCase;
  final ManageDiaryEntriesUseCase manageDiaryEntriesUseCase;
  final ManageTimeMarksUseCase manageTimeMarksUseCase;
  final ManagePersonalPreferencesUseCase managePreferencesUseCase;

  PersonalLifeBloc({
    required this.getOverviewUseCase,
    required this.manageHabitsUseCase,
    required this.manageWaterIntakeUseCase,
    required this.manageDiaryEntriesUseCase,
    required this.manageTimeMarksUseCase,
    required this.managePreferencesUseCase,
  }) : super(const PersonalLifeInitial()) {
    on<LoadPersonalLifeEvent>(_onLoadOverview);
    on<ToggleHabitEvent>(_onToggleHabit);
    on<AddHabitEvent>(_onAddHabit);
    on<DeleteHabitEvent>(_onDeleteHabit);
    on<AddWaterIntakeEvent>(_onAddWaterIntake);
    on<RemoveWaterLogEvent>(_onRemoveWaterLog);
    on<UpdateWaterGoalEvent>(_onUpdateWaterGoal);
    on<AddDiaryEntryEvent>(_onAddDiaryEntry);
    on<DeleteDiaryEntryEvent>(_onDeleteDiaryEntry);
    on<AddTimeMarkEvent>(_onAddTimeMark);
    on<DeleteTimeMarkEvent>(_onDeleteTimeMark);
    on<CheckInStreakEvent>(_onCheckInStreak);
    on<UpdateFocusTaskLimitEvent>(_onUpdateFocusLimit);
  }

  Future<void> _onLoadOverview(
    LoadPersonalLifeEvent event,
    Emitter<PersonalLifeState> emit,
  ) async {
    if (state is PersonalLifeInitial) {
      emit(const PersonalLifeLoading());
    }
    try {
      final overview = await getOverviewUseCase();
      emit(PersonalLifeLoaded(overview));
    } catch (e) {
      emit(PersonalLifeError(e.toString()));
    }
  }

  Future<void> _onToggleHabit(
    ToggleHabitEvent event,
    Emitter<PersonalLifeState> emit,
  ) async {
    try {
      final updated = await manageHabitsUseCase.toggle(event.habitId);
      emit(PersonalLifeLoaded(updated));
    } catch (e) {
      emit(PersonalLifeError(e.toString()));
    }
  }

  Future<void> _onAddHabit(
    AddHabitEvent event,
    Emitter<PersonalLifeState> emit,
  ) async {
    try {
      final updated = await manageHabitsUseCase.add(
        title: event.title,
        category: event.category,
        targetLabel: event.targetLabel,
      );
      emit(PersonalLifeLoaded(updated));
    } catch (e) {
      emit(PersonalLifeError(e.toString()));
    }
  }

  Future<void> _onDeleteHabit(
    DeleteHabitEvent event,
    Emitter<PersonalLifeState> emit,
  ) async {
    try {
      final updated = await manageHabitsUseCase.delete(event.habitId);
      emit(PersonalLifeLoaded(updated));
    } catch (e) {
      emit(PersonalLifeError(e.toString()));
    }
  }

  Future<void> _onAddWaterIntake(
    AddWaterIntakeEvent event,
    Emitter<PersonalLifeState> emit,
  ) async {
    try {
      final updated = await manageWaterIntakeUseCase.addWater(
        amountMl: event.amountMl,
        label: event.label,
      );
      emit(PersonalLifeLoaded(updated));
    } catch (e) {
      emit(PersonalLifeError(e.toString()));
    }
  }

  Future<void> _onRemoveWaterLog(
    RemoveWaterLogEvent event,
    Emitter<PersonalLifeState> emit,
  ) async {
    try {
      final updated = await manageWaterIntakeUseCase.removeLog(event.logId);
      emit(PersonalLifeLoaded(updated));
    } catch (e) {
      emit(PersonalLifeError(e.toString()));
    }
  }

  Future<void> _onUpdateWaterGoal(
    UpdateWaterGoalEvent event,
    Emitter<PersonalLifeState> emit,
  ) async {
    try {
      final updated = await manageWaterIntakeUseCase.updateGoal(event.goalMl);
      emit(PersonalLifeLoaded(updated));
    } catch (e) {
      emit(PersonalLifeError(e.toString()));
    }
  }

  Future<void> _onAddDiaryEntry(
    AddDiaryEntryEvent event,
    Emitter<PersonalLifeState> emit,
  ) async {
    try {
      final updated = await manageDiaryEntriesUseCase.add(
        title: event.title,
        content: event.content,
        mood: event.mood,
      );
      emit(PersonalLifeLoaded(updated));
    } catch (e) {
      emit(PersonalLifeError(e.toString()));
    }
  }

  Future<void> _onDeleteDiaryEntry(
    DeleteDiaryEntryEvent event,
    Emitter<PersonalLifeState> emit,
  ) async {
    try {
      final updated = await manageDiaryEntriesUseCase.delete(event.entryId);
      emit(PersonalLifeLoaded(updated));
    } catch (e) {
      emit(PersonalLifeError(e.toString()));
    }
  }

  Future<void> _onAddTimeMark(
    AddTimeMarkEvent event,
    Emitter<PersonalLifeState> emit,
  ) async {
    try {
      final updated = await manageTimeMarksUseCase.add(
        title: event.title,
        category: event.category,
        note: event.note,
      );
      emit(PersonalLifeLoaded(updated));
    } catch (e) {
      emit(PersonalLifeError(e.toString()));
    }
  }

  Future<void> _onDeleteTimeMark(
    DeleteTimeMarkEvent event,
    Emitter<PersonalLifeState> emit,
  ) async {
    try {
      final updated = await manageTimeMarksUseCase.delete(event.timeMarkId);
      emit(PersonalLifeLoaded(updated));
    } catch (e) {
      emit(PersonalLifeError(e.toString()));
    }
  }

  Future<void> _onCheckInStreak(
    CheckInStreakEvent event,
    Emitter<PersonalLifeState> emit,
  ) async {
    try {
      final updated = await managePreferencesUseCase.checkInStreak();
      emit(PersonalLifeLoaded(updated));
    } catch (e) {
      emit(PersonalLifeError(e.toString()));
    }
  }

  Future<void> _onUpdateFocusLimit(
    UpdateFocusTaskLimitEvent event,
    Emitter<PersonalLifeState> emit,
  ) async {
    try {
      final updated = await managePreferencesUseCase.updateFocusLimit(
        event.limit,
      );
      emit(PersonalLifeLoaded(updated));
    } catch (e) {
      emit(PersonalLifeError(e.toString()));
    }
  }
}
