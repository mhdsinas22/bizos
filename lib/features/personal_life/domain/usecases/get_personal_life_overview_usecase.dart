import 'package:bizos/features/personal_life/domain/entities/personal_life_overview_entity.dart';
import 'package:bizos/features/personal_life/domain/repositories/personal_life_repository.dart';

class GetPersonalLifeOverviewUseCase {
  final PersonalLifeRepository repository;

  const GetPersonalLifeOverviewUseCase(this.repository);

  Future<PersonalLifeOverviewEntity> call() {
    return repository.getOverview();
  }
}
