import 'package:bizos/features/subscription/domain/repositories/subscription_repository.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

class LoadStoreProducts {
  final SubscriptionRepository repository;
  LoadStoreProducts({required this.repository});
  Future<List<ProductDetails>> call() async {
    return await repository.loadStoreProducts();
  }
}
