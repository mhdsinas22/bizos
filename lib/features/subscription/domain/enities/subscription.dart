enum SubscriptionPlan { free, premium, lifetime }

enum SubscriptionStatus { active, cancelled, expired, pastDue }

enum BillingCycle { monthly, yearly, lifetime }

class Subscription {
  final String? id;
  final String userId;
  final SubscriptionPlan plan;
  final BillingCycle? billingCycle;
  final SubscriptionStatus status;
  final String? provider;
  final String? providerSubId;
  final DateTime? startedAt;
  final DateTime? expiresAt;
  final bool cancelAtperiodEnd;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Subscription({
    this.id,
    required this.userId,
    required this.plan,
    this.billingCycle,
    required this.status,
    this.provider,
    this.providerSubId,
    this.startedAt,
    this.expiresAt,
    this.cancelAtperiodEnd = false,
    this.createdAt,
    this.updatedAt,
  });
  bool get hasPremiumAccess {
    if (plan == SubscriptionPlan.lifetime) {
      return true;
    }
    if (plan != SubscriptionPlan.premium) {
      return false;
    }
    if (status != SubscriptionStatus.active &&
        status != SubscriptionStatus.cancelled) {
      return false;
    }
    if (expiresAt != null && !expiresAt!.isAfter(DateTime.now())) {
      return false;
    }

    return true;
  }
}
