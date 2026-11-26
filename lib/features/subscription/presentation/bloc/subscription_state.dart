import 'package:bizos/features/subscription/domain/enities/subscription.dart';
import 'package:equatable/equatable.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

enum SubscriptionStateStatus { initial, loading, loaded, error }

enum StorePurchaseStatus {
  initial,
  loading,
  purchasing,
  verifying,
  success,
  error,
}

class SubscriptionState extends Equatable {
  final SubscriptionStateStatus status;
  final Subscription? subscription;
  final String? errorMessage;
  final List<ProductDetails> products;
  final StorePurchaseStatus storePurchaseStatus;
  final String? purchaseError;
  const SubscriptionState({
    this.status = SubscriptionStateStatus.initial,
    this.subscription,
    this.errorMessage,
    this.products = const [],
    this.storePurchaseStatus = StorePurchaseStatus.initial,
    this.purchaseError,
  });

  SubscriptionState copyWith({
    SubscriptionStateStatus? status,
    Subscription? subscription,
    String? errorMessage,
    bool clearSubscription = false,
    bool clearError = false,
    List<ProductDetails>? products,
    StorePurchaseStatus? storePurchaseStatus,
    String? purchaseError,
    bool clearPurchaseError = false,
  }) {
    return SubscriptionState(
      status: status ?? this.status,
      subscription: clearSubscription
          ? null
          : subscription ?? this.subscription,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      products: products ?? this.products,
      storePurchaseStatus: storePurchaseStatus ?? this.storePurchaseStatus,
      purchaseError: clearPurchaseError
          ? null
          : purchaseError ?? this.purchaseError,
    );
  }

  @override
  List<Object?> get props => [
    status,
    subscription,
    errorMessage,
    products,
    purchaseError,
    storePurchaseStatus,
  ];
}
