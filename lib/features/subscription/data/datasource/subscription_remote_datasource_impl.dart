import 'package:bizos/core/utils/app_logger.dart';
import 'package:bizos/features/subscription/data/datasource/subscription_remote_datasource.dart';
import 'package:bizos/features/subscription/data/model/subscription_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SubscriptionRemoteDatasourceImpl implements SubscriptionRemoteDatasource {
  final SupabaseClient supabase;
  SubscriptionRemoteDatasourceImpl({required this.supabase});

  @override
  Future<SubscriptionModel?> getSubscription(String userId) async {
    try {
      final response = await supabase
          .from('user_subscriptions')
          .select()
          .eq('user_id', userId)
          .maybeSingle();
      AppLogger.info("Get subscription response:-$response");
      if (response == null) return null;
      return SubscriptionModel.fromJson(response);
    } catch (e) {
      AppLogger.error("Get subscription error:-$e");
      rethrow;
    }
  }
}
