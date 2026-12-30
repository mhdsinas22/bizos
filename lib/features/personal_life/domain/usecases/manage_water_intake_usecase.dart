import 'package:bizos/features/personal_life/domain/entities/personal_life_overview_entity.dart';
import 'package:bizos/features/personal_life/domain/repositories/personal_life_repository.dart';

class ManageWaterIntakeUseCase {
  final PersonalLifeRepository repository;

  const ManageWaterIntakeUseCase(this.repository);

  Future<PersonalLifeOverviewEntity> addWater({
    required int amountMl,
    required String label,
  }) {
    return repository.addWaterIntake(amountMl: amountMl, label: label);
  }

  Future<PersonalLifeOverviewEntity> removeLog(String logId) {
    return repository.removeWaterLog(logId);
  }

  Future<PersonalLifeOverviewEntity> updateGoal(int goalMl) {
    return repository.updateWaterGoal(goalMl);
  }
}
