import 'package:in_app_purchase/in_app_purchase.dart';

abstract class InAppPurchaseDatasource {
  Stream<List<PurchaseDetails>> get purchaseStream;
  Future<bool> isAvailable();
  Future<ProductDetailsResponse> loadProducts();
  ProductDetails getAndroidPlan(
    List<ProductDetails> products,
    String basePlanId,
  );
  Future<bool> purchase(ProductDetails product);
  Future<void> restorePurchases();
  Future<void> completePurchase(PurchaseDetails purchase);
}
