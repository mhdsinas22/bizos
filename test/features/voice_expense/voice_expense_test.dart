import 'package:bizos/core/exceptions/auth_exceptions.dart';
import 'package:bizos/core/utils/currency_formatter.dart';
import 'package:bizos/features/auth/data/models/user_model.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_event.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_state.dart';
import 'package:bizos/features/personal_expense/data/models/personal_expense_model.dart';
import 'package:bizos/features/personal_expense/domain/entities/personal_expense_category_entity.dart';
import 'package:bizos/features/personal_expense/domain/entities/personal_expense_entity.dart';
import 'package:bizos/features/personal_expense/domain/repository/personal_expense_repository.dart';
import 'package:bizos/features/personal_expense/presentation/bloc/personal_expense_bloc.dart';
import 'package:bizos/features/personal_expense/presentation/bloc/personal_expense_event.dart';
import 'package:bizos/features/personal_expense/presentation/bloc/personal_expense_state.dart';
import 'package:bizos/features/voice_expense/data/datasources/voice_expense_native_bridge.dart';
import 'package:bizos/features/voice_expense/domain/entities/voice_expense_draft.dart';
import 'package:bizos/features/voice_expense/domain/services/category_matcher.dart';
import 'package:bizos/features/voice_expense/domain/services/voice_expense_parser.dart';
import 'package:bizos/features/voice_expense/domain/usecases/parse_voice_expense_usecase.dart';
import 'package:bizos/features/voice_expense/domain/usecases/save_voice_expense_usecase.dart';
import 'package:bizos/features/voice_expense/presentation/bloc/voice_expense_bloc.dart';
import 'package:bizos/features/voice_expense/presentation/bloc/voice_expense_event.dart';
import 'package:bizos/features/voice_expense/presentation/bloc/voice_expense_state.dart';
import 'package:bizos/features/voice_expense/presentation/pages/voice_expense_assistant_page.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

class _FakePersonalExpenseRepository implements PersonalExpenseRepository {
  List<PersonalExpenseCategoryEntity> categories;
  final List<PersonalExpenseEntity> savedExpenses = [];
  final Set<String> _idempotencyKeys = {};
  Object? errorOnGetCategories;
  Object? errorOnAddExpense;
  int addCalls = 0;

  _FakePersonalExpenseRepository({
    List<PersonalExpenseCategoryEntity>? categories,
  }) : categories = categories ?? _defaultCategories();

  static List<PersonalExpenseCategoryEntity> _defaultCategories() => [
    PersonalExpenseCategoryEntity(
      id: 'sys-food',
      name: 'Food',
      isSystem: true,
      createdAt: DateTime(2026, 1, 1),
    ),
    PersonalExpenseCategoryEntity(
      id: 'sys-travel',
      name: 'Travel',
      isSystem: true,
      createdAt: DateTime(2026, 1, 1),
    ),
    PersonalExpenseCategoryEntity(
      id: 'sys-fuel',
      name: 'Fuel',
      isSystem: true,
      createdAt: DateTime(2026, 1, 1),
    ),
    PersonalExpenseCategoryEntity(
      id: 'sys-shopping',
      name: 'Shopping',
      isSystem: true,
      createdAt: DateTime(2026, 1, 1),
    ),
    PersonalExpenseCategoryEntity(
      id: 'sys-medical',
      name: 'Medical',
      isSystem: true,
      createdAt: DateTime(2026, 1, 1),
    ),
    PersonalExpenseCategoryEntity(
      id: 'sys-other',
      name: 'Other',
      isSystem: true,
      createdAt: DateTime(2026, 1, 1),
    ),
  ];

  @override
  Future<List<PersonalExpenseCategoryEntity>> getCategories(
    String userId,
  ) async {
    if (errorOnGetCategories != null) throw errorOnGetCategories!;
    return categories;
  }

