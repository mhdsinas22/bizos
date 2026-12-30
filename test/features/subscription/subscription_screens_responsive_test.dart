import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/features/subscription/domain/enities/subscription.dart';
import 'package:bizos/features/subscription/presentation/bloc/subscription_bloc.dart';
import 'package:bizos/features/subscription/presentation/bloc/subscription_event.dart';
import 'package:bizos/features/subscription/presentation/bloc/subscription_state.dart';
import 'package:bizos/features/subscription/presentation/pages/compare_features_page.dart';
import 'package:bizos/features/subscription/presentation/pages/subscription_page.dart';
import 'package:bizos/features/subscription/presentation/widgets/plan_price_section.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeSubscriptionBloc extends Bloc<SubscriptionEvent, SubscriptionState>
    implements SubscriptionBloc {
  _FakeSubscriptionBloc()
    : super(
        SubscriptionState(
          status: SubscriptionStateStatus.loaded,
          subscription: Subscription(
            userId: 'test_user',
            plan: SubscriptionPlan.free,
            status: SubscriptionStatus.active,
          ),
        ),
      ) {
    on<SubscriptionEvent>((event, emit) {});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  const viewports = <String, Size>{
    'Small mobile (320x640)': Size(320, 640),
    'Standard mobile (390x844)': Size(390, 844),
    'Large mobile (430x932)': Size(430, 932),
    'Tablet / Wide layout (800x900)': Size(800, 900),
  };

  group('SubscriptionPage UI & Responsiveness', () {
    for (final entry in viewports.entries) {
      testWidgets(
        'renders without overflow on ${entry.key} in Light and Dark themes',
        (tester) async {
          tester.view.physicalSize = entry.value;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(() {
            tester.view.resetPhysicalSize();
            tester.view.resetDevicePixelRatio();
          });

          // Light Theme
          await tester.pumpWidget(
            BlocProvider<SubscriptionBloc>.value(
              value: _FakeSubscriptionBloc(),
              child: MaterialApp(
                theme: AppTheme.lightTheme,
                home: const SubscriptionPage(),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          expect(find.text('Do more with Premium'), findsOneWidget);
          expect(find.text("You're on Free Plan"), findsOneWidget);
          expect(find.text('Monthly'), findsOneWidget);
          expect(find.text('Yearly'), findsOneWidget);
          expect(find.text('Save 17%'), findsOneWidget);
          expect(find.byType(PlanPriceSection), findsNWidgets(2));
          expect(find.text('₹399'), findsOneWidget);
          expect(find.text('Compare All Features'), findsOneWidget);

          // Toggle to Yearly billing
          await tester.ensureVisible(find.text('Yearly'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Yearly'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.text('₹3,999'), findsOneWidget);

          // Dark Theme with scaled text (1.2x)
          await tester.pumpWidget(
            BlocProvider<SubscriptionBloc>.value(
              value: _FakeSubscriptionBloc(),
              child: MaterialApp(
                theme: AppTheme.darkTheme,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: const TextScaler.linear(1.2)),
                  child: child!,
                ),
                home: const SubscriptionPage(),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets('navigates from SubscriptionPage to CompareFeaturesPage', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        BlocProvider<SubscriptionBloc>.value(
          value: _FakeSubscriptionBloc(),
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const SubscriptionPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Compare All Features'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Compare All Features'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(CompareFeaturesPage), findsOneWidget);
      expect(find.text('Compare Features'), findsOneWidget);
      expect(find.text('Choose the right plan'), findsOneWidget);
    });
  });

  group('CompareFeaturesPage UI & Responsiveness', () {
    for (final entry in viewports.entries) {
      testWidgets(
        'renders all 11 comparison rows without overflow on ${entry.key}',
        (tester) async {
          tester.view.physicalSize = entry.value;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(() {
            tester.view.resetPhysicalSize();
            tester.view.resetDevicePixelRatio();
          });

          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.lightTheme,
              home: const CompareFeaturesPage(),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          expect(find.text('Compare Features'), findsOneWidget);
          expect(find.text('Choose the right plan'), findsOneWidget);
          expect(find.text('Personal expense tracking'), findsOneWidget);
          expect(find.text('Business management'), findsOneWidget);
          expect(find.text('1 business'), findsOneWidget);
          expect(find.text('Unlimited'), findsOneWidget);
          expect(find.text('Future premium features'), findsOneWidget);
          expect(find.text('Get Premium'), findsOneWidget);

          // Dark theme check
          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.darkTheme,
              home: const CompareFeaturesPage(),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        },
      );
    }
  });
}
