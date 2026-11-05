import 'package:bizos/features/subscription/domain/enities/subscription.dart';
import 'package:equatable/equatable.dart';

enum SubscriptionStateStatus { initial, loading, loaded, error }

class SubscriptionState extends Equatable {
  final SubscriptionStateStatus status;
  final Subscription? subscription;
  final String? errorMessage;
  const SubscriptionState({
    this.status = SubscriptionStateStatus.initial,
    this.subscription,
    this.errorMessage,
  });

  SubscriptionState copyWith({
    SubscriptionStateStatus? status,
    Subscription? subscription,
    String? errorMessage,
    bool clearSubscription = false,
    bool clearError = false,
  }) {
    return SubscriptionState(
      status: status ?? this.status,
      subscription: clearSubscription
          ? null
          : subscription ?? this.subscription,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, subscription, errorMessage];
}
