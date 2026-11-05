import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/features/auth/data/models/user_model.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_event.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_state.dart';
import 'package:bizos/features/business/presentation/bloc/business_bloc.dart';
import 'package:bizos/features/business/presentation/bloc/business_event.dart';
import 'package:bizos/features/business/presentation/bloc/business_state.dart';
import 'package:bizos/features/staff/presentation/bloc/staff_bloc.dart';
import 'package:bizos/features/staff/presentation/bloc/staff_event.dart';
import 'package:bizos/features/staff/presentation/bloc/staff_state.dart';
import 'package:bizos/features/staff/presentation/screens/staff_list_view.dart';
import 'package:bizos/features/staff/presentation/widgets/staff_management_locked_view.dart';
import 'package:bizos/features/subscription/domain/enities/subscription.dart';
import 'package:bizos/features/subscription/domain/enities/subscription_access.dart';
import 'package:bizos/features/subscription/presentation/bloc/subscription_bloc.dart';
import 'package:bizos/features/subscription/presentation/bloc/subscription_event.dart';
import 'package:bizos/features/subscription/presentation/bloc/subscription_state.dart';
import 'package:flutter/material.dart';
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

class _FakeStaffBloc extends Bloc<StaffEvent, StaffState> implements StaffBloc {
  _FakeStaffBloc() : super(StaffInitial()) {
    on<StaffEvent>((event, emit) {});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeBusinessBloc extends Bloc<BusinessEvent, BusinessState>
    implements BusinessBloc {
  _FakeBusinessBloc() : super(BusinessInitial()) {
    on<BusinessEvent>((event, emit) {});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('SubscriptionAccess - Staff Management Access Guard', () {
    test('returns false when subscription is null (Free / Default)', () {
      expect(SubscriptionAccess.canAccessStaffManagement(null), isFalse);
    });

    test('returns false when subscription plan is free', () {
      final sub = Subscription(
        userId: 'owner_123',
        plan: SubscriptionPlan.free,
        status: SubscriptionStatus.active,
      );
      expect(SubscriptionAccess.canAccessStaffManagement(sub), isFalse);
    });

    test('returns true when subscription plan is premium and active', () {
      final sub = Subscription(
        userId: 'owner_123',
        plan: SubscriptionPlan.premium,
        status: SubscriptionStatus.active,
        expiresAt: DateTime.now().add(const Duration(days: 30)),
      );
      expect(SubscriptionAccess.canAccessStaffManagement(sub), isTrue);
    });

    test('returns true when subscription plan is lifetime', () {
      final sub = Subscription(
        userId: 'owner_123',
        plan: SubscriptionPlan.lifetime,
        status: SubscriptionStatus.active,
      );
      expect(SubscriptionAccess.canAccessStaffManagement(sub), isTrue);
    });
  });

  group('StaffManagementLockedView Widget', () {
    testWidgets('renders lock badge, value proposition, and upgrade CTA', (
      tester,
    ) async {
      bool upgradeTapped = false;
      bool compareTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: StaffManagementLockedView(
              onUpgradePressed: () => upgradeTapped = true,
              onComparePressed: () => compareTapped = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('PREMIUM FEATURE'), findsOneWidget);
      expect(find.text('Staff Management is Locked'), findsOneWidget);
      expect(
        find.text(
          'Create staff accounts, assign granular role permissions, and delegate operational workflows with Haptic One Premium.',
        ),
        findsOneWidget,
      );
      expect(find.text('Upgrade to Premium'), findsOneWidget);
      expect(find.text('Compare All Plans & Features'), findsOneWidget);

      // Verify perk rows
      expect(
        find.text('Invite and manage multiple staff accounts'),
        findsOneWidget,
      );
      expect(
        find.text('Role-based permissions & granular access control'),
        findsOneWidget,
      );
      expect(
        find.text('Delegate tasks, billing, and operations safely'),
        findsOneWidget,
      );

      // Tap Upgrade CTA
      await tester.tap(find.text('Upgrade to Premium'));
      await tester.pumpAndSettle();
      expect(upgradeTapped, isTrue);

      // Scroll and Tap Compare CTA
      await tester.ensureVisible(find.text('Compare All Plans & Features'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Compare All Plans & Features'));
      await tester.pumpAndSettle();
      expect(compareTapped, isTrue);
    });

    testWidgets('renders cleanly in dark theme on small mobile screens', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: StaffManagementLockedView(
              onUpgradePressed: () {},
              onComparePressed: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Staff Management is Locked'), findsOneWidget);
    });
  });

  group('StaffListView Subscription Integration', () {
    testWidgets('shows StaffManagementLockedView when on Free Plan', (
      tester,
    ) async {
      final ownerUser = UserModel(
        id: 'owner_1',
        email: 'owner@test.com',
        name: 'Owner User',
        role: 'owner',
      );

      final freeSubscription = Subscription(
        userId: 'owner_1',
        plan: SubscriptionPlan.free,
        status: SubscriptionStatus.active,
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: _FakeAuthBloc(ownerUser)),
            BlocProvider<SubscriptionBloc>.value(
              value: _FakeSubscriptionBloc(subscription: freeSubscription),
            ),
            BlocProvider<StaffBloc>.value(value: _FakeStaffBloc()),
            BlocProvider<BusinessBloc>.value(value: _FakeBusinessBloc()),
          ],
          child: const MaterialApp(home: StaffListView(showAppBar: true)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(StaffManagementLockedView), findsOneWidget);
      expect(find.text('Staff Management is Locked'), findsOneWidget);
      // FAB should be hidden when locked
      expect(find.byType(FloatingActionButton), findsNothing);
    });
  });
}
