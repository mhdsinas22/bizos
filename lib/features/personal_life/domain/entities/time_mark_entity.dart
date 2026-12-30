import 'package:equatable/equatable.dart';

class TimeMarkEntity extends Equatable {
  final String id;
  final String title;
  final String category;
  final DateTime timestamp;
  final String note;

  const TimeMarkEntity({
    required this.id,
    required this.title,
    required this.category,
    required this.timestamp,
    this.note = '',
  });

  @override
  List<Object?> get props => [id, title, category, timestamp, note];
}
