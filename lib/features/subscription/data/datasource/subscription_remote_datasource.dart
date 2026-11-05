import 'package:bizos/features/subscription/data/model/subscription_model.dart';

abstract class SubscriptionRemoteDatasource {
  Future<SubscriptionModel?> getSubscription(String userId);
}
