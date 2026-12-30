import 'package:equatable/equatable.dart';

class HabitEntity extends Equatable {
  final String id;
  final String title;
  final String category;
  final bool isCompletedToday;
  final int streakDays;
  final String targetLabel;

  const HabitEntity({
    required this.id,
    required this.title,
    required this.category,
    required this.isCompletedToday,
    required this.streakDays,
    this.targetLabel = 'Daily',
  });

  HabitEntity copyWith({
    String? id,
    String? title,
    String? category,
    bool? isCompletedToday,
    int? streakDays,
    String? targetLabel,
  }) {
    return HabitEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      isCompletedToday: isCompletedToday ?? this.isCompletedToday,
      streakDays: streakDays ?? this.streakDays,
      targetLabel: targetLabel ?? this.targetLabel,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    category,
    isCompletedToday,
    streakDays,
    targetLabel,
  ];
}
