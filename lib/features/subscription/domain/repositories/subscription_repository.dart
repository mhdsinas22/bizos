import 'package:bizos/features/subscription/domain/enities/subscription.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

abstract class SubscriptionRepository {
  Future<Subscription> getSubscription();
  Future<List<ProductDetails>> loadStoreProducts();
  Future<void> purchaseSubscription({required String billingCycle});
  Future<void> restorePurchase();
}
