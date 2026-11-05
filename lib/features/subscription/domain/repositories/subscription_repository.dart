import 'package:bizos/features/subscription/domain/enities/subscription.dart';

abstract class SubscriptionRepository {
  Future<Subscription> getSubscription();
}
