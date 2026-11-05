import 'package:bizos/core/utils/app_logger.dart';
import 'package:bizos/features/subscription/domain/usecases/get_subscription.dart';
import 'package:bizos/features/subscription/presentation/bloc/subscription_event.dart';
import 'package:bizos/features/subscription/presentation/bloc/subscription_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SubscriptionBloc extends Bloc<SubscriptionEvent, SubscriptionState> {
  final GetSubscription getSubscription;
  SubscriptionBloc({required this.getSubscription})
    : super(SubscriptionState()) {
    on<LoadSubscriptionEvent>(_onLoadSubscription);
    on<RefreshSubscriptionEvent>(_onRefreshSubscription);
  }
  Future<void> _onLoadSubscription(
    LoadSubscriptionEvent event,
    Emitter<SubscriptionState> emit,
  ) async {
    await _fetchSubscription(emit);
  }

  Future<void> _onRefreshSubscription(
    RefreshSubscriptionEvent event,
    Emitter<SubscriptionState> emit,
  ) async {
    await _fetchSubscription(emit);
  }

  Future<void> _fetchSubscription(Emitter<SubscriptionState> emit) async {
    emit(
      state.copyWith(status: SubscriptionStateStatus.loading, clearError: true),
    );
    AppLogger.warning("Subscsription details got ");
    try {
      final subscription = await getSubscription.call();

      emit(
        state.copyWith(
          status: SubscriptionStateStatus.loaded,
          subscription: subscription,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: SubscriptionStateStatus.error,
          errorMessage: _getErrorMessage(e),
          clearError: false,
        ),
      );
    }
  }

  String _getErrorMessage(Object error) {
    final message = error.toString();

    if (message.contains('User is not authenticated')) {
      return 'Please sign in to check your subscription.';
    }

    if (message.contains('App user mapping not found')) {
      return 'Unable to find your account details. Please contact support.';
    }

    return 'Unable to load subscription. Please try again.';
  }
}
