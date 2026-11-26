import 'package:bizos/core/utils/app_logger.dart';
import 'package:bizos/features/subscription/domain/usecases/get_subscription.dart';
import 'package:bizos/features/subscription/domain/usecases/load_store_products.dart';
import 'package:bizos/features/subscription/domain/usecases/purchase_subscription.dart';
import 'package:bizos/features/subscription/domain/usecases/restore_purchases.dart';
import 'package:bizos/features/subscription/presentation/bloc/subscription_event.dart';
import 'package:bizos/features/subscription/presentation/bloc/subscription_state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SubscriptionBloc extends Bloc<SubscriptionEvent, SubscriptionState> {
  final GetSubscription getSubscription;
  final LoadStoreProducts loadStoreProducts;
  final PurchaseSubscription purchaseSubscription;
  final RestorePurchases restorePurchases;
  SubscriptionBloc({
    required this.getSubscription,
    required this.loadStoreProducts,
    required this.purchaseSubscription,
    required this.restorePurchases,
  }) : super(SubscriptionState()) {
    on<LoadSubscriptionEvent>(_onLoadSubscription);
    on<RefreshSubscriptionEvent>(_onRefreshSubscription);
    on<LoadStoreProductsEvent>(_onLoadStoreProductsEvent);
    on<PurchaseSubscriptionEvent>(_onPurchaseSubscriptionEvent);
    on<RestorePurchasesEvent>(_onRestorePurchasesEvent);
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

  Future<void> _onLoadStoreProductsEvent(
    LoadStoreProductsEvent event,
    Emitter<SubscriptionState> emit,
  ) async {
    emit(
      state.copyWith(
        storePurchaseStatus: StorePurchaseStatus.loading,
        clearPurchaseError: true,
      ),
    );
    try {
      final products = await loadStoreProducts();
      emit(
        state.copyWith(
          products: products,
          storePurchaseStatus: StorePurchaseStatus.initial,
          clearPurchaseError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          storePurchaseStatus: StorePurchaseStatus.error,
          purchaseError: _getErrorMessage(e),
        ),
      );
    }
  }

  // Initate monthly / yearly Purchase.
  Future<void> _onPurchaseSubscriptionEvent(
    PurchaseSubscriptionEvent event,
    Emitter<SubscriptionState> emit,
  ) async {
    debugPrint('1. Purchase handler started');
    emit(
      state.copyWith(
        storePurchaseStatus: StorePurchaseStatus.purchasing,
        clearPurchaseError: true,
      ),
    );
    try {
      debugPrint('2. Calling purchase usecase');
      await purchaseSubscription.call(billingCycle: event.billingCycle);
    } catch (e, stackTrace) {
      debugPrint('4. Purchase error: $e');
      debugPrint('$stackTrace');
      emit(
        state.copyWith(
          storePurchaseStatus: StorePurchaseStatus.error,
          purchaseError: _getErrorMessage(e),
        ),
      );
    }
  }

  // Initaiate Restore purchase
  Future<void> _onRestorePurchasesEvent(
    RestorePurchasesEvent event,
    Emitter<SubscriptionState> emit,
  ) async {
    emit(
      state.copyWith(
        storePurchaseStatus: StorePurchaseStatus.loading,
        clearPurchaseError: true,
      ),
    );
    try {
      await restorePurchases();
    } catch (e) {
      emit(
        state.copyWith(
          storePurchaseStatus: StorePurchaseStatus.error,
          purchaseError: _getErrorMessage(e),
        ),
      );
    }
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
