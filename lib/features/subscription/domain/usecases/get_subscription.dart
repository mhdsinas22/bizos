import 'package:bizos/features/subscription/domain/enities/subscription.dart';
import 'package:bizos/features/subscription/domain/repositories/subscription_repository.dart';

class GetSubscription {
  final SubscriptionRepository repository;
  GetSubscription({required this.repository});

  Future<Subscription> call() {
    return repository.getSubscription();
  }
}
