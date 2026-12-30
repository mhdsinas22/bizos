import 'package:bizos/features/personal_life/domain/entities/diary_entry_entity.dart';
import 'package:equatable/equatable.dart';

abstract class PersonalLifeEvent extends Equatable {
  const PersonalLifeEvent();

  @override
  List<Object?> get props => [];
}

class LoadPersonalLifeEvent extends PersonalLifeEvent {
  const LoadPersonalLifeEvent();
}

class ToggleHabitEvent extends PersonalLifeEvent {
  final String habitId;

  const ToggleHabitEvent(this.habitId);

  @override
  List<Object?> get props => [habitId];
}

class AddHabitEvent extends PersonalLifeEvent {
  final String title;
  final String category;
  final String targetLabel;

  const AddHabitEvent({
    required this.title,
    required this.category,
    this.targetLabel = 'Daily',
  });

  @override
  List<Object?> get props => [title, category, targetLabel];
}

class DeleteHabitEvent extends PersonalLifeEvent {
  final String habitId;

  const DeleteHabitEvent(this.habitId);

  @override
  List<Object?> get props => [habitId];
}

class AddWaterIntakeEvent extends PersonalLifeEvent {
  final int amountMl;
  final String label;

  const AddWaterIntakeEvent({
    required this.amountMl,
    this.label = 'Quick Drink',
  });

  @override
  List<Object?> get props => [amountMl, label];
}

class RemoveWaterLogEvent extends PersonalLifeEvent {
  final String logId;

  const RemoveWaterLogEvent(this.logId);

  @override
  List<Object?> get props => [logId];
}

class UpdateWaterGoalEvent extends PersonalLifeEvent {
  final int goalMl;

  const UpdateWaterGoalEvent(this.goalMl);

  @override
  List<Object?> get props => [goalMl];
}

class AddDiaryEntryEvent extends PersonalLifeEvent {
  final String title;
  final String content;
  final DiaryMood mood;

  const AddDiaryEntryEvent({
    required this.title,
    required this.content,
    required this.mood,
  });

  @override
  List<Object?> get props => [title, content, mood];
}

class DeleteDiaryEntryEvent extends PersonalLifeEvent {
  final String entryId;

  const DeleteDiaryEntryEvent(this.entryId);

  @override
  List<Object?> get props => [entryId];
}

class AddTimeMarkEvent extends PersonalLifeEvent {
  final String title;
  final String category;
  final String note;

  const AddTimeMarkEvent({
    required this.title,
    required this.category,
    this.note = '',
  });

  @override
  List<Object?> get props => [title, category, note];
}

class DeleteTimeMarkEvent extends PersonalLifeEvent {
  final String timeMarkId;

  const DeleteTimeMarkEvent(this.timeMarkId);

  @override
  List<Object?> get props => [timeMarkId];
}

class CheckInStreakEvent extends PersonalLifeEvent {
  const CheckInStreakEvent();
}

class UpdateFocusTaskLimitEvent extends PersonalLifeEvent {
  final int limit;

  const UpdateFocusTaskLimitEvent(this.limit);

  @override
  List<Object?> get props => [limit];
}
