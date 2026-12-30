import 'package:bizos/features/personal_life/data/datasources/personal_life_local_datasource.dart';
import 'package:bizos/features/personal_life/data/repositories/personal_life_repository_impl.dart';
import 'package:bizos/features/personal_life/domain/repositories/personal_life_repository.dart';
import 'package:bizos/features/personal_life/domain/usecases/get_personal_life_overview_usecase.dart';
import 'package:bizos/features/personal_life/domain/usecases/manage_diary_entries_usecase.dart';
import 'package:bizos/features/personal_life/domain/usecases/manage_habits_usecase.dart';
import 'package:bizos/features/personal_life/domain/usecases/manage_personal_preferences_usecase.dart';
import 'package:bizos/features/personal_life/domain/usecases/manage_time_marks_usecase.dart';
import 'package:bizos/features/personal_life/domain/usecases/manage_water_intake_usecase.dart';
import 'package:bizos/features/personal_life/domain/usecases/resolve_personal_time_greeting_usecase.dart';
import 'package:bizos/features/personal_life/presentation/bloc/personal_life_bloc.dart';
import 'package:get_it/get_it.dart';

void registerPersonalLifeDependencies(GetIt getIt) {
  if (!getIt.isRegistered<PersonalLifeLocalDataSource>()) {
    getIt.registerLazySingleton<PersonalLifeLocalDataSource>(
      () => PersonalLifeLocalDataSourceImpl(),
    );
  }

  if (!getIt.isRegistered<PersonalLifeRepository>()) {
    getIt.registerLazySingleton<PersonalLifeRepository>(
      () => PersonalLifeRepositoryImpl(
        localDataSource: getIt<PersonalLifeLocalDataSource>(),
      ),
    );
  }

  if (!getIt.isRegistered<GetPersonalLifeOverviewUseCase>()) {
    getIt.registerLazySingleton<GetPersonalLifeOverviewUseCase>(
      () => GetPersonalLifeOverviewUseCase(getIt<PersonalLifeRepository>()),
    );
  }

  if (!getIt.isRegistered<ManageHabitsUseCase>()) {
    getIt.registerLazySingleton<ManageHabitsUseCase>(
      () => ManageHabitsUseCase(getIt<PersonalLifeRepository>()),
    );
  }

  if (!getIt.isRegistered<ManageWaterIntakeUseCase>()) {
    getIt.registerLazySingleton<ManageWaterIntakeUseCase>(
      () => ManageWaterIntakeUseCase(getIt<PersonalLifeRepository>()),
    );
  }

  if (!getIt.isRegistered<ManageDiaryEntriesUseCase>()) {
    getIt.registerLazySingleton<ManageDiaryEntriesUseCase>(
      () => ManageDiaryEntriesUseCase(getIt<PersonalLifeRepository>()),
    );
  }

  if (!getIt.isRegistered<ManageTimeMarksUseCase>()) {
    getIt.registerLazySingleton<ManageTimeMarksUseCase>(
      () => ManageTimeMarksUseCase(getIt<PersonalLifeRepository>()),
    );
  }

  if (!getIt.isRegistered<ManagePersonalPreferencesUseCase>()) {
    getIt.registerLazySingleton<ManagePersonalPreferencesUseCase>(
      () => ManagePersonalPreferencesUseCase(getIt<PersonalLifeRepository>()),
    );
  }

  if (!getIt.isRegistered<ResolvePersonalTimeGreetingUseCase>()) {
    getIt.registerLazySingleton<ResolvePersonalTimeGreetingUseCase>(
      () => const ResolvePersonalTimeGreetingUseCase(),
    );
  }

  if (!getIt.isRegistered<PersonalLifeBloc>()) {
    getIt.registerFactory<PersonalLifeBloc>(
      () => PersonalLifeBloc(
        getOverviewUseCase: getIt<GetPersonalLifeOverviewUseCase>(),
        manageHabitsUseCase: getIt<ManageHabitsUseCase>(),
        manageWaterIntakeUseCase: getIt<ManageWaterIntakeUseCase>(),
        manageDiaryEntriesUseCase: getIt<ManageDiaryEntriesUseCase>(),
        manageTimeMarksUseCase: getIt<ManageTimeMarksUseCase>(),
        managePreferencesUseCase: getIt<ManagePersonalPreferencesUseCase>(),
      ),
    );
  }
}
