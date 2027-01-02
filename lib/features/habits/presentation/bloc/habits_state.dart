import 'package:bizos/features/habits/domain/entities/personal_habit_entity.dart';
import 'package:equatable/equatable.dart';

enum HabitsStatus { initial, loading, loaded, submitting, error }

class HabitsState extends Equatable {
  final HabitsStatus status;
  final String? ownerId;
  final HabitsDashboardSnapshot? snapshot;
  final Set<String> togglingHabitIds;
  final String? errorMessage;
  final String? actionSuccessMessage;

  const HabitsState({
    this.status = HabitsStatus.initial,
    this.ownerId,
    this.snapshot,
    this.togglingHabitIds = const {},
    this.errorMessage,
    this.actionSuccessMessage,
  });

  HabitsState copyWith({
    HabitsStatus? status,
    String? ownerId,
    HabitsDashboardSnapshot? snapshot,
    Set<String>? togglingHabitIds,
    String? errorMessage,
    bool clearError = false,
    String? actionSuccessMessage,
    bool clearSuccess = false,
  }) {
    return HabitsState(
      status: status ?? this.status,
      ownerId: ownerId ?? this.ownerId,
      snapshot: snapshot ?? this.snapshot,
      togglingHabitIds: togglingHabitIds ?? this.togglingHabitIds,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      actionSuccessMessage: clearSuccess
          ? null
          : (actionSuccessMessage ?? this.actionSuccessMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    ownerId,
    snapshot,
    togglingHabitIds,
    errorMessage,
    actionSuccessMessage,
  ];
}
