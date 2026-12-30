import 'package:bizos/features/personal_life/domain/entities/personal_life_overview_entity.dart';
import 'package:bizos/features/personal_life/domain/repositories/personal_life_repository.dart';

class ManagePersonalPreferencesUseCase {
  final PersonalLifeRepository repository;

  const ManagePersonalPreferencesUseCase(this.repository);

  Future<PersonalLifeOverviewEntity> checkInStreak() {
    return repository.checkInTodayStreak();
  }

  Future<PersonalLifeOverviewEntity> updateFocusLimit(int limit) {
    return repository.updateFocusTaskLimit(limit);
  }
}
