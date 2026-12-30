import 'package:bizos/features/personal_life/domain/entities/personal_life_overview_entity.dart';
import 'package:bizos/features/personal_life/domain/repositories/personal_life_repository.dart';

class ManageTimeMarksUseCase {
  final PersonalLifeRepository repository;

  const ManageTimeMarksUseCase(this.repository);

  Future<PersonalLifeOverviewEntity> add({
    required String title,
    required String category,
    String note = '',
  }) {
    return repository.addTimeMark(title: title, category: category, note: note);
  }

  Future<PersonalLifeOverviewEntity> delete(String timeMarkId) {
    return repository.deleteTimeMark(timeMarkId);
  }
}
