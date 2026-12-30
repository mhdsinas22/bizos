import 'package:bizos/features/personal_life/domain/entities/diary_entry_entity.dart';
import 'package:bizos/features/personal_life/domain/entities/personal_life_overview_entity.dart';
import 'package:bizos/features/personal_life/domain/repositories/personal_life_repository.dart';

class ManageDiaryEntriesUseCase {
  final PersonalLifeRepository repository;

  const ManageDiaryEntriesUseCase(this.repository);

  Future<PersonalLifeOverviewEntity> add({
    required String title,
    required String content,
    required DiaryMood mood,
  }) {
    return repository.addDiaryEntry(title: title, content: content, mood: mood);
  }

  Future<PersonalLifeOverviewEntity> delete(String entryId) {
    return repository.deleteDiaryEntry(entryId);
  }
}
