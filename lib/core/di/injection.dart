import 'package:bizos/features/auth/presentation/di/auth_injection.dart';
import 'package:bizos/features/currency/presentation/di/currency_injection.dart';
import 'package:bizos/features/habits/presentation/di/habits_injection.dart';
import 'package:bizos/features/notifications/presentation/di/notification_injection.dart';
import 'package:bizos/features/personal_life/presentation/di/personal_life_injection.dart';
import 'package:bizos/features/shortcut/presentation/di/shortcut_injection.dart';
import 'package:bizos/features/subscription/presentation/di/subscription_injection.dart';
import 'package:bizos/features/voice_expense/presentation/di/voice_expense_injection.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final getIt = GetIt.instance;
Future<void> setupDependencies() async {
  getIt.registerLazySingleton<SupabaseClient>(() => Supabase.instance.client);
  getIt.registerLazySingleton<FirebaseMessaging>(
    () => FirebaseMessaging.instance,
  );
  getIt.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(
      iOptions: IOSOptions(groupId: '8X62925YPH.com.voryn.erp'),
    ),
  );

  registerShortcutDependencies(getIt);
  registerAuthDependencies(getIt);
  registerNotificationDependinces(getIt);
  registerCurrencyDependencies(getIt);
  registerSubscriptionDependencies(getIt);
  registerVoiceExpenseDependencies(getIt);
  registerPersonalLifeDependencies(getIt);
  registerHabitsDependencies(getIt);
}
