import 'package:bizos/core/utils/app_logger.dart';
import 'package:flutter/foundation.dart';
import 'package:bizos/features/subscription/data/datasource/in_app_purchase_datasource.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

class InAppPurchaseDatasourceImpl implements InAppPurchaseDatasource {
  final InAppPurchase _iap = InAppPurchase.instance;

  InAppPurchaseDatasourceImpl();

  // Apple product IDs
  static const String monthlyIos = 'com.voryn.erp.premium.monthly';

  static const String yearlyIos = 'com.voryn.erp.premium.yearly';

  // Google Play product ID
  static const String androidProductId = 'voryn_premium';

  // Google Play base plans
  static const String monthlyBasePlanId = 'monthly';
  static const String yearlyBasePlanId = 'yearly';

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => _iap.purchaseStream;

  @override
  Future<bool> isAvailable() async {
    if (kIsWeb) return false;

    return _iap.isAvailable();
  }

  @override
  Future<ProductDetailsResponse> loadProducts() async {
    try {
      if (kIsWeb) {
        throw UnsupportedError('In-app purchases are not available on Web.');
      }

      final platform = defaultTargetPlatform;

      if (platform != TargetPlatform.android &&
          platform != TargetPlatform.iOS) {
        throw UnsupportedError(
          'Purchases are supported only on Android and iOS.',
        );
      }

      final available = await _iap.isAvailable();
      debugPrint('Store available: $available');
      if (!available) {
        throw Exception('App Store / Google Play is unavailable.');
      }

      final Set<String> productIds = platform == TargetPlatform.iOS
          ? {monthlyIos, yearlyIos}
          : {androidProductId};

      final response = await _iap.queryProductDetails(productIds);
      debugPrint('Store error: ${response.error}');
      debugPrint('Products: ${response.productDetails.length}');
      debugPrint('Not found: ${response.notFoundIDs}');
      if (response.error != null) {
        throw Exception(response.error!.message);
      }

      if (response.productDetails.isEmpty) {
        throw Exception(
          'No subscription products found. Check store configuration.',
        );
      }

      return response;
    } catch (e) {
      AppLogger.error("Load Products Error:-$e");
      rethrow;
    }
  }

  @override
  ProductDetails getAndroidPlan(
    List<ProductDetails> products,
    String basePlanId,
  ) {
    for (final product in products) {
      if (product is GooglePlayProductDetails) {
        final index = product.subscriptionIndex;

        if (index == null) continue;

        final offers = product.productDetails.subscriptionOfferDetails;

        if (offers == null || index >= offers.length) continue;

        if (offers[index].basePlanId == basePlanId) {
          return product;
        }
      }
    }

    throw Exception('Google Play base plan not found: $basePlanId');
  }

  @override
  Future<bool> purchase(ProductDetails product) async {
    late PurchaseParam purchaseParam;

    if (defaultTargetPlatform == TargetPlatform.android &&
        product is GooglePlayProductDetails) {
      purchaseParam = GooglePlayPurchaseParam(
        productDetails: product,
        offerToken: product.offerToken,
      );
    } else {
      purchaseParam = PurchaseParam(productDetails: product);
    }

    return _iap.buyNonConsumable(purchaseParam: purchaseParam);
  }

  @override
  Future<void> restorePurchases() async {
    await _iap.restorePurchases();
  }

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async {
    if (purchase.pendingCompletePurchase) {
      await _iap.completePurchase(purchase);
    }
  }
}
