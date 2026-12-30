import 'package:bizos/features/personal_life/domain/entities/diary_entry_entity.dart';

class DiaryEntryModel extends DiaryEntryEntity {
  const DiaryEntryModel({
    required super.id,
    required super.title,
    required super.content,
    required super.mood,
    required super.createdAt,
  });
}
