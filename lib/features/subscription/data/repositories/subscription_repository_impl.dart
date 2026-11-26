import 'package:bizos/core/utils/app_logger.dart';
import 'package:bizos/features/subscription/data/datasource/in_app_purchase_datasource.dart';
import 'package:bizos/features/subscription/data/datasource/in_app_purchase_datasource_impl.dart';
import 'package:bizos/features/subscription/data/datasource/subscription_remote_datasource.dart';
import 'package:bizos/features/subscription/domain/enities/subscription.dart';
import 'package:bizos/features/subscription/domain/repositories/subscription_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SubscriptionRepositoryImpl implements SubscriptionRepository {
  final SubscriptionRemoteDatasource subscriptionRemoteDatasource;
  final InAppPurchaseDatasource inAppPurchaseDatasource;
  final SupabaseClient supabaseClient;

  SubscriptionRepositoryImpl({
    required this.subscriptionRemoteDatasource,
    required this.supabaseClient,
    required this.inAppPurchaseDatasource,
  });
  @override
  Future<Subscription> getSubscription() async {
    final authUser = supabaseClient.auth.currentUser;
    if (authUser == null) {
      throw Exception("User is not Authenticated");
    }
    final userResponse = await supabaseClient
        .from("users")
        .select('id')
        .eq("auth_user_id", authUser.id)
        .maybeSingle();
    if (userResponse == null) {
      throw Exception("App user mapping not found");
    }
    final appUserId = userResponse['id'] as String;
    final subscription = await subscriptionRemoteDatasource.getSubscription(
      appUserId,
    );

    if (subscription == null) {
      AppLogger.info(
        'No subscription record found. Using default Free Plan.:-$appUserId',
      );
      return Subscription(
        userId: appUserId,
        plan: SubscriptionPlan.free,
        status: SubscriptionStatus.active,
      );
    }
    return subscription;
  }

  @override
  Future<List<ProductDetails>> loadStoreProducts() async {
    final response = await inAppPurchaseDatasource.loadProducts();
    return response.productDetails;
  }

  @override
  Future<void> purchaseSubscription({required String billingCycle}) async {
    final response = await inAppPurchaseDatasource.loadProducts();
    final products = response.productDetails;
    ProductDetails selectedProduct;

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final productId = billingCycle.toLowerCase() == "monthly"
          ? InAppPurchaseDatasourceImpl.monthlyIos
          : InAppPurchaseDatasourceImpl.yearlyIos;
      selectedProduct = products.firstWhere(
        (product) => product.id == productId,
        orElse: () => throw Exception("Subscription product not found."),
      );
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      final basePlanId = billingCycle.toLowerCase() == "monthly"
          ? InAppPurchaseDatasourceImpl.monthlyBasePlanId
          : InAppPurchaseDatasourceImpl.yearlyBasePlanId;
      selectedProduct = inAppPurchaseDatasource.getAndroidPlan(
        products,
        basePlanId,
      );
    } else {
      throw UnsupportedError(
        "Purchases are supported only on Android and Ios.",
      );
    }
    await inAppPurchaseDatasource.purchase(selectedProduct);
  }

  @override
  Future<void> restorePurchase() async {
    await inAppPurchaseDatasource.restorePurchases();
  }
}
