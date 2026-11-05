import 'package:bizos/features/subscription/data/datasource/subscription_remote_datasource.dart';
import 'package:bizos/features/subscription/data/datasource/subscription_remote_datasource_impl.dart';
import 'package:bizos/features/subscription/data/repositories/subscription_repository_impl.dart';
import 'package:bizos/features/subscription/domain/repositories/subscription_repository.dart';
import 'package:bizos/features/subscription/domain/usecases/get_subscription.dart';
import 'package:bizos/features/subscription/presentation/bloc/subscription_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void registerSubscriptionDependencies(GetIt getit) {
  // Remote Datasoucre
  getit.registerLazySingleton<SubscriptionRemoteDatasource>(
    () => SubscriptionRemoteDatasourceImpl(supabase: getit<SupabaseClient>()),
  );
  // Repoisotry
  getit.registerLazySingleton<SubscriptionRepository>(
    () => SubscriptionRepositoryImpl(
      subscriptionRemoteDatasource: getit<SubscriptionRemoteDatasource>(),
      supabaseClient: getit<SupabaseClient>(),
    ),
  );
  // Usecases
  getit.registerLazySingleton<GetSubscription>(
    () => GetSubscription(repository: getit<SubscriptionRepository>()),
  );
  // Bloc
  getit.registerFactory<SubscriptionBloc>(
    () => SubscriptionBloc(getSubscription: getit<GetSubscription>()),
  );
}
