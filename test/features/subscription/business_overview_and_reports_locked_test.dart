import 'package:bizos/features/auth/data/models/user_model.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_event.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_state.dart';
import 'package:bizos/features/business/presentation/widgets/business_overview_card.dart';
import 'package:bizos/features/reports/presentation/screens/reports_screen.dart';
import 'package:bizos/features/reports/presentation/widgets/reports_locked_view.dart';
import 'package:bizos/features/subscription/domain/enities/subscription.dart';
import 'package:bizos/features/subscription/domain/enities/subscription_access.dart';
import 'package:bizos/features/subscription/presentation/bloc/subscription_bloc.dart';
import 'package:bizos/features/subscription/presentation/bloc/subscription_event.dart';
import 'package:bizos/features/subscription/presentation/bloc/subscription_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeSubscriptionBloc extends Bloc<SubscriptionEvent, SubscriptionState>
    implements SubscriptionBloc {
  _FakeSubscriptionBloc({required Subscription? subscription})
    : super(
        SubscriptionState(
          status: SubscriptionStateStatus.loaded,
          subscription: subscription,
        ),
      ) {
    on<SubscriptionEvent>((event, emit) {});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAuthBloc extends Bloc<AuthEvent, AuthState> implements AuthBloc {
  _FakeAuthBloc(UserModel user) : super(AuthAuthenticated(user)) {
    on<AuthEvent>((event, emit) {});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('SubscriptionAccess - Business Overview & Reports Access Guard', () {
    test('returns false when subscription is null (Free / Default)', () {
      expect(SubscriptionAccess.canAccessBusinessOverview(null), isFalse);
      expect(SubscriptionAccess.canAccessReports(null), isFalse);
    });

    test('returns false when subscription plan is free', () {
      final sub = Subscription(
        userId: 'user_123',
        plan: SubscriptionPlan.free,
        status: SubscriptionStatus.active,
      );
      expect(SubscriptionAccess.canAccessBusinessOverview(sub), isFalse);
      expect(SubscriptionAccess.canAccessReports(sub), isFalse);
    });

    test('returns true when subscription plan is premium and active', () {
      final sub = Subscription(
        userId: 'user_123',
        plan: SubscriptionPlan.premium,
        status: SubscriptionStatus.active,
        expiresAt: DateTime.now().add(const Duration(days: 30)),
      );
      expect(SubscriptionAccess.canAccessBusinessOverview(sub), isTrue);
      expect(SubscriptionAccess.canAccessReports(sub), isTrue);
    });

    test('returns true when subscription plan is lifetime', () {
      final sub = Subscription(
        userId: 'user_123',
        plan: SubscriptionPlan.lifetime,
        status: SubscriptionStatus.active,
      );
      expect(SubscriptionAccess.canAccessBusinessOverview(sub), isTrue);
      expect(SubscriptionAccess.canAccessReports(sub), isTrue);
    });
  });

  group('ReportsLockedView Widget Tests', () {
    testWidgets('renders title, perks, and responds to upgrade click', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      bool upgradeClicked = false;
      bool compareClicked = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ReportsLockedView(
              onUpgradePressed: () => upgradeClicked = true,
              onComparePressed: () => compareClicked = true,
            ),
          ),
        ),
      );

      expect(find.text('PREMIUM FEATURE'), findsOneWidget);
      expect(find.text('Reports & Analytics is Locked'), findsOneWidget);
      expect(
        find.text('Complete Business Analytics & Financial Statements'),
        findsOneWidget,
      );
      expect(
        find.text('Export executive-ready PDF & Excel reports'),
        findsOneWidget,
      );

      // Tap Upgrade Button
      final upgradeBtn = find.text('Upgrade to Premium');
      expect(upgradeBtn, findsOneWidget);
      await tester.tap(upgradeBtn);
      await tester.pump();
      expect(upgradeClicked, isTrue);

      // Tap Compare Button
      final compareBtn = find.text('Compare All Plans & Features');
      expect(compareBtn, findsOneWidget);
      await tester.tap(compareBtn);
      await tester.pump();
      expect(compareClicked, isTrue);
    });
  });

  group('BusinessOverviewCard - Locked vs Unlocked Presentation', () {
    testWidgets('renders unlocked card normally when isLocked is false', (
      tester,
    ) async {
      bool overviewTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BusinessOverviewCard(
              totalRevenue: 150000,
              totalExpenses: 50000,
              netProfit: 100000,
              totalInvoices: 42,
              isLocked: false,
              onOverviewTap: () => overviewTapped = true,
            ),
          ),
        ),
      );

      expect(find.text('Overview'), findsOneWidget);
      expect(find.text('Total Revenue'), findsOneWidget);
      expect(find.text('Total Expenses'), findsOneWidget);
      expect(find.text('Net Profit'), findsOneWidget);
      expect(find.text('Total Invoices'), findsOneWidget);

      // Lock badge should not be present
      expect(find.text('PREMIUM'), findsNothing);
      expect(find.text('Upgrade to Premium to View Overview'), findsNothing);

      await tester.tap(find.text('Overview'));
      await tester.pump();
      expect(overviewTapped, isTrue);
    });

    testWidgets('renders locked badge and overlay when isLocked is true', (
      tester,
    ) async {
      bool lockedTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BusinessOverviewCard(
              totalRevenue: 150000,
              totalExpenses: 50000,
              netProfit: 100000,
              totalInvoices: 42,
              isLocked: true,
              onLockedTap: () => lockedTapped = true,
            ),
          ),
        ),
      );

      expect(find.text('Overview'), findsOneWidget);
      expect(find.text('PREMIUM'), findsOneWidget);
      expect(find.text('Upgrade to Premium to View Overview'), findsOneWidget);

      // Tapping the locked overlay triggers onLockedTap
      await tester.tap(find.text('Upgrade to Premium to View Overview'));
      await tester.pump();
      expect(lockedTapped, isTrue);
    });
  });

  group('ReportsScreen with Free Plan', () {
    testWidgets('renders ReportsLockedView when user is on Free plan', (
      tester,
    ) async {
      final user = UserModel(
        id: 'user_1',
        name: 'Alex Owner',
        email: 'alex@example.com',
        role: 'owner',
      );

      final freeSub = Subscription(
        userId: 'user_1',
        plan: SubscriptionPlan.free,
        status: SubscriptionStatus.active,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: MultiBlocProvider(
            providers: [
              BlocProvider<AuthBloc>.value(value: _FakeAuthBloc(user)),
              BlocProvider<SubscriptionBloc>.value(
                value: _FakeSubscriptionBloc(subscription: freeSub),
              ),
            ],
            child: const ReportsScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Reports & Analytics'), findsOneWidget);
      expect(find.byType(ReportsLockedView), findsOneWidget);
      expect(find.text('Reports & Analytics is Locked'), findsOneWidget);
    });
  });
}
