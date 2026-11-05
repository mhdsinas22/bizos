import 'package:bizos/features/subscription/domain/enities/subscription.dart';

class SubscriptionAccess {
  static bool canAccessPremium(Subscription? subscription) {
    return subscription?.hasPremiumAccess ?? false;
  }

  static bool canAddBusiness(Subscription? subscription, int businessCount) {
    if (canAccessPremium(subscription)) return true;

    return businessCount < 1;
  }

  static bool canAccessPersonalTodo(Subscription? subscription) {
    return canAccessPremium(subscription);
  }

  // Advanced reports
  static bool canAccessAdvancedReports(Subscription? subscription) {
    return canAccessPremium(subscription);
  }

  // Advanced analytics
  static bool canAccessAdvancedAnalytics(Subscription? subscription) {
    return canAccessPremium(subscription);
  }

  // Staff management
  static bool canAccessStaffManagement(Subscription? subscription) {
    return canAccessPremium(subscription);
  }

  // Business overview
  static bool canAccessBusinessOverview(Subscription? subscription) {
    return canAccessPremium(subscription);
  }

  // Reports
  static bool canAccessReports(Subscription? subscription) {
    return canAccessPremium(subscription);
  }
}
