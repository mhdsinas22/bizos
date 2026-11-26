import 'package:equatable/equatable.dart';

abstract class SubscriptionEvent extends Equatable {
  const SubscriptionEvent();
  @override
  List<Object?> get props => [];
}

// Fetch the current user's subscription from supbase.
class LoadSubscriptionEvent extends SubscriptionEvent {
  const LoadSubscriptionEvent();
}

/// Refresh subscription details after a purchase or restore.
class RefreshSubscriptionEvent extends SubscriptionEvent {
  const RefreshSubscriptionEvent();
}

class LoadStoreProductsEvent extends SubscriptionEvent {
  const LoadStoreProductsEvent();
}

class PurchaseSubscriptionEvent extends SubscriptionEvent {
  final String billingCycle;
  const PurchaseSubscriptionEvent({required this.billingCycle});
  @override
  List<Object?> get props => [billingCycle];
}

class RestorePurchasesEvent extends SubscriptionEvent {
  const RestorePurchasesEvent();
}