  @override
  Future<void> addExpense(PersonalExpenseEntity expense, String userId) async {
    addCalls++;
    if (errorOnAddExpense != null) throw errorOnAddExpense!;
    final key = expense.idempotencyKey;
    if (key != null && key.isNotEmpty) {
      if (_idempotencyKeys.contains(key)) {
        // Mirrors DB unique index idempotent behavior
        return;
      }
      _idempotencyKeys.add(key);
    }
    savedExpenses.add(expense);
  }

  @override
  Future<List<PersonalExpenseEntity>> getExpenses(String userId) async =>
      List.unmodifiable(savedExpenses);

  @override
  Future<PersonalExpenseCategoryEntity> addCategory(
    PersonalExpenseCategoryEntity category,
    String userId,
  ) async => category;

  @override
  Future<void> deleteCategory(String categoryId, String userId) async {}

  @override
  Future<void> deleteExpense(String expenseId, String userId) async {}

  @override
  Future<Map<String, double>> getCategoryAnalytics(String userId) async => {};

  @override
  Future<List<PersonalExpenseEntity>> getFilteredExpenses(
    String userId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async => List.unmodifiable(savedExpenses);

  @override
  Future<bool> isCategoryUsed(String categoryName, String userId) async =>
      false;

  @override
  Future<void> updateCategory(
    PersonalExpenseCategoryEntity category,
    String userId,
  ) async {}

  @override
  Future<void> updateExpense(
    PersonalExpenseEntity expense,
    String userId,
  ) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final fixedNow = DateTime(2026, 12, 5, 10, 30);
  late VoiceExpenseParser parser;
  late CategoryMatcher matcher;

  setUp(() {
    parser = VoiceExpenseParser(nowProvider: () => fixedNow);
    matcher = CategoryMatcher();
  });

  group('1. Amount extraction & 8. Date/Time & 7. Payment method', () {
    test(
      'extracts INR amounts across formats without leaking date/time digits',
      () {
        final p1 = parser.parse('Add 250 rupees petrol expense.');
        expect(p1.amount, 250.0);
        expect(p1.categoryHint, 'petrol');
        expect(p1.paymentMethod, 'Cash');
        expect(p1.isPaymentMethodExplicit, isFalse);

        final p2 = parser.parse('Add ₹1,250.50 for dinner at 8:30 pm');
        expect(p2.amount, 1250.50);
        expect(p2.expenseTime, '20:30:00');
        expect(p2.categoryHint, 'dinner');

        final p3 = parser.parse('Rs. 500 food expense paid by UPI');
        expect(p3.amount, 500.0);
        expect(p3.paymentMethod, 'UPI');
        expect(p3.isPaymentMethodExplicit, isTrue);
        expect(p3.categoryHint, 'food');
      },
    );

    test('detects all supported payment methods', () {
      expect(parser.parse('200 food by GPay').paymentMethod, 'UPI');
      expect(parser.parse('200 food via cash').paymentMethod, 'Cash');
      expect(
        parser.parse('200 shopping using credit card').paymentMethod,
        'Credit Card',
      );
      expect(
        parser.parse('200 shopping with debit card').paymentMethod,
        'Debit Card',
      );
      expect(
        parser.parse('200 rent via bank transfer').paymentMethod,
        'Bank Transfer',
      );
      expect(parser.parse('200 rent by cheque').paymentMethod, 'Cheque');
      expect(parser.parse('200 food via wallet').paymentMethod, 'Wallet');
    });

    test('recognizes today, yesterday, N days ago, and explicit dates', () {
      final yesterday = parser.parse(
        'Yesterday I spent 1200 rupees on shopping.',
      );
      expect(yesterday.amount, 1200.0);
      expect(yesterday.expenseDate, DateTime(2026, 12, 4));
      expect(yesterday.categoryHint, 'shopping');

      final today = parser.parse('Today I spent 150 rupees on lunch.');
      expect(today.amount, 150.0);
      expect(today.expenseDate, DateTime(2026, 12, 5));
      expect(today.categoryHint, 'lunch');

      final daysAgo = parser.parse('3 days ago spent 400 on cab');
      expect(daysAgo.amount, 400.0);
      expect(daysAgo.expenseDate, DateTime(2026, 12, 2));

      final explicitIso = parser.parse('2026-11-28 spent 900 on medical');
      expect(explicitIso.amount, 900.0);
      expect(explicitIso.expenseDate, DateTime(2026, 11, 28));
    });

    test('flags zero and negative amounts as invalid', () {
      final zero = parser.parse('Add 0 rupees petrol expense');
      expect(zero.hasInvalidAmount, isTrue);
      expect(zero.amount, isNull);

      final negative = parser.parse('Add -50 rupees food expense');
      expect(negative.hasInvalidAmount, isTrue);
      expect(negative.amount, isNull);
    });
  });

  group('2. Dynamic Category Matching, 3. Custom Categories & 6. Ambiguity', () {
    test(
      'matches case-insensitively and applies aliases only when target exists',
      () {
        final categories = _FakePersonalExpenseRepository._defaultCategories();

        final petrol = matcher.match(
          spokenText: 'petrol',
          categories: categories,
        );
        expect(petrol.status, CategoryMatchStatus.matched);
        expect(petrol.matchedCategory?.name, 'Fuel');

        final gas = matcher.match(spokenText: 'GAS', categories: categories);
        expect(gas.status, CategoryMatchStatus.matched);
        expect(gas.matchedCategory?.name, 'Fuel');

        final restaurant = matcher.match(
          spokenText: 'restaurant',
          categories: categories,
        );
        expect(restaurant.status, CategoryMatchStatus.matched);
        expect(restaurant.matchedCategory?.name, 'Food');

        final travelling = matcher.match(
          spokenText: 'travelling',
          categories: categories,
        );
        expect(travelling.status, CategoryMatchStatus.matched);
        expect(travelling.matchedCategory?.name, 'Travel');

        // When Fuel does NOT exist, "petrol" does NOT invent "Fuel"
        final withoutFuel = categories.where((c) => c.name != 'Fuel').toList();
        final missingFuel = matcher.match(
          spokenText: 'petrol',
          categories: withoutFuel,
        );
        expect(missingFuel.status, CategoryMatchStatus.unmatched);
        expect(missingFuel.matchedCategory, isNull);
      },
    );

    test('matches custom user-created categories dynamically', () {
      final customCategories = [
        ..._FakePersonalExpenseRepository._defaultCategories(),
        PersonalExpenseCategoryEntity(
          id: 'custom-gym',
          ownerId: 'owner-1',
          name: 'Gym Membership',
          isSystem: false,
          createdAt: DateTime(2026, 5, 1),
        ),
        PersonalExpenseCategoryEntity(
          id: 'custom-pet',
          ownerId: 'owner-1',
          name: 'Pet Care',
          isSystem: false,
          createdAt: DateTime(2026, 5, 1),
        ),
      ];

      final gymMatch = matcher.match(
        spokenText: 'gym',
        categories: customCategories,
      );
      expect(gymMatch.status, CategoryMatchStatus.matched);
      expect(gymMatch.matchedCategory?.name, 'Gym Membership');
    });

    test(
      'returns ambiguous status instead of auto-picking when multiple categories match',
      () {
        final categories = [
          PersonalExpenseCategoryEntity(
            id: 'c1',
            ownerId: 'owner-1',
            name: 'Car Fuel',
            createdAt: DateTime(2026, 1, 1),
          ),
          PersonalExpenseCategoryEntity(
            id: 'c2',
            ownerId: 'owner-1',
            name: 'Bike Fuel',
            createdAt: DateTime(2026, 1, 1),
          ),
        ];

        final result = matcher.match(
          spokenText: 'petrol',
          categories: categories,
        );
        expect(result.status, CategoryMatchStatus.ambiguous);
        expect(result.matchedCategory, isNull);
        expect(result.candidates.map((c) => c.name), ['Car Fuel', 'Bike Fuel']);
      },
    );
  });

  group('4-13. VoiceExpenseBloc Hybrid Flow, Confirmation, Idempotency & Auth', () {
    late _FakePersonalExpenseRepository repo;
    late ParseVoiceExpenseUseCase parseUseCase;
    late SaveVoiceExpenseUseCase saveUseCase;

    setUp(() {
      repo = _FakePersonalExpenseRepository();
      parseUseCase = ParseVoiceExpenseUseCase(
        repository: repo,
        parser: parser,
        categoryMatcher: matcher,
      );
      saveUseCase = SaveVoiceExpenseUseCase(repository: repo);
    });

    VoiceExpenseBloc buildBloc({VoiceExpenseNativeBridge? bridge}) =>
        VoiceExpenseBloc(
          repository: repo,
          parseUseCase: parseUseCase,
          saveUseCase: saveUseCase,
          nativeBridge: bridge,
        );

    test(
      'asks missing amount first, then missing category, then confirms',
      () async {
        final bloc = buildBloc();
        bloc.add(const VoiceExpenseStarted(userId: 'owner-1'));
        await bloc.stream.firstWhere((s) => s is VoiceExpenseReady);

        // 4. Missing amount and category: "Add expense."
        bloc.add(const VoiceUtteranceSubmitted('Add expense.'));
        final askAmount =
            await bloc.stream.firstWhere((s) => s is VoiceExpenseNeedsFollowUp)
                as VoiceExpenseNeedsFollowUp;
        expect(askAmount.followUpType, VoiceFollowUpType.amount);
        expect(askAmount.promptMessage, 'How much did you spend?');

        // Provide amount -> asks category
        bloc.add(const VoiceUtteranceSubmitted('250 rupees'));
        final askCategory =
            await bloc.stream.firstWhere((s) => s is VoiceExpenseNeedsFollowUp)
                as VoiceExpenseNeedsFollowUp;
        expect(askCategory.followUpType, VoiceFollowUpType.category);
        expect(askCategory.promptMessage, 'Which category?');

        // Provide category -> asks confirmation (NOT saved yet)
        bloc.add(const VoiceUtteranceSubmitted('petrol'));
        final confirm =
            await bloc.stream.firstWhere(
                  (s) => s is VoiceExpenseAwaitingConfirmation,
                )
                as VoiceExpenseAwaitingConfirmation;
        expect(confirm.draft.amount, 250.0);
        expect(confirm.draft.matchedCategory, 'Fuel');
        expect(repo.savedExpenses, isEmpty);

        // 10. Explicit confirmation saves into repository
        bloc.add(const VoiceExpenseConfirmed());
        final saved =
            await bloc.stream.firstWhere((s) => s is VoiceExpenseSaved)
                as VoiceExpenseSaved;
        expect(saved.savedExpense.amount, 250.0);
        expect(saved.savedExpense.category, 'Fuel');
        expect(saved.savedExpense.ownerId, 'owner-1');
        expect(repo.savedExpenses.length, 1);

        await bloc.close();
      },
    );

    test(
      'asks missing amount when category is spoken ("Add petrol expense.")',
      () async {
        final bloc = buildBloc();
        bloc.add(const VoiceExpenseStarted(userId: 'owner-1'));
        await bloc.stream.firstWhere((s) => s is VoiceExpenseReady);

        bloc.add(const VoiceUtteranceSubmitted('Add petrol expense.'));
        final askAmount =
            await bloc.stream.firstWhere((s) => s is VoiceExpenseNeedsFollowUp)
                as VoiceExpenseNeedsFollowUp;
        expect(askAmount.followUpType, VoiceFollowUpType.amount);
        expect(askAmount.draft.matchedCategory, 'Fuel');
        expect(askAmount.promptMessage, 'How much did you spend?');

        await bloc.close();
      },
    );

    test(
      'handles ambiguous category without auto-choosing until user selects',
      () async {
        repo.categories = [
          PersonalExpenseCategoryEntity(
            id: 'c1',
            ownerId: 'owner-1',
            name: 'Office Food',
            createdAt: DateTime(2026, 1, 1),
          ),
          PersonalExpenseCategoryEntity(
            id: 'c2',
            ownerId: 'owner-1',
            name: 'Home Food',
            createdAt: DateTime(2026, 1, 1),
          ),
        ];

        final bloc = buildBloc();
        bloc.add(const VoiceExpenseStarted(userId: 'owner-1'));
        await bloc.stream.firstWhere((s) => s is VoiceExpenseReady);

        bloc.add(const VoiceUtteranceSubmitted('Add 300 rupees food expense'));
        final followUp =
            await bloc.stream.firstWhere((s) => s is VoiceExpenseNeedsFollowUp)
                as VoiceExpenseNeedsFollowUp;
        expect(followUp.followUpType, VoiceFollowUpType.category);
        expect(followUp.draft.ambiguousCategories.map((c) => c.name), [
          'Office Food',
          'Home Food',
        ]);

        bloc.add(const VoiceCategorySelected('Office Food'));
        final confirm =
            await bloc.stream.firstWhere(
                  (s) => s is VoiceExpenseAwaitingConfirmation,
                )
                as VoiceExpenseAwaitingConfirmation;
        expect(confirm.draft.matchedCategory, 'Office Food');

        await bloc.close();
      },
    );

    test(
      'cancels cleanly without saving when user rejects confirmation',
      () async {
        final bloc = buildBloc();
        bloc.add(const VoiceExpenseStarted(userId: 'owner-1'));
        await bloc.stream.firstWhere((s) => s is VoiceExpenseReady);

        bloc.add(
          const VoiceUtteranceSubmitted(
            'Add 250 rupees petrol expense paid by cash.',
          ),
        );
        await bloc.stream.firstWhere(
          (s) => s is VoiceExpenseAwaitingConfirmation,
        );

        bloc.add(const VoiceExpenseCancelled());
        final cancelled =
            await bloc.stream.firstWhere((s) => s is VoiceExpenseReady)
                as VoiceExpenseReady;
        expect(cancelled.wasCancelled, isTrue);
        expect(repo.savedExpenses, isEmpty);

        await bloc.close();
      },
    );

    test(
      'rejects invalid amount and prevents saving incomplete expense',
      () async {
        final bloc = buildBloc();
        bloc.add(const VoiceExpenseStarted(userId: 'owner-1'));
        await bloc.stream.firstWhere((s) => s is VoiceExpenseReady);

        bloc.add(const VoiceUtteranceSubmitted('Add 0 rupees petrol expense'));
        final followUp =
            await bloc.stream.firstWhere((s) => s is VoiceExpenseNeedsFollowUp)
                as VoiceExpenseNeedsFollowUp;
        expect(followUp.followUpType, VoiceFollowUpType.amount);
        expect(followUp.draft.hasInvalidAmount, isTrue);

        bloc.add(const VoiceExpenseConfirmed());
        final err =
            await bloc.stream.firstWhere((s) => s is VoiceExpenseError)
                as VoiceExpenseError;
        expect(err.message, contains('complete amount and category'));
        expect(repo.savedExpenses, isEmpty);

        await bloc.close();
      },
    );

    test(
      '11. prevents duplicate creation on retry via idempotency key',
      () async {
        final draft = VoiceExpenseDraft(
          idempotencyKey: 'voice:v1:fixed-test-key',
          rawUtterance: 'Add 250 rupees petrol expense',
          amount: 250.0,
          matchedCategory: 'Fuel',
          categoryMatchStatus: CategoryMatchStatus.matched,
          paymentMethod: 'Cash',
          description: 'Petrol',
          expenseDate: DateTime(2026, 12, 5),
        );

        await saveUseCase.execute(
          draft: draft,
          userId: 'owner-1',
          confirmed: true,
        );
        await saveUseCase.execute(
          draft: draft,
          userId: 'owner-1',
          confirmed: true,
        );

        expect(repo.addCalls, 2);
        expect(repo.savedExpenses.length, 1);
        expect(
          repo.savedExpenses.single.idempotencyKey,
          'voice:v1:fixed-test-key',
        );
      },
    );

    test(
      '12. PersonalExpenseModel serializes expense_time and idempotency_key',
      () {
        final model = PersonalExpenseModel(
          id: 'exp-1',
          ownerId: 'owner-1',
          amount: 250,
          category: 'Fuel',
          paymentMethod: 'UPI',
          description: 'Petrol',
          expenseDate: DateTime(2026, 12, 5),
          expenseTime: '20:30:00',
          idempotencyKey: 'voice:v1:abc',
          createdAt: DateTime(2026, 12, 5, 20, 30),
        );

        final json = model.toJson();
        expect(json['expense_time'], '20:30:00');
        expect(json['idempotency_key'], 'voice:v1:abc');
        expect(json['payment_method'], 'UPI');
      },
    );

    test(
      '13. fails gracefully on authentication failure or non-owner restriction',
      () async {
        final unauthBloc = buildBloc();
        unauthBloc.add(const VoiceExpenseStarted(userId: ''));
        final unauthErr =
            await unauthBloc.stream.firstWhere((s) => s is VoiceExpenseError)
                as VoiceExpenseError;
        expect(unauthErr.isAuthError, isTrue);
        await unauthBloc.close();

        repo.errorOnGetCategories = ServerException(
          'Access Denied: Personal Expense module is restricted to Owners only.',
        );
        final deniedBloc = buildBloc();
        deniedBloc.add(const VoiceExpenseStarted(userId: 'staff-1'));
        final deniedErr =
            await deniedBloc.stream.firstWhere((s) => s is VoiceExpenseError)
                as VoiceExpenseError;
        expect(deniedErr.isAuthError, isTrue);
        expect(deniedErr.message, contains('Access Denied'));
        await deniedBloc.close();
      },
    );
  });

  group('14. iOS Siri Bridge & 15. Android Voice Integration', () {
    const channel = MethodChannel(VoiceExpenseNativeBridge.channelName);

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('14. iOS Siri bridge rejects unauthenticated calls cleanly', () async {
      final repo = _FakePersonalExpenseRepository();
      final client = SupabaseClient(
        'https://placeholder.supabase.co',
        'anon-placeholder-key',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      );

      final bridge = VoiceExpenseNativeBridge(
        channel: channel,
        supabaseClientProvider: () => client,
        repositoryProvider: () => repo,
        parseUseCaseProvider: () => ParseVoiceExpenseUseCase(
          repository: repo,
          parser: parser,
          categoryMatcher: matcher,
        ),
        saveUseCaseProvider: () => SaveVoiceExpenseUseCase(repository: repo),
      );
      bridge.initialize();

      final codec = const StandardMethodCodec();
      final encodedCall = codec.encodeMethodCall(
        const MethodCall('parseUtterance', {'utterance': 'Add 250 petrol'}),
      );

      ByteData? responseData;
      await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage(
            VoiceExpenseNativeBridge.channelName,
            encodedCall,
            (data) {
              responseData = data;
            },
          );

      expect(responseData, isNotNull);
      expect(
        () => codec.decodeEnvelope(responseData!),
        throwsA(
          isA<PlatformException>().having(
            (e) => e.code,
            'code',
            'AUTH_REQUIRED',
          ),
        ),
      );
      await client.dispose();
    });

    test(
      '15. Android voice recognition bridge captures speech and completes confirmation flow',
      () async {
        final repo = _FakePersonalExpenseRepository();
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async {
              if (call.method == 'startVoiceRecognition') {
                return 'Add 500 rupees food expense paid by UPI';
              }
              if (call.method == 'getPendingVoiceLaunch') {
                return {'autoListen': true};
              }
              return null;
            });

        final client = SupabaseClient(
          'https://placeholder.supabase.co',
          'anon-placeholder-key',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        );

        final bridge = VoiceExpenseNativeBridge(
          channel: channel,
          supabaseClientProvider: () => client,
          repositoryProvider: () => repo,
          parseUseCaseProvider: () => ParseVoiceExpenseUseCase(
            repository: repo,
            parser: parser,
            categoryMatcher: matcher,
          ),
          saveUseCaseProvider: () => SaveVoiceExpenseUseCase(repository: repo),
        );

        final pending = await bridge.getPendingVoiceLaunch();
        expect(pending?['autoListen'], isTrue);

        final bloc = VoiceExpenseBloc(
          repository: repo,
          parseUseCase: ParseVoiceExpenseUseCase(
            repository: repo,
            parser: parser,
            categoryMatcher: matcher,
          ),
          saveUseCase: SaveVoiceExpenseUseCase(repository: repo),
          nativeBridge: bridge,
        );

        bloc.add(const VoiceExpenseStarted(userId: 'owner-1'));
        await bloc.stream.firstWhere((s) => s is VoiceExpenseReady);

        bloc.add(const VoiceListeningRequested());
        final confirm =
            await bloc.stream.firstWhere(
                  (s) => s is VoiceExpenseAwaitingConfirmation,
                )
                as VoiceExpenseAwaitingConfirmation;
        expect(confirm.draft.amount, 500.0);
        expect(confirm.draft.matchedCategory, 'Food');
        expect(confirm.draft.paymentMethod, 'UPI');

        bloc.add(const VoiceExpenseConfirmed());
        final saved =
            await bloc.stream.firstWhere((s) => s is VoiceExpenseSaved)
                as VoiceExpenseSaved;
        expect(saved.savedExpense.amount, 500.0);
        expect(saved.savedExpense.category, 'Food');
        expect(saved.savedExpense.paymentMethod, 'UPI');
        expect(repo.savedExpenses.length, 1);

        await bloc.close();
        await client.dispose();
      },
    );
  });

