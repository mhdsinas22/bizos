import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/features/subscription/domain/enities/subscription.dart';
import 'package:bizos/features/subscription/domain/enities/subscription_access.dart';
import 'package:bizos/features/task/presentation/widgets/personal_todo_locked_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SubscriptionAccess - Personal To-Do Access Guard', () {
    test('returns false when subscription is null (Free / Default)', () {
      expect(SubscriptionAccess.canAccessPersonalTodo(null), isFalse);
    });

    test('returns false when subscription plan is free', () {
      final sub = Subscription(
        userId: 'user_123',
        plan: SubscriptionPlan.free,
        status: SubscriptionStatus.active,
      );
      expect(SubscriptionAccess.canAccessPersonalTodo(sub), isFalse);
    });

    test('returns true when subscription plan is premium and active', () {
      final sub = Subscription(
        userId: 'user_123',
        plan: SubscriptionPlan.premium,
        status: SubscriptionStatus.active,
        expiresAt: DateTime.now().add(const Duration(days: 30)),
      );
      expect(SubscriptionAccess.canAccessPersonalTodo(sub), isTrue);
    });

    test('returns true when subscription plan is lifetime', () {
      final sub = Subscription(
        userId: 'user_123',
        plan: SubscriptionPlan.lifetime,
        status: SubscriptionStatus.active,
      );
      expect(SubscriptionAccess.canAccessPersonalTodo(sub), isTrue);
    });
  });

  group('PersonalToDoLockedView Widget', () {
    testWidgets('renders lock badge, explanation and upgrade CTA', (
      tester,
    ) async {
      bool upgradeTapped = false;
      bool compareTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: PersonalToDoLockedView(
              onUpgradePressed: () => upgradeTapped = true,
              onComparePressed: () => compareTapped = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('PREMIUM FEATURE'), findsOneWidget);
      expect(find.text('Personal To-Do is Locked'), findsOneWidget);
      expect(
        find.text(
          'Managing personal tasks, scheduling daily to-dos, and setting recurring reminders is exclusive to Haptic One Premium.',
        ),
        findsOneWidget,
      );
      expect(find.text('Upgrade to Premium'), findsOneWidget);
      expect(find.text('Compare All Plans & Features'), findsOneWidget);

      // Verify perk rows
      expect(
        find.text('Unlimited personal tasks & checklists'),
        findsOneWidget,
      );
      expect(
        find.text('Smart daily & weekly schedule planner'),
        findsOneWidget,
      );
      expect(
        find.text('Priority flags, repeat schedules & reminders'),
        findsOneWidget,
      );

      // Tap Upgrade CTA
      await tester.tap(find.text('Upgrade to Premium'));
      await tester.pumpAndSettle();
      expect(upgradeTapped, isTrue);

      // Tap Compare CTA
      await tester.ensureVisible(find.text('Compare All Plans & Features'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Compare All Plans & Features'));
      await tester.pumpAndSettle();
      expect(compareTapped, isTrue);
    });

    testWidgets('renders cleanly in dark theme without overflow', (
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
            body: PersonalToDoLockedView(
              onUpgradePressed: () {},
              onComparePressed: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Personal To-Do is Locked'), findsOneWidget);
    });
  });
}
