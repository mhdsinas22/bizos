import 'dart:async';

import 'package:bizos/core/exceptions/auth_exceptions.dart';
import 'package:bizos/core/utils/app_logger.dart';
import 'package:bizos/features/personal_expense/data/datasource/personal_expense_remote_datasource.dart';
import 'package:bizos/features/personal_expense/data/repository/personal_expense_repository_impl.dart';
import 'package:bizos/features/personal_expense/domain/repository/personal_expense_repository.dart';
import 'package:bizos/features/voice_expense/domain/entities/voice_expense_draft.dart';
import 'package:bizos/features/voice_expense/domain/services/voice_expense_parser.dart';
import 'package:bizos/features/voice_expense/domain/usecases/parse_voice_expense_usecase.dart';
import 'package:bizos/features/voice_expense/domain/usecases/save_voice_expense_usecase.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class VoiceExpenseNativeBridge {
  static const String channelName = 'com.hapticone.app/voice_expense';

  final MethodChannel _channel;
  final SupabaseClient Function() _supabaseClientProvider;
  final PersonalExpenseRepository Function() _repositoryProvider;
  final ParseVoiceExpenseUseCase Function() _parseUseCaseProvider;
  final SaveVoiceExpenseUseCase Function() _saveUseCaseProvider;
  final void Function(String userId)? _onExpenseSavedFromNative;
  final StreamController<String> _expenseSavedController =
      StreamController<String>.broadcast();

  Stream<String> get expenseSavedStream => _expenseSavedController.stream;

  void Function(Map<String, dynamic> payload)? _voiceLaunchHandler;
  bool _handlerRegistered = false;

  VoiceExpenseNativeBridge({
    MethodChannel? channel,
    required SupabaseClient Function() supabaseClientProvider,
    required PersonalExpenseRepository Function() repositoryProvider,
    required ParseVoiceExpenseUseCase Function() parseUseCaseProvider,
    required SaveVoiceExpenseUseCase Function() saveUseCaseProvider,
    void Function(String userId)? onExpenseSavedFromNative,
  }) : _channel = channel ?? const MethodChannel(channelName),
       _supabaseClientProvider = supabaseClientProvider,
       _repositoryProvider = repositoryProvider,
       _parseUseCaseProvider = parseUseCaseProvider,
       _saveUseCaseProvider = saveUseCaseProvider,
       _onExpenseSavedFromNative = onExpenseSavedFromNative;

  void initialize() {
    if (_handlerRegistered) return;
    _handlerRegistered = true;
    _channel.setMethodCallHandler(_handleIncomingMethodCall);
  }

  void setVoiceLaunchHandler(
    void Function(Map<String, dynamic> payload)? handler,
  ) {
    _voiceLaunchHandler = handler;
  }

  Future<void> signalHeadlessReady() async {
    try {
      await _channel.invokeMethod<void>('engineReady');
    } catch (e) {
      AppLogger.warning('VoiceExpenseNativeBridge signalHeadlessReady: $e');
    }
  }

  Future<String?> startListening({String locale = 'en-IN'}) async {
    try {
      final result = await _channel.invokeMethod<String>(
        'startVoiceRecognition',
        {'locale': locale},
      );
      return result?.trim();
    } on PlatformException catch (e) {
      if (e.code == 'CANCELLED' || e.code == 'CANCELED') {
        return null;
      }
      rethrow;
    }
  }

  Future<void> stopListening() async {
    try {
      await _channel.invokeMethod<void>('stopVoiceRecognition');
    } catch (_) {}
  }

  Future<Map<String, dynamic>?> getPendingVoiceLaunch() async {
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>(
        'getPendingVoiceLaunch',
      );
      return raw;
    } catch (_) {
      return null;
    }
  }

  Future<dynamic> _handleIncomingMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'onVoiceExpenseLaunched':
        final args = call.arguments is Map
            ? Map<String, dynamic>.from(call.arguments as Map)
            : <String, dynamic>{};
        _voiceLaunchHandler?.call(args);
        return true;

      case 'getCategories':
        final owner = await _resolveAuthenticatedOwner();
        final categories = await _repositoryProvider().getCategories(
          owner.userId,
        );
        return categories
            .map(
              (c) => {
                'id': c.id,
                'name': c.name,
                'isSystem': c.isSystem,
              },
            )
            .toList();

      case 'parseUtterance':
        final args = call.arguments is Map
            ? Map<String, dynamic>.from(call.arguments as Map)
            : <String, dynamic>{};
        final utterance = (args['utterance'] as String? ?? '').trim();
        final owner = await _resolveAuthenticatedOwner();
        final draft = await _parseUseCaseProvider().execute(
          utterance: utterance,
          userId: owner.userId,
          currencyCode: owner.currencyCode,
        );
        return draft.toMap();

      case 'saveExpense':
        final args = call.arguments is Map
            ? Map<String, dynamic>.from(call.arguments as Map)
            : <String, dynamic>{};
        final confirmed = args['confirmed'] == true;
        if (!confirmed) {
          throw PlatformException(
            code: 'CONFIRMATION_REQUIRED',
            message: 'Expense must be confirmed before saving.',
          );
        }

        final owner = await _resolveAuthenticatedOwner();
        final amount = (args['amount'] as num?)?.toDouble();
        final category = (args['category'] as String? ?? '').trim();
        final paymentMethod = VoiceExpenseParser.sanitizePaymentMethod(
          args['paymentMethod'] as String?,
        );
        final description = (args['description'] as String? ?? '').trim();
        final rawDate = args['expenseDate'] as String?;
        final expenseTime = (args['expenseTime'] as String?)?.trim();
        final idempotencyKey = (args['idempotencyKey'] as String? ?? '').trim();

        final parsedDate = rawDate != null && rawDate.isNotEmpty
            ? DateTime.tryParse(rawDate) ?? DateTime.now()
            : DateTime.now();

        final draft = VoiceExpenseDraft(
          idempotencyKey: idempotencyKey,
          rawUtterance: (args['rawUtterance'] as String? ?? description).trim(),
          amount: amount,
          matchedCategory: category,
          categoryMatchStatus: category.isNotEmpty
              ? CategoryMatchStatus.matched
              : CategoryMatchStatus.unmatched,
          paymentMethod: paymentMethod,
          isPaymentMethodExplicit: args['paymentMethod'] != null,
          description: description,
          expenseDate: DateTime(
            parsedDate.year,
            parsedDate.month,
            parsedDate.day,
          ),
          expenseTime: (expenseTime != null && expenseTime.isNotEmpty)
              ? expenseTime
              : null,
          currencyCode: owner.currencyCode,
        );

        final saved = await _saveUseCaseProvider().execute(
          draft: draft,
          userId: owner.userId,
          confirmed: true,
        );
        _onExpenseSavedFromNative?.call(owner.userId);
        if (!_expenseSavedController.isClosed) {
          _expenseSavedController.add(owner.userId);
        }

        return {
          'id': saved.id,
          'amount': saved.amount,
          'category': saved.category,
          'paymentMethod': saved.paymentMethod,
          'description': saved.description,
          'expenseDate': saved.expenseDate.toIso8601String().split('T')[0],
          'expenseTime': saved.expenseTime,
          'idempotencyKey': saved.idempotencyKey,
        };

      default:
        throw MissingPluginException(
          'Method ${call.method} not implemented on $channelName',
        );
    }
  }

  Future<_AuthenticatedOwner> _resolveAuthenticatedOwner() async {
    final client = _supabaseClientProvider();
    var session = client.auth.currentSession;

    if (session == null) {
      throw PlatformException(
        code: 'AUTH_REQUIRED',
        message: 'Please open Haptic One and sign in first.',
      );
    }

    if (session.isExpired) {
      try {
        final refreshed = await client.auth.refreshSession();
        session = refreshed.session ?? client.auth.currentSession;
      } catch (e) {
        throw PlatformException(
          code: 'AUTH_EXPIRED',
          message:
              'Your Haptic One session has expired. Please open the app and sign in again.',
        );
      }
    }

    final authUserId = session?.user.id ?? '';
    if (authUserId.isEmpty) {
      throw PlatformException(
        code: 'AUTH_REQUIRED',
        message: 'Please open Haptic One and sign in first.',
      );
    }

    Map<String, dynamic>? userMap;
    try {
      final response = await client
          .from('users')
          .select('id, role, currency_code')
          .eq('auth_user_id', authUserId)
          .maybeSingle();
      if (response != null) {
        userMap = Map<String, dynamic>.from(response);
      }
    } catch (e) {
      AppLogger.warning('Voice bridge users lookup failed: $e');
    }

    if (userMap == null) {
      try {
        final rpcResponse = await client.rpc('get_my_profile').maybeSingle();
        if (rpcResponse != null) {
          userMap = Map<String, dynamic>.from(rpcResponse);
        }
      } catch (_) {}
    }

    if (userMap == null) {
      throw PlatformException(
        code: 'PROFILE_NOT_FOUND',
        message: 'Owner profile not found. Please open Haptic One and sign in.',
      );
    }

    final role = (userMap['role'] as String? ?? '').toLowerCase();
    if (role != 'owner') {
      throw PlatformException(
        code: 'FORBIDDEN',
        message: 'Personal Expense voice entry is restricted to owners only.',
      );
    }

    final userId = (userMap['id'] as String? ?? '').trim();
    if (userId.isEmpty) {
      throw PlatformException(
        code: 'PROFILE_NOT_FOUND',
        message: 'Invalid owner profile.',
      );
    }

    final currencyCode =
        (userMap['currency_code'] as String? ?? 'INR').trim().toUpperCase();

    return _AuthenticatedOwner(
      userId: userId,
      currencyCode: currencyCode.isEmpty ? 'INR' : currencyCode,
    );
  }
}

