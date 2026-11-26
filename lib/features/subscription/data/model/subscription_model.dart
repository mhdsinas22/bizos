import 'package:bizos/features/subscription/domain/enities/subscription.dart';

class SubscriptionModel extends Subscription {
  SubscriptionModel({
    super.id,
    required super.userId,
    required super.plan,
    required super.billingCycle,
    required super.status,
    required super.provider,
    super.providerSubId,
    super.startedAt,
    super.expiresAt,
    required super.cancelAtperiodEnd,
    super.createdAt,
    super.updatedAt,
  });

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionModel(
      id: json['id'] ?? "",
      userId: json["user_id"] ?? "",
      plan: _parsePlan(json["plan"]),
      billingCycle: _parseBillingCycle(json["billing_cycle"]),
      status: _parseStatus(json['status']),
      provider: json["provider"] ?? "",
      providerSubId: json['provider_subscription_id'] ?? "",
      startedAt: _parseDate(json['started_at']),
      expiresAt: _parseDate(json['expires_at']),
      cancelAtperiodEnd: json['cancel_at period_end'] ?? false,
      createdAt: _parseDate(json["created_at"]),
      updatedAt: _parseDate(json["updated_at"]),
    );
  }
  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  static SubscriptionPlan _parsePlan(String? value) {
    switch (value) {
      case 'premium':
        return SubscriptionPlan.premium;
      case 'lifetime':
        return SubscriptionPlan.lifetime;
      default:
        return SubscriptionPlan.free;
    }
  }

  static SubscriptionStatus _parseStatus(String? value) {
    switch (value) {
      case 'cancelled':
        return SubscriptionStatus.cancelled;
      case 'expired':
        return SubscriptionStatus.expired;
      case 'past_due':
        return SubscriptionStatus.pastDue;
      default:
        return SubscriptionStatus.active;
    }
  }

  static BillingCycle? _parseBillingCycle(String? value) {
    switch (value) {
      case 'monthly':
        return BillingCycle.monthly;
      case 'yearly':
        return BillingCycle.yearly;
      case 'lifetime':
        return BillingCycle.lifetime;
      default:
        return null;
    }
  }
}
