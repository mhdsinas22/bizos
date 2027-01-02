import 'package:bizos/core/constants/app_images.dart';
import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/core/widgets/voryn_bottom_nav_bar.dart';
import 'package:bizos/features/habits/domain/entities/habit_level_entity.dart';
import 'package:bizos/features/habits/domain/entities/personal_habit_entity.dart';
import 'package:bizos/features/habits/domain/repositories/habits_repository.dart';
import 'package:bizos/features/habits/domain/services/habit_analytics_calculator.dart';
import 'package:bizos/features/habits/domain/services/habit_mentor_analyzer.dart';
import 'package:bizos/features/habits/presentation/bloc/habits_bloc.dart';
import 'package:bizos/features/habits/presentation/bloc/habits_event.dart';
import 'package:bizos/features/habits/presentation/pages/add_edit_habit_page.dart';
import 'package:bizos/features/habits/presentation/pages/habit_detail_page.dart';
import 'package:bizos/features/habits/presentation/pages/habit_insights_page.dart';
import 'package:bizos/features/habits/presentation/pages/habits_all_list_page.dart';
import 'package:bizos/features/habits/presentation/pages/habits_overview_page.dart';
import 'package:bizos/features/habits/presentation/utils/habit_insights_pdf_generator.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class FakeHabitsRepository implements HabitsRepository {
  final List<PersonalHabitEntity> habits = [];
  final List<PersonalHabitCompletionEntity> completions = [];
  int _idSeq = 1;

  FakeHabitsRepository() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    habits.addAll([
      PersonalHabitEntity(
        id: 'h-quran',
        ownerId: 'owner-1',
        name: 'Read the Quran',
        iconKey: 'book',
        frequencyType: HabitFrequencyType.daily,
        scheduledDays: const [1, 2, 3, 4, 5, 6, 7],
        targetLabel: '15 min',
        targetMinutes: 15,
        startDate: today.subtract(const Duration(days: 30)),
        createdAt: today.subtract(const Duration(days: 30)),
        updatedAt: today,
      ),
      PersonalHabitEntity(
        id: 'h-workout',
        ownerId: 'owner-1',
        name: 'Workout',
        iconKey: 'fitness',
        frequencyType: HabitFrequencyType.weekly,
        scheduledDays: const [1, 3, 5, 7],
        targetLabel: '30 min',
        targetMinutes: 30,
        startDate: today.subtract(const Duration(days: 30)),
        createdAt: today.subtract(const Duration(days: 30)),
        updatedAt: today,
      ),
      PersonalHabitEntity(
        id: 'h-water',
        ownerId: 'owner-1',
        name: 'Drink Water',
        iconKey: 'water',
        frequencyType: HabitFrequencyType.daily,
        scheduledDays: const [1, 2, 3, 4, 5, 6, 7],
        targetLabel: '2.5 L',
        startDate: today.subtract(const Duration(days: 10)),
        createdAt: today.subtract(const Duration(days: 10)),
        updatedAt: today,
      ),
    ]);

    // Seed 24 distinct active days for Level 4 (Disciplined)
    for (int i = 0; i < 24; i++) {
      final date = today.subtract(Duration(days: i));
      completions.add(
        PersonalHabitCompletionEntity(
          id: 'c-q-$i',
          habitId: 'h-quran',
          ownerId: 'owner-1',
          completedOn: date,
          durationMinutes: 15,
          xpEarned: 50,
          createdAt: date,
        ),
      );
      if (const [1, 3, 5, 7].contains(date.weekday)) {
        completions.add(
          PersonalHabitCompletionEntity(
            id: 'c-w-$i',
            habitId: 'h-workout',
            ownerId: 'owner-1',
            completedOn: date,
            durationMinutes: 30,
            xpEarned: 50,
            createdAt: date,
          ),
        );
      }
    }
  }

  @override
  Future<HabitsDashboardSnapshot> loadDashboard(String ownerId) async {
    return HabitAnalyticsCalculator.buildSnapshot(
      habits: List.unmodifiable(habits),
      completions: List.unmodifiable(completions),
    );
  }

  @override
  Future<PersonalHabitEntity> createHabit({
    required String ownerId,
    required String name,
    required String iconKey,
    required String colorHex,
    required HabitFrequencyType frequencyType,
    required List<int> scheduledDays,
    String? targetLabel,
    required DateTime startDate,
  }) async {
    final now = DateTime.now();
    final created = PersonalHabitEntity(
      id: 'h-new-${_idSeq++}',
      ownerId: ownerId,
      name: name,
      iconKey: iconKey,
      colorHex: colorHex,
      frequencyType: frequencyType,
      scheduledDays: scheduledDays,
      targetLabel: targetLabel,
      targetMinutes: PersonalHabitEntity.parseTargetMinutes(targetLabel),
      startDate: startDate,
      createdAt: now,
      updatedAt: now,
    );
    habits.add(created);
    return created;
  }

  @override
  Future<PersonalHabitEntity> updateHabit({
    required String habitId,
    required String ownerId,
    required String name,
    required String iconKey,
    required String colorHex,
    required HabitFrequencyType frequencyType,
    required List<int> scheduledDays,
    String? targetLabel,
    required DateTime startDate,
  }) async {
    final idx = habits.indexWhere((h) => h.id == habitId);
    final updated = PersonalHabitEntity(
      id: habitId,
      ownerId: ownerId,
      name: name,
      iconKey: iconKey,
      colorHex: colorHex,
      frequencyType: frequencyType,
      scheduledDays: scheduledDays,
      targetLabel: targetLabel,
      targetMinutes: PersonalHabitEntity.parseTargetMinutes(targetLabel),
      startDate: startDate,
      createdAt: idx >= 0 ? habits[idx].createdAt : DateTime.now(),
      updatedAt: DateTime.now(),
    );
    if (idx >= 0) habits[idx] = updated;
    return updated;
  }

  @override
  Future<bool> toggleCompletion({
    required String habitId,
    required String ownerId,
    DateTime? date,
  }) async {
    final d = date ?? DateTime.now();
    final day = DateTime(d.year, d.month, d.day);
    final key = DateFormat('yyyy-MM-dd').format(day);
    final existingIdx = completions.indexWhere(
      (c) => c.habitId == habitId && c.dateKey == key,
    );
    if (existingIdx >= 0) {
      completions.removeAt(existingIdx);
      return false;
    }
    completions.add(
      PersonalHabitCompletionEntity(
        id: 'c-${_idSeq++}',
        habitId: habitId,
        ownerId: ownerId,
        completedOn: day,
        durationMinutes: 20,
        xpEarned: 50,
        createdAt: day,
      ),
    );
    return true;
  }

  @override
  Future<void> deleteHabit({
    required String habitId,
    required String ownerId,
  }) async {
    habits.removeWhere((h) => h.id == habitId && h.ownerId == ownerId);
    completions.removeWhere((c) => c.habitId == habitId);
  }
}

