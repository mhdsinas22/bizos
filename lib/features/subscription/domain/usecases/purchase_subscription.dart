import 'package:bizos/features/subscription/domain/repositories/subscription_repository.dart';

class PurchaseSubscription {
  final SubscriptionRepository repository;
  PurchaseSubscription({required this.repository});
  Future<void> call({required String billingCycle}) async {
    return await repository.purchaseSubscription(billingCycle: billingCycle);
  }
}
