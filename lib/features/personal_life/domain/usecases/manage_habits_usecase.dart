import 'package:bizos/features/personal_life/domain/entities/personal_life_overview_entity.dart';
import 'package:bizos/features/personal_life/domain/repositories/personal_life_repository.dart';

class ManageHabitsUseCase {
  final PersonalLifeRepository repository;

  const ManageHabitsUseCase(this.repository);

  Future<PersonalLifeOverviewEntity> toggle(String habitId) {
    return repository.toggleHabit(habitId);
  }

  Future<PersonalLifeOverviewEntity> add({
    required String title,
    required String category,
    String targetLabel = 'Daily',
  }) {
    return repository.addHabit(
      title: title,
      category: category,
      targetLabel: targetLabel,
    );
  }

  Future<PersonalLifeOverviewEntity> delete(String habitId) {
    return repository.deleteHabit(habitId);
  }
}