class _AuthenticatedOwner {
  final String userId;
  final String currencyCode;

  const _AuthenticatedOwner({
    required this.userId,
    required this.currencyCode,
  });
}

/// Initializes a headless Dart isolate when native Siri / App Intents launch
/// the app process without a visible Flutter UI.
Future<void> runVoiceExpenseBackgroundEntrypoint() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    if (!dotenv.isInitialized) {
      await dotenv.load(fileName: '.env');
    }
  } catch (e) {
    AppLogger.warning('Voice background dotenv load: $e');
  }

  SupabaseClient? existingClient;
  try {
    existingClient = Supabase.instance.client;
  } catch (_) {
    existingClient = null;
  }

  if (existingClient == null) {
    final url = dotenv.env['SUPABASE_URL'] ?? '';
    final key = dotenv.env['PUBLISHABLE_KEY'] ?? '';
    if (url.isEmpty || key.isEmpty) {
      throw ServerException('Missing Supabase configuration.');
    }
    await Supabase.initialize(url: url, publishableKey: key);
  }

  final client = Supabase.instance.client;
  final datasource = PersonalExpenseRemoteDatasourceImpl(supabaseClient: client);
  final repository = PersonalExpenseRepositoryImpl(
    remoteDataSource: datasource,
  );
  final parseUseCase = ParseVoiceExpenseUseCase(repository: repository);
  final saveUseCase = SaveVoiceExpenseUseCase(repository: repository);

  final bridge = VoiceExpenseNativeBridge(
    supabaseClientProvider: () => client,
    repositoryProvider: () => repository,
    parseUseCaseProvider: () => parseUseCase,
    saveUseCaseProvider: () => saveUseCase,
  );
  bridge.initialize();
  await bridge.signalHeadlessReady();
}