  group('VoiceExpenseAssistantPage Widget Integration', () {
    testWidgets('shows confirmation card and saves only after explicit tap', (
      tester,
    ) async {
      CurrencyFormatter.setCurrencyCode('INR');

      final repo = _FakePersonalExpenseRepository();
      final voiceBloc = VoiceExpenseBloc(
        repository: repo,
        parseUseCase: ParseVoiceExpenseUseCase(
          repository: repo,
          parser: parser,
          categoryMatcher: matcher,
        ),
        saveUseCase: SaveVoiceExpenseUseCase(repository: repo),
      );
      final authBloc = _MockAuthBloc();
      final expenseBloc = _MockPersonalExpenseBloc();
      addTearDown(() {
        voiceBloc.close();
        authBloc.close();
        expenseBloc.close();
      });

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<PersonalExpenseBloc>.value(value: expenseBloc),
            BlocProvider<VoiceExpenseBloc>.value(value: voiceBloc),
          ],
          child: const MaterialApp(
            home: VoiceExpenseAssistantPage(
              initialUtterance: 'Add 250 rupees petrol expense paid by UPI',
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Confirm Expense'), findsOneWidget);
      expect(find.text('Fuel'), findsOneWidget);
      expect(find.text('Should I save this expense?'), findsOneWidget);
      expect(repo.savedExpenses, isEmpty);

      await tester.ensureVisible(find.text('Save Expense'));
      await tester.tap(find.text('Save Expense'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Expense Saved Successfully'), findsOneWidget);
      expect(repo.savedExpenses.length, 1);
      expect(repo.savedExpenses.single.amount, 250.0);
      expect(repo.savedExpenses.single.category, 'Fuel');
      expect(repo.savedExpenses.single.paymentMethod, 'UPI');
    });
  });
}

class _MockAuthBloc extends Bloc<AuthEvent, AuthState> implements AuthBloc {
  _MockAuthBloc()
    : super(
        AuthAuthenticated(
          UserModel(id: 'owner-1', email: 'owner@haptic.test', role: 'owner'),
        ),
      ) {
    on<AuthEvent>((event, emit) {});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MockPersonalExpenseBloc
    extends Bloc<PersonalExpenseEvent, PersonalExpenseState>
    implements PersonalExpenseBloc {
  _MockPersonalExpenseBloc() : super(PersonalExpenseInitial()) {
    on<PersonalExpenseEvent>((event, emit) {});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
