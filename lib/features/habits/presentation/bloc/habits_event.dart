import 'package:bizos/features/habits/domain/entities/personal_habit_entity.dart';
import 'package:equatable/equatable.dart';

abstract class HabitsEvent extends Equatable {
  const HabitsEvent();

  @override
  List<Object?> get props => [];
}

class LoadHabitsDashboardEvent extends HabitsEvent {
  final String ownerId;
  final bool silent;

  const LoadHabitsDashboardEvent({required this.ownerId, this.silent = false});

  @override
  List<Object?> get props => [ownerId, silent];
}

class CreatePersonalHabitEvent extends HabitsEvent {
  final String ownerId;
  final String name;
  final String iconKey;
  final String colorHex;
  final HabitFrequencyType frequencyType;
  final List<int> scheduledDays;
  final String? targetLabel;
  final DateTime startDate;

  const CreatePersonalHabitEvent({
    required this.ownerId,
    required this.name,
    required this.iconKey,
    required this.colorHex,
    required this.frequencyType,
    required this.scheduledDays,
    this.targetLabel,
    required this.startDate,
  });

  @override
  List<Object?> get props => [
    ownerId,
    name,
    iconKey,
    colorHex,
    frequencyType,
    scheduledDays,
    targetLabel,
    startDate,
  ];
}

class UpdatePersonalHabitEvent extends HabitsEvent {
  final String habitId;
  final String ownerId;
  final String name;
  final String iconKey;
  final String colorHex;
  final HabitFrequencyType frequencyType;
  final List<int> scheduledDays;
  final String? targetLabel;
  final DateTime startDate;

  const UpdatePersonalHabitEvent({
    required this.habitId,
    required this.ownerId,
    required this.name,
    required this.iconKey,
    required this.colorHex,
    required this.frequencyType,
    required this.scheduledDays,
    this.targetLabel,
    required this.startDate,
  });

  @override
  List<Object?> get props => [
    habitId,
    ownerId,
    name,
    iconKey,
    colorHex,
    frequencyType,
    scheduledDays,
    targetLabel,
    startDate,
  ];
}

class TogglePersonalHabitCompletionEvent extends HabitsEvent {
  final String habitId;
  final String ownerId;
  final DateTime? date;

  const TogglePersonalHabitCompletionEvent({
    required this.habitId,
    required this.ownerId,
    this.date,
  });

  @override
  List<Object?> get props => [habitId, ownerId, date];
}

class DeletePersonalHabitEvent extends HabitsEvent {
  final String habitId;
  final String ownerId;

  const DeletePersonalHabitEvent({
    required this.habitId,
    required this.ownerId,
  });

  @override
  List<Object?> get props => [habitId, ownerId];
}
