import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:faseeh_kids/core/l10n/parent_strings.dart';
import 'package:faseeh_kids/core/services/child_profiles_service.dart';
import 'package:faseeh_kids/core/services/daily_usage_tracker.dart';
import 'package:faseeh_kids/core/services/mastery_repository.dart';
import 'package:faseeh_kids/core/utils/constants.dart';
import 'package:faseeh_kids/features/assessment/logic/assessment_provider.dart';
import 'package:faseeh_kids/features/assessment/models/assessment_models.dart' hide MasteryLevel;
import 'package:faseeh_kids/features/daily_mission/logic/daily_mission_engine.dart';
import 'package:faseeh_kids/features/daily_mission/logic/daily_mission_provider.dart';
import 'package:faseeh_kids/features/home/logic/home_provider.dart';
import 'package:faseeh_kids/features/parent_dashboard/screens/parent_dashboard_screen.dart';
import 'package:faseeh_kids/features/parent_dashboard/screens/parent_gate_screen.dart';
import 'package:faseeh_kids/features/parent_dashboard/screens/progress_report_screen.dart';
import 'package:faseeh_kids/shared/models/mastery_record.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory hiveDir;

  setUpAll(() async {
    hiveDir = await Directory.systemTemp.createTemp('faseeh_siblings_l10n_');
    Hive.init(hiveDir.path);
    await Hive.openBox(AppConstants.childProfileBox);
    await Hive.openBox(AppConstants.lessonProgressBox);
    await Hive.openBox(AppConstants.masteryRecordBox);
    await Hive.openBox(AppConstants.parentSettingsBox);
  });

  setUp(() async {
    await Hive.box(AppConstants.childProfileBox).clear();
    await Hive.box(AppConstants.lessonProgressBox).clear();
    await Hive.box(AppConstants.masteryRecordBox).clear();
    final settingsBox = Hive.box(AppConstants.parentSettingsBox);
    await settingsBox.clear();
    // Avoid triggering synchronous box.put() inside FakeAsync build()
    // (orphaned Hive write Futures deadlock subsequent clear()/close() on Windows).
    await settingsBox.put('unlockedAllForReviewV3', true);
    await settingsBox.put('unlockAllLettersForReview', true);
  });

  tearDownAll(() async {
    try {
      await Hive.close().timeout(const Duration(milliseconds: 500));
    } catch (_) {}
    try {
      if (hiveDir.existsSync()) {
        hiveDir.deleteSync(recursive: true);
      }
    } catch (_) {}
  });

  group('Sibling profiles zero-loss migration & isolation', () {
    test('migrates legacy unprefixed profile_1 data without losing progress', () {
      final todayKey = formatLocalDateKey(DateTime.now());
      final profileBox = Hive.box(AppConstants.childProfileBox);
      profileBox.put('child_name', 'سلمى');
      profileBox.put('child_age', 7);
      profileBox.put('avatar_index', 2);

      Hive.box(AppConstants.lessonProgressBox)
          .put('completed_letters', ['أ', 'ب']);
      Hive.box(AppConstants.masteryRecordBox).put(
        'sm2_mastery_v1',
        jsonEncode({
          'letter_أ': MasteryRecord(
            skillId: 'letter_أ',
            level: MasteryLevel.practiced,
            consecutiveCorrect: 2,
            lastPracticed: DateTime.now(),
            nextReview: DateTime.now().add(const Duration(days: 2)),
          ).toJson(),
        }),
      );
      final settingsBox = Hive.box(AppConstants.parentSettingsBox);
      settingsBox.put('daily_usage_date', todayKey);
      settingsBox.put('daily_usage_seconds', 420);

      final container = ProviderContainer();
      addTearDown(container.dispose);

      final state = container.read(childProfilesManagerProvider);
      expect(state.profiles, hasLength(1));
      expect(state.activeProfileId, ChildProfilesState.defaultProfileId);
      expect(state.activeProfile.name, 'سلمى');
      expect(state.activeProfile.age, 7);
      expect(state.activeProfile.avatarIndex, 2);
      expect(container.read(currentChildProvider), 'سلمى');
      expect(container.read(completedLettersProvider), ['أ', 'ب']);
      expect(container.read(masteryProvider).containsKey('letter_أ'), isTrue);
      expect(container.read(dailyUsageProvider).usedSeconds, 420);
    });

    test('isolates all progress providers between siblings and resists spurious listener triggers', () {
      final todayKey = formatLocalDateKey(DateTime.now());
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Seed profile_1
      container.read(childProfilesManagerProvider.notifier).updateProfile(
            id: ChildProfilesState.defaultProfileId,
            name: 'أحمد',
            age: 6,
            avatarIndex: 0,
          );
      container.read(completedLettersProvider.notifier).markCompleted('أ');
      container.read(masteryProvider.notifier).recordAttempt(
            letter: 'أ',
            quality: 4,
          );
      container.read(dailyUsageProvider.notifier).tick(deltaSeconds: 180);
      container.read(dailyUsageProvider.notifier).flush();
      container.read(dailyMissionProgressProvider.notifier).markStepCompleted('review');

      // Add profile_2 directly via Hive first so we can verify switch from p1 -> p2
      // does NOT spuriously mark dailyMission steps on p2.
      final p2CompletedKey = ChildProfilesState.scopedKey('completed_letters', 'profile_2');
      Hive.box(AppConstants.lessonProgressBox).put(p2CompletedKey, ['أ', 'ب']);
      final p2DiagKey = ChildProfilesState.scopedKey('assessment_diagnostics_v1', 'profile_2');
      Hive.box(AppConstants.masteryRecordBox).put(
        p2DiagKey,
        jsonEncode(
          const AssessmentDiagnosticsState(
            totalSessionsCompleted: 2,
            totalQuestionsAnswered: 10,
          ).toJson(),
        ),
      );

      final added = container.read(childProfilesManagerProvider.notifier).addProfile(
            name: 'مريم',
            age: 8,
            avatarIndex: 3,
          );
      expect(added, isTrue);
      expect(container.read(activeChildIdProvider), 'profile_2');
      expect(container.read(currentChildProvider), 'مريم');

      // Read p2 providers: must reflect p2's data, NOT p1's, and dailyMission stays empty.
      expect(container.read(completedLettersProvider), ['أ', 'ب']);
      expect(container.read(masteryProvider), isEmpty);
      expect(container.read(assessmentDiagnosticsProvider).totalSessionsCompleted, 2);
      expect(container.read(dailyUsageProvider).usedSeconds, 0);
      expect(container.read(dailyMissionProgressProvider).completedStepIds, isEmpty);

      // Mutate p2 exclusively
      container.read(completedLettersProvider.notifier).markCompleted('ت');
      container.read(dailyUsageProvider.notifier).tick(deltaSeconds: 600);
      container.read(dailyUsageProvider.notifier).flush();
      container.read(assessmentDiagnosticsProvider.notifier).recordSession(
        mode: AssessmentSessionMode.unitExam,
        unitIndex: 1,
        records: const [
          QuestionAttemptRecord(
            letter: 'ت',
            domain: SkillDomain.visualRecognition,
            exerciseType: ExerciseType.findAndTapGrid,
            isCorrectFirstTry: true,
            attempts: 1,
          ),
        ],
      );

      // Switch back to p1 — p1 data must be completely untouched.
      container
          .read(childProfilesManagerProvider.notifier)
          .switchProfile(ChildProfilesState.defaultProfileId);
      expect(container.read(currentChildProvider), 'أحمد');
      expect(container.read(completedLettersProvider), ['أ']);
      expect(container.read(masteryProvider).keys, contains('letter_أ'));
      expect(container.read(masteryProvider).keys, isNot(contains('letter_ت')));
      expect(container.read(assessmentDiagnosticsProvider).totalSessionsCompleted, 0);
      expect(container.read(dailyUsageProvider).usedSeconds, 180);
      expect(container.read(dailyUsageProvider).dateKey, todayKey);
      expect(container.read(dailyMissionProgressProvider).completedStepIds, {'review'});

      // Switch to p2 — p2 mission challenge should be complete (from p2's own recordSession),
      // while p1's data stays isolated when deleted.
      final p2Mission = jsonDecode(
        Hive.box(AppConstants.lessonProgressBox)
            .get(ChildProfilesState.scopedKey('daily_mission_state_v1', 'profile_2')) as String,
      ) as Map<String, dynamic>;
      final p2Parsed = DailyMissionProgressState.fromJson(
        p2Mission,
        todayKey: DailyMissionEngine.dateKeyFor(DateTime.now()),
        yesterdayKey: DailyMissionEngine.dateKeyFor(
          DateTime.now().subtract(const Duration(days: 1)),
        ),
      );
      expect(p2Parsed.completedStepIds, contains('challenge'));

      // Delete p2 — must remove p2 scoped keys only, preserving p1.
      container.read(childProfilesManagerProvider.notifier).deleteProfile('profile_2');
      expect(
        Hive.box(AppConstants.lessonProgressBox).containsKey(p2CompletedKey),
        isFalse,
      );
      expect(
        Hive.box(AppConstants.masteryRecordBox).containsKey(p2DiagKey),
        isFalse,
      );
      expect(container.read(childProfilesManagerProvider).profiles, hasLength(1));
      expect(container.read(completedLettersProvider), ['أ']);
      expect(container.read(dailyUsageProvider).usedSeconds, 180);

      // Cannot delete the sole remaining profile.
      container
          .read(childProfilesManagerProvider.notifier)
          .deleteProfile(ChildProfilesState.defaultProfileId);
      expect(container.read(childProfilesManagerProvider).profiles, hasLength(1));
    });

    test('enforces maximum of 5 child profiles', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(childProfilesManagerProvider.notifier);

      expect(notifier.addProfile(name: 'طفل 2', age: 5), isTrue);
      expect(notifier.addProfile(name: 'طفل 3', age: 6), isTrue);
      expect(notifier.addProfile(name: 'طفل 4', age: 7), isTrue);
      expect(notifier.addProfile(name: 'طفل 5', age: 8), isTrue);
      expect(container.read(childProfilesManagerProvider).canAddMore, isFalse);
      expect(notifier.addProfile(name: 'طفل 6', age: 9), isFalse);
      expect(container.read(childProfilesManagerProvider).profiles, hasLength(5));
    });
  });

  group('Parent UI AR/EN/FR localization & responsive rendering', () {
    test('persists parent locale selection in Hive', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(parentLocaleProvider), ParentLocale.ar);
      container.read(parentLocaleProvider.notifier).setLocale(ParentLocale.fr);
      expect(container.read(parentLocaleProvider), ParentLocale.fr);
      expect(
        Hive.box(AppConstants.parentSettingsBox).get('parent_locale_v1'),
        'fr',
      );

      final container2 = ProviderContainer();
      addTearDown(container2.dispose);
      expect(container2.read(parentLocaleProvider), ParentLocale.fr);
      expect(container2.read(parentStringsProvider).isRtl, isFalse);
      expect(
        container2.read(parentStringsProvider).dashboardTitle,
        'Tableau de bord parents',
      );
    });

    for (final spec in const [
      (locale: ParentLocale.ar, size: Size(320, 568), expected: 'لَوْحَةُ تَحَكُّمِ الْآبَاءِ', rtl: true),
      (locale: ParentLocale.en, size: Size(360, 640), expected: 'Parent Dashboard', rtl: false),
      (locale: ParentLocale.fr, size: Size(640, 360), expected: 'Tableau de bord parents', rtl: false),
    ]) {
      testWidgets(
        'ParentDashboardScreen renders cleanly in ${spec.locale.code} at ${spec.size.width.toInt()}x${spec.size.height.toInt()}',
        (tester) async {
          tester.view.physicalSize = spec.size;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          await tester.runAsync(
            () => Hive.box(AppConstants.parentSettingsBox)
                .put('parent_locale_v1', spec.locale.code),
          );

          final router = GoRouter(
            initialLocation: '/parent',
            routes: [
              GoRoute(
                path: '/parent',
                builder: (_, __) => const ParentDashboardScreen(),
              ),
              GoRoute(
                path: '/report',
                builder: (_, __) => const ProgressReportScreen(),
              ),
              GoRoute(
                path: '/gate',
                builder: (_, __) => const ParentGateScreen(),
              ),
            ],
          );

          await tester.pumpWidget(
            ProviderScope(
              child: MaterialApp.router(
                routerConfig: router,
                locale: const Locale('ar'),
                supportedLocales: const [
                  Locale('ar'),
                  Locale('en'),
                  Locale('fr'),
                ],
                localizationsDelegates: const [
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
              ),
            ),
          );
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.text(spec.expected), findsOneWidget);
          final dir = tester.widget<Directionality>(
            find.descendant(
              of: find.byType(ParentDashboardScreen),
              matching: find.byType(Directionality),
            ).first,
          );
          expect(dir.textDirection, spec.rtl ? TextDirection.rtl : TextDirection.ltr);
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets('ParentGateScreen and ProgressReportScreen switch cleanly to EN (LTR) with no overflow', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.runAsync(
        () => Hive.box(AppConstants.parentSettingsBox).put('parent_locale_v1', 'en'),
      );

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            locale: Locale('ar'),
            supportedLocales: [Locale('ar'), Locale('en'), Locale('fr')],
            localizationsDelegates: [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: ParentGateScreen(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Parent Gate'), findsOneWidget);
      expect(find.text('Take your time — no countdown'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            locale: Locale('ar'),
            supportedLocales: [Locale('ar'), Locale('en'), Locale('fr')],
            localizationsDelegates: [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: ProgressReportScreen(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Detailed Progress Report'), findsOneWidget);
      expect(find.text('Weekly Activity (minutes)'), findsOneWidget);
      expect(find.text('Sat'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
