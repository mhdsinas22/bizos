import 'package:bizos/bizos_app.dart';
import 'package:bizos/core/di/injection.dart';
import 'package:bizos/core/theme/theme_bloc.dart';
import 'package:bizos/core/utils/currency_formatter.dart';
import 'package:bizos/features/voice_expense/data/datasources/voice_expense_native_bridge.dart';
import 'package:bizos/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

@pragma('vm:entry-point')
Future<void> voiceExpenseBackgroundMain() async {
  await runVoiceExpenseBackgroundEntrypoint();
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    publishableKey: dotenv.env['PUBLISHABLE_KEY']!,
  );
  await setupDependencies();
  await CurrencyFormatter.init();
  final initialThemeMode = await ThemeBloc.getInitialThemeMode();
  runApp(BizosApp(initialThemeMode: initialThemeMode));
}
