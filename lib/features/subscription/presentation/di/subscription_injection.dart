import 'package:bizos/features/subscription/data/datasource/in_app_purchase_datasource.dart';
import 'package:bizos/features/subscription/data/datasource/in_app_purchase_datasource_impl.dart';
import 'package:bizos/features/subscription/data/datasource/subscription_remote_datasource.dart';
import 'package:bizos/features/subscription/data/datasource/subscription_remote_datasource_impl.dart';
import 'package:bizos/features/subscription/data/repositories/subscription_repository_impl.dart';
import 'package:bizos/features/subscription/domain/repositories/subscription_repository.dart';
import 'package:bizos/features/subscription/domain/usecases/get_subscription.dart';
import 'package:bizos/features/subscription/domain/usecases/load_store_products.dart';
import 'package:bizos/features/subscription/domain/usecases/purchase_subscription.dart';
import 'package:bizos/features/subscription/domain/usecases/restore_purchases.dart';
import 'package:bizos/features/subscription/presentation/bloc/subscription_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void registerSubscriptionDependencies(GetIt getit) {
  // Remote Datasoucre
  getit.registerLazySingleton<SubscriptionRemoteDatasource>(
    () => SubscriptionRemoteDatasourceImpl(supabase: getit<SupabaseClient>()),
  );

  getit.registerLazySingleton<InAppPurchaseDatasource>(
    () => InAppPurchaseDatasourceImpl(),
  );
  // Repoisotry
  getit.registerLazySingleton<SubscriptionRepository>(
    () => SubscriptionRepositoryImpl(
      subscriptionRemoteDatasource: getit<SubscriptionRemoteDatasource>(),
      supabaseClient: getit<SupabaseClient>(),
      inAppPurchaseDatasource: getit<InAppPurchaseDatasource>(),
    ),
  );
  // Usecases
  getit.registerLazySingleton<GetSubscription>(
    () => GetSubscription(repository: getit<SubscriptionRepository>()),
  );
  getit.registerLazySingleton<LoadStoreProducts>(
    () => LoadStoreProducts(repository: getit<SubscriptionRepository>()),
  );
  getit.registerLazySingleton<PurchaseSubscription>(
    () => PurchaseSubscription(repository: getit<SubscriptionRepository>()),
  );
  getit.registerLazySingleton<RestorePurchases>(
    () => RestorePurchases(repository: getit<SubscriptionRepository>()),
  );
  // Bloc
  getit.registerFactory<SubscriptionBloc>(
    () => SubscriptionBloc(
      getSubscription: getit<GetSubscription>(),
      loadStoreProducts: getit<LoadStoreProducts>(),
      purchaseSubscription: getit<PurchaseSubscription>(),
      restorePurchases: getit<RestorePurchases>(),
    ),
  );
}
