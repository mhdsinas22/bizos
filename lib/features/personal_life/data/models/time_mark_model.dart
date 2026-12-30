import 'package:bizos/features/personal_life/domain/entities/time_mark_entity.dart';

class TimeMarkModel extends TimeMarkEntity {
  const TimeMarkModel({
    required super.id,
    required super.title,
    required super.category,
    required super.timestamp,
    super.note,
  });
}
