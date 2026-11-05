import 'package:bizos/core/utils/app_logger.dart';
import 'package:bizos/features/subscription/data/datasource/subscription_remote_datasource.dart';
import 'package:bizos/features/subscription/domain/enities/subscription.dart';
import 'package:bizos/features/subscription/domain/repositories/subscription_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SubscriptionRepositoryImpl implements SubscriptionRepository {
  final SubscriptionRemoteDatasource subscriptionRemoteDatasource;
  final SupabaseClient supabaseClient;

  SubscriptionRepositoryImpl({
    required this.subscriptionRemoteDatasource,
    required this.supabaseClient,
  });
  @override
  Future<Subscription> getSubscription() async {
    final authUser = supabaseClient.auth.currentUser;
    if (authUser == null) {
      throw Exception("User is not Authenticated");
    }
    final userResponse = await supabaseClient
        .from("users")
        .select('id')
        .eq("auth_user_id", authUser.id)
        .maybeSingle();
    if (userResponse == null) {
      throw Exception("App user mapping not found");
    }
    final appUserId = userResponse['id'] as String;
    final subscription = await subscriptionRemoteDatasource.getSubscription(
      appUserId,
    );

    if (subscription == null) {
      AppLogger.info(
        'No subscription record found. Using default Free Plan.:-$appUserId',
      );
      return Subscription(
        userId: appUserId,
        plan: SubscriptionPlan.free,
        status: SubscriptionStatus.active,
      );
    }
    return subscription;
  }
}
