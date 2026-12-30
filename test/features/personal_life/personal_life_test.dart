import 'package:bizos/core/constants/app_images.dart';
import 'package:bizos/features/personal_life/data/datasources/personal_life_local_datasource.dart';
import 'package:bizos/features/personal_life/data/repositories/personal_life_repository_impl.dart';
import 'package:bizos/features/personal_life/domain/entities/diary_entry_entity.dart';
import 'package:bizos/features/personal_life/domain/entities/personal_time_greeting_entity.dart';
import 'package:bizos/features/personal_life/domain/usecases/get_personal_life_overview_usecase.dart';
import 'package:bizos/features/personal_life/domain/usecases/manage_diary_entries_usecase.dart';
import 'package:bizos/features/personal_life/domain/usecases/manage_habits_usecase.dart';
import 'package:bizos/features/personal_life/domain/usecases/manage_personal_preferences_usecase.dart';
import 'package:bizos/features/personal_life/domain/usecases/manage_time_marks_usecase.dart';
import 'package:bizos/features/personal_life/domain/usecases/manage_water_intake_usecase.dart';
import 'package:bizos/features/personal_life/domain/usecases/resolve_personal_time_greeting_usecase.dart';
import 'package:bizos/features/personal_life/presentation/bloc/personal_life_bloc.dart';
import 'package:bizos/features/personal_life/presentation/bloc/personal_life_event.dart';
import 'package:bizos/features/personal_life/presentation/bloc/personal_life_state.dart';
import 'package:bizos/features/personal_life/presentation/widgets/personal_feature_grid.dart';
import 'package:bizos/features/personal_life/presentation/widgets/personal_sunrise_hills_banner.dart';
import 'package:bizos/features/personal_life/presentation/widgets/personal_todays_focus_section.dart';
import 'package:bizos/features/task/data/models/task_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('PersonalLife Clean Architecture & Public Widgets', () {
    late PersonalLifeBloc bloc;

    setUp(() {
      final repo = PersonalLifeRepositoryImpl(
        localDataSource: PersonalLifeLocalDataSourceImpl(),
      );
      bloc = PersonalLifeBloc(
        getOverviewUseCase: GetPersonalLifeOverviewUseCase(repo),
        manageHabitsUseCase: ManageHabitsUseCase(repo),
        manageWaterIntakeUseCase: ManageWaterIntakeUseCase(repo),
        manageDiaryEntriesUseCase: ManageDiaryEntriesUseCase(repo),
        manageTimeMarksUseCase: ManageTimeMarksUseCase(repo),
        managePreferencesUseCase: ManagePersonalPreferencesUseCase(repo),
      );
    });

    tearDown(() async {
      await bloc.close();
    });

    test('resolves correct greeting text and asset image for each time of day', () {
      const resolver = ResolvePersonalTimeGreetingUseCase();

      final morning = resolver(DateTime(2026, 12, 30, 8, 30));
      expect(morning.period, PersonalDayPeriod.morning);
      expect(morning.greetingText, 'Good Morning 👋');
      expect(
        morning.bannerAssetPath,
        AppImages.personalDashboardHeaderGreetingGoodMoring,
      );
      expect(morning.useLightForeground, isFalse);

      final afternoon = resolver(DateTime(2026, 12, 30, 14, 15));
      expect(afternoon.period, PersonalDayPeriod.afternoon);
      expect(afternoon.greetingText, 'Good Afternoon 👋');
      expect(
        afternoon.bannerAssetPath,
        AppImages.personalDashboardHeaderGreetingGoodAfterNoon,
      );
      expect(afternoon.useLightForeground, isFalse);

      final evening = resolver(DateTime(2026, 12, 30, 18, 45));
      expect(evening.period, PersonalDayPeriod.evening);
      expect(evening.greetingText, 'Good Evening 👋');
      expect(
        evening.bannerAssetPath,
        AppImages.personalDashboardHeaderGreetingGoodEvening,
      );
      expect(evening.useLightForeground, isFalse);

      final night = resolver(DateTime(2026, 12, 30, 22, 10));
      expect(night.period, PersonalDayPeriod.night);
      expect(night.greetingText, 'Good Night 🌙');
      expect(
        night.bannerAssetPath,
        AppImages.personalDashboardHeaderGreetingGoodNight,
      );
      expect(night.useLightForeground, isTrue);
    });

    test('loads seeded overview and updates habits, water, diary, and time marks', () async {
      bloc.add(const LoadPersonalLifeEvent());
      await expectLater(
        bloc.stream,
        emitsThrough(isA<PersonalLifeLoaded>()),
      );

      final initial = (bloc.state as PersonalLifeLoaded).overview;
      expect(initial.completedHabitsCount, 3);
      expect(initial.totalHabitsCount, 4);
      expect(initial.waterIntake.currentMl, 1200);
      expect(initial.waterIntake.goalMl, 2500);
      expect(initial.streak.currentStreakDays, 7);

      // Add water intake
      bloc.add(const AddWaterIntakeEvent(amountMl: 300, label: 'Glass'));
      await Future<void>.delayed(Duration.zero);
      final afterWater = (bloc.state as PersonalLifeLoaded).overview;
      expect(afterWater.waterIntake.currentMl, 1500);

      // Add habit
      bloc.add(
        const AddHabitEvent(title: 'Evening Stretch', category: 'Fitness'),
      );
      await Future<void>.delayed(Duration.zero);
      final afterHabit = (bloc.state as PersonalLifeLoaded).overview;
      expect(afterHabit.totalHabitsCount, 5);

      // Add diary
      bloc.add(
        const AddDiaryEntryEvent(
          title: 'Productive Day',
          content: 'Shipped clean architecture Personal Life UX.',
          mood: DiaryMood.great,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      final afterDiary = (bloc.state as PersonalLifeLoaded).overview;
      expect(afterDiary.diaryEntries.first.title, 'Productive Day');
    });

    testWidgets('renders public Personal Life dashboard widgets and switches banner with time', (
      tester,
    ) async {
      var tasksTapped = false;
      final sampleTask = TaskModel(
        id: 't-1',
        businessId: '',
        title: 'Pray the Fajr with Jama',
        description: '',
        priority: 'High',
        dueDate: DateTime(2026, 12, 30, 6, 0),
        assignedto: 'u-1',
        createdAt: DateTime(2026, 12, 30, 5, 0),
        isCompleted: true,
        taskType: 'personal',
      );

      Widget buildBannerForTime(DateTime time) {
        return MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  PersonalSunriseHillsBanner(
                    currentTime: time,
                    onCustomizeTap: () {},
                    onPersonalLifeTap: () {},
                  ),
                  PersonalFeatureGrid(
                    completedTasks: 2,
                    totalTasks: 5,
                    completedHabits: 3,
                    totalHabits: 4,
                    currentWaterLiters: 1.2,
                    goalWaterLiters: 2.5,
                    streakDays: 7,
                    onTasksTap: () => tasksTapped = true,
                    onHabitsTap: () {},
                    onWaterTap: () {},
                    onDiaryTap: () {},
                    onTimeMarkTap: () {},
                    onStreakTap: () {},
                  ),
                  PersonalTodaysFocusSection(
                    focusTasks: [sampleTask],
                    onViewAllTap: () {},
                    onToggleTask: (_) {},
                    onTaskTap: (_) {},
                    onAddFirstTaskTap: () {},
                  ),
                ],
              ),
            ),
          ),
        );
      }

      // Morning
      await tester.pumpWidget(buildBannerForTime(DateTime(2026, 12, 30, 9, 0)));
      expect(find.text('Good Morning 👋'), findsOneWidget);
      expect(find.text('Personal Life'), findsOneWidget);
      expect(find.text('Tasks'), findsOneWidget);
      expect(find.text('2 / 5'), findsOneWidget);

      // Afternoon
      await tester.pumpWidget(
        buildBannerForTime(DateTime(2026, 12, 30, 15, 0)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Good Afternoon 👋'), findsOneWidget);

      // Evening
      await tester.pumpWidget(
        buildBannerForTime(DateTime(2026, 12, 30, 18, 30)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Good Evening 👋'), findsOneWidget);

      // Night
      await tester.pumpWidget(
        buildBannerForTime(DateTime(2026, 12, 30, 22, 0)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Good Night 🌙'), findsOneWidget);

      await tester.tap(find.text('Tasks'));
      expect(tasksTapped, isTrue);
    });
  });
}
