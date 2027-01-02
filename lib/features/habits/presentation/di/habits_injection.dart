import 'package:bizos/features/habits/data/datasources/habits_remote_datasource.dart';
import 'package:bizos/features/habits/data/datasources/habits_remote_datasource_impl.dart';
import 'package:bizos/features/habits/data/repositories/habits_repository_impl.dart';
import 'package:bizos/features/habits/domain/repositories/habits_repository.dart';
import 'package:bizos/features/habits/presentation/bloc/habits_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void registerHabitsDependencies(GetIt getIt) {
  if (!getIt.isRegistered<HabitsRemoteDataSource>()) {
    getIt.registerLazySingleton<HabitsRemoteDataSource>(
      () => HabitsRemoteDataSourceImpl(supabaseClient: getIt<SupabaseClient>()),
    );
  }

  if (!getIt.isRegistered<HabitsRepository>()) {
    getIt.registerLazySingleton<HabitsRepository>(
      () => HabitsRepositoryImpl(
        remoteDataSource: getIt<HabitsRemoteDataSource>(),
      ),
    );
  }

  if (!getIt.isRegistered<HabitsBloc>()) {
    getIt.registerFactory<HabitsBloc>(
      () => HabitsBloc(repository: getIt<HabitsRepository>()),
    );
  }
}