void main() {
  group('Habit Levels & Analytics Engine', () {
    test('maps active days and XP to Levels 1 through 6 and habit_levels assets', () {
      expect(HabitLevelConfig.fromActiveDays(0).level, 1);
      expect(
        HabitLevelConfig.fromActiveDays(0).badgeAsset,
        AppImages.habitLevel1Badge,
      );
      expect(
        HabitLevelConfig.fromActiveDays(0).backgroundAsset,
        AppImages.habitLevel1Background,
      );

      expect(HabitLevelConfig.fromActiveDays(5).level, 2);
      expect(HabitLevelConfig.fromActiveDays(12).level, 3);
      expect(HabitLevelConfig.fromActiveDays(12).title, 'Habit Builder');

      final lv4 = HabitLevelConfig.fromActiveDays(24);
      expect(lv4.level, 4);
      expect(lv4.title, 'Disciplined');
      expect(lv4.daysRemaining(24), 6);
      expect(lv4.badgeAsset, AppImages.habitLevel4Badge);
      expect(lv4.backgroundAsset, AppImages.habitLevel4Background);

      expect(HabitLevelConfig.fromActiveDays(35).level, 5);
      expect(HabitLevelConfig.fromActiveDays(35).title, 'Dedicated');

      expect(HabitLevelConfig.fromActiveDays(65).level, 6);
      expect(HabitLevelConfig.fromActiveDays(65).title, 'Master');
    });

    test('computes streaks, levels, and insights dynamically', () async {
      final repo = FakeHabitsRepository();
      final snapshot = await repo.loadDashboard('owner-1');

      expect(snapshot.totalHabitsCount, 3);
      expect(snapshot.overallLevel.level, 4);
      expect(snapshot.overallLevel.title, 'Disciplined');
      expect(snapshot.overallCurrentStreak, 24);
      expect(snapshot.unlockedBadgesCount, greaterThanOrEqualTo(6));

      final report = HabitAnalyticsCalculator.buildInsightsReport(
        snapshot: snapshot,
        period: HabitInsightsPeriod.thisMonth,
      );
      expect(report.completionPercent, greaterThan(0));
      expect(report.trendPoints, isNotEmpty);
      expect(report.mostConsistentHabit?.habit.name, 'Read the Quran');
    });
  });

  group('Habits Screens & Non-Deletable Security UI', () {
    late FakeHabitsRepository repo;
    late HabitsBloc bloc;

    setUp(() async {
      repo = FakeHabitsRepository();
      bloc = HabitsBloc(repository: repo)
        ..add(const LoadHabitsDashboardEvent(ownerId: 'owner-1'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });

    tearDown(() async {
      await bloc.close();
    });

    testWidgets('HabitsOverviewPage renders Level 4 Disciplined card, 6 levels strip, and habits without delete buttons', (
      tester,
    ) async {
      await tester.pumpWidget(
        BlocProvider<HabitsBloc>.value(
          value: bloc,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const HabitsOverviewPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Your Habit Level'), findsOneWidget);
      expect(find.text('Disciplined'), findsOneWidget);
      expect(find.text('Level 1'), findsOneWidget);
      expect(find.text('Level 6'), findsOneWidget);
      expect(find.text('My Habits'), findsOneWidget);
      expect(find.text('Read the Quran'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -240));
      await tester.pumpAndSettle();
      expect(find.text('Workout'), findsOneWidget);
      // Verify no delete icon exists anywhere
      expect(find.byIcon(Icons.delete), findsNothing);
      expect(find.byIcon(Icons.delete_outline_rounded), findsNothing);
    });

    testWidgets('HabitsAllListPage renders Overall Streak, filters, and NO bottom navigation bar', (
      tester,
    ) async {
      await tester.pumpWidget(
        BlocProvider<HabitsBloc>.value(
          value: bloc,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const HabitsAllListPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Overall Streak'), findsOneWidget);
      expect(find.text('All (3)'), findsOneWidget);
      expect(find.text('Add Habit'), findsOneWidget);

      // Explicitly verify NO bottom navigation bar is rendered on this page
      expect(find.byType(BottomNavigationBar), findsNothing);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.byType(VorynBottomNavBar), findsNothing);
    });

    testWidgets('HabitDetailPage shows XP progress, week strip, bar chart, and zero delete options', (
      tester,
    ) async {
      await tester.pumpWidget(
        BlocProvider<HabitsBloc>.value(
          value: bloc,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const HabitDetailPage(habitId: 'h-workout'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Workout'), findsWidgets);
      expect(find.text('This Week'), findsOneWidget);
      expect(find.text('Progress'), findsOneWidget);
      expect(find.text('Longest Streak'), findsOneWidget);
      expect(find.text('XP Earned'), findsOneWidget);
      expect(find.byIcon(Icons.delete), findsNothing);
      expect(find.byIcon(Icons.delete_outline_rounded), findsNothing);
      expect(find.text('Delete'), findsNothing);
      expect(find.text('Delete Habit'), findsNothing);
    });

    testWidgets('HabitDetailPage allows deleting a Level 1 Starter habit after confirmation', (
      tester,
    ) async {
      await tester.pumpWidget(
        BlocProvider<HabitsBloc>.value(
          value: bloc,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const HabitDetailPage(habitId: 'h-water'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Drink Water'), findsWidgets);
      expect(find.text('Level 1'), findsOneWidget);
      expect(find.byIcon(Icons.delete_outline_rounded), findsWidgets);

      // Tap the AppBar Delete Habit action button
      await tester.tap(find.byTooltip('Delete Habit'));
      await tester.pumpAndSettle();

      expect(find.text('Delete Habit?'), findsOneWidget);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(repo.habits.any((h) => h.id == 'h-water'), isFalse);
    });

    testWidgets('AddEditHabitPage opens Select Days dialog and creates a new habit', (
      tester,
    ) async {
      await tester.pumpWidget(
        BlocProvider<HabitsBloc>.value(
          value: bloc,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const AddEditHabitPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Create a New Habit'), findsOneWidget);

      // Open Select Days modal
      await tester.tap(find.text('Select Days'));
      await tester.pumpAndSettle();

      expect(
        find.text('Choose the days you want to do this habit.'),
        findsOneWidget,
      );
      expect(find.text('Weekdays'), findsOneWidget);
      await tester.tap(find.text('Weekdays'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      expect(find.text('Mon – Fri (Weekdays)'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'Read Books');
      await tester.tap(find.text('Create Habit'));
      await tester.pumpAndSettle();

      expect(repo.habits.any((h) => h.name == 'Read Books'), isTrue);
    });

    testWidgets('HabitInsightsPage renders completion ring, mentor coaching, PDF export sheet, and highlights', (
      tester,
    ) async {
      await tester.pumpWidget(
        BlocProvider<HabitsBloc>.value(
          value: bloc,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const HabitInsightsPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Habit Completion'), findsOneWidget);
      expect(find.text('Discipline Mentor Review'), findsOneWidget);
      expect(find.text('What You Built'), findsOneWidget);
      expect(find.text('Where to Improve Next'), findsOneWidget);
      expect(find.text('Export Full Mentor PDF Report'), findsOneWidget);

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -450),
      );
      await tester.pumpAndSettle();

      expect(find.text('Completion Trend'), findsOneWidget);
      expect(find.text('Habit Performance'), findsOneWidget);
      expect(find.text('Highlights'), findsOneWidget);
      expect(find.text('Most Consistent Habit'), findsOneWidget);

      // Open Export Mentor PDF bottom sheet from AppBar action
      await tester.tap(find.byTooltip('Export Mentor PDF'));
      await tester.pumpAndSettle();

      expect(find.text('Export Mentor PDF Report'), findsOneWidget);
      expect(find.text('Preview & Save PDF Report'), findsOneWidget);
    });

    test('HabitMentorAnalyzer and HabitInsightsPdfGenerator build complete mentor report and valid PDF bytes', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final snapshot = await repo.loadDashboard('owner-1');
      final report = HabitAnalyticsCalculator.buildInsightsReport(
        snapshot: snapshot,
        period: HabitInsightsPeriod.thisMonth,
      );
      final analysis = HabitMentorAnalyzer.analyze(
        snapshot: snapshot,
        report: report,
      );

      expect(analysis.whatYouBuilt, isNotEmpty);
      expect(analysis.areasToImprove, isNotEmpty);
      expect(analysis.next7DaysActionPlan, isNotEmpty);
      expect(analysis.weekdayStats.length, 7);
      expect(analysis.habitEvaluations.length, 3);

      final pdfBytes = await HabitInsightsPdfGenerator.generateReportBytes(
        snapshot: snapshot,
        period: HabitInsightsPeriod.thisMonth,
        userName: 'Test Discipline User',
      );
      expect(pdfBytes.length, greaterThan(1500));
      // Verify standard '%PDF-' header signature
      final header = String.fromCharCodes(pdfBytes.sublist(0, 5));
      expect(header, '%PDF-');
    });
  });
}
