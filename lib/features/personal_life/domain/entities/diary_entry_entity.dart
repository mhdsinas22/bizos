import 'package:equatable/equatable.dart';

enum DiaryMood { great, calm, focused, grateful, reflective }

class DiaryEntryEntity extends Equatable {
  final String id;
  final String title;
  final String content;
  final DiaryMood mood;
  final DateTime createdAt;

  const DiaryEntryEntity({
    required this.id,
    required this.title,
    required this.content,
    required this.mood,
    required this.createdAt,
  });

  String get moodLabel {
    switch (mood) {
      case DiaryMood.great:
        return 'Great';
      case DiaryMood.calm:
        return 'Calm';
      case DiaryMood.focused:
        return 'Focused';
      case DiaryMood.grateful:
        return 'Grateful';
      case DiaryMood.reflective:
        return 'Reflective';
    }
  }

  @override
  List<Object?> get props => [id, title, content, mood, createdAt];
}
