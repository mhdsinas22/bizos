import 'package:bizos/features/subscription/domain/repositories/subscription_repository.dart';

class RestorePurchases {
  final SubscriptionRepository repository;

  RestorePurchases({required this.repository});

  Future<void> call() async {
    await repository.restorePurchase();
  }
}
