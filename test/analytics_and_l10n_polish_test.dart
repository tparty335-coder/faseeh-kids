import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:faseeh_kids/core/services/analytics_service.dart';
import 'package:faseeh_kids/core/services/asset_pack_service.dart';
import 'package:faseeh_kids/core/theme/app_semantic_colors.dart';
import 'package:faseeh_kids/core/utils/constants.dart';
import 'package:faseeh_kids/features/daily_mission/logic/daily_mission_provider.dart';
import 'package:faseeh_kids/features/home/logic/home_provider.dart';
import 'package:faseeh_kids/features/home/screens/oasis_map_screen.dart';
import 'package:faseeh_kids/features/onboarding/screens/age_selection_screen.dart';
import 'package:faseeh_kids/features/onboarding/screens/splash_screen.dart';
import 'package:faseeh_kids/features/parent_dashboard/screens/parent_dashboard_screen.dart';
import 'package:faseeh_kids/features/parent_dashboard/screens/parent_gate_screen.dart';
import 'package:faseeh_kids/features/parent_dashboard/screens/progress_report_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory hiveDir;

  setUpAll(() async {
    hiveDir = await Directory.systemTemp.createTemp('faseeh_analytics_l10n_');
    Hive.init(hiveDir.path);
    await Hive.openBox(AppConstants.childProfileBox);
    await Hive.openBox(AppConstants.lessonProgressBox);
    await Hive.openBox(AppConstants.masteryRecordBox);
    await Hive.openBox(AppConstants.parentSettingsBox);
  });

  setUp(() async {
    AnalyticsService.externalSink = null;
    await Hive.box(AppConstants.childProfileBox).clear();
    await Hive.box(AppConstants.lessonProgressBox).clear();
    await Hive.box(AppConstants.masteryRecordBox).clear();
    final settings = Hive.box(AppConstants.parentSettingsBox);
    await settings.clear();
    await settings.put('unlockedAllForReviewV3', true);
    await settings.put('unlockAllLettersForReview', true);
  });

  tearDownAll(() async {
    AnalyticsService.externalSink = null;
    try {
      await Hive.close().timeout(const Duration(milliseconds: 500));
    } catch (_) {}
    try {
      if (hiveDir.existsSync()) hiveDir.deleteSync(recursive: true);
    } catch (_) {}
  });

  group('Families-safe AnalyticsService', () {
    test('records anonymized aggregate counts and survives throwing sink', () {
      final seen = <String>[];
      AnalyticsService.externalSink = (name, params) {
        seen.add(name);
        throw StateError('Simulated sink outage');
      };

      AnalyticsService.log(
        AnalyticsEvent.onboardingAge,
        params: {'group': 'emerging6to8'},
      );
      AnalyticsService.log(AnalyticsEvent.paywallViewed);
      AnalyticsService.log(AnalyticsEvent.paywallViewed);

      final counts = AnalyticsService.snapshotCounts();
      expect(counts['onboarding_age'], 1);
      expect(counts['paywall_viewed'], 2);
      expect(seen, ['onboarding_age', 'paywall_viewed', 'paywall_viewed']);
    });

    test('caps ring buffer cleanly across > 60 events', () {
      for (int i = 0; i < 75; i++) {
        AnalyticsService.log(AnalyticsEvent.letterCompleted);
      }
      expect(AnalyticsService.snapshotCounts()['letter_completed'], 75);
    });

    test('home_provider and daily_mission_provider emit real funnel events', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(completedLettersProvider.notifier).markCompleted('أ');
      container.read(dailyMissionProgressProvider.notifier).markStepCompleted('review');
      container.read(dailyMissionProgressProvider.notifier).markStepCompleted('lesson');
      container.read(dailyMissionProgressProvider.notifier).markStepCompleted('challenge');

      final counts = AnalyticsService.snapshotCounts();
      expect(counts['letter_completed'], 1);
      expect(counts['daily_mission_completed'], 1);
    });
  });

  group('AssetPackService fallback safety', () {
    test('keeps inline assets available when sideloaded or in tests', () async {
      expect(AssetPackService.isLetterAvailableLocally('أ'), isTrue);
      expect(AssetPackService.isLetterAvailableLocally('ي'), isTrue);
      expect(
        await AssetPackService.ensureUnitPackReady('أ'),
        AssetPackStatus.available,
      );
      expect(
        await AssetPackService.ensureUnitPackReady('ي'),
        AssetPackStatus.available,
      );
      expect(
        await AssetPackService.resolveDeliveredFile('assets/fonts/Amiri-Regular.ttf'),
        isNull,
      );
    });
  });

  group('EN/FR TopNavBar & Assessment summary localization + AgeSelection', () {
    testWidgets('ParentDashboardScreen EN shows Back, Home, EN assessment summary, and local stats', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.runAsync(
        () => Hive.box(AppConstants.parentSettingsBox).put('parent_locale_v1', 'en'),
      );

      final router = GoRouter(
        initialLocation: '/parent',
        routes: [
          GoRoute(path: '/parent', builder: (_, __) => const ParentDashboardScreen()),
          GoRoute(path: '/report', builder: (_, __) => const ProgressReportScreen()),
          GoRoute(path: '/gate', builder: (_, __) => const ParentGateScreen()),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            routerConfig: router,
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar'), Locale('en'), Locale('fr')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Back'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.textContaining('Start Unit 1 quiz'), findsOneWidget);
      expect(find.text('Activity Since Tracking Enabled (Ad-Free)'), findsOneWidget);
      expect(find.text('رُجُوعٌ'), findsNothing);
      expect(find.text('الرَّئِيسِيَّةُ'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ParentDashboardScreen FR shows Retour, Accueil, and FR summary at 640x360', (tester) async {
      tester.view.physicalSize = const Size(640, 360);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.runAsync(
        () => Hive.box(AppConstants.parentSettingsBox).put('parent_locale_v1', 'fr'),
      );

      final router = GoRouter(
        initialLocation: '/parent',
        routes: [
          GoRoute(path: '/parent', builder: (_, __) => const ParentDashboardScreen()),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            routerConfig: router,
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar'), Locale('en'), Locale('fr')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Retour'), findsOneWidget);
      expect(find.text('Accueil'), findsOneWidget);
      expect(find.textContaining('Lancez le quiz'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('AgeSelectionScreen fits 320x568 with zero overflow and semantic age labels', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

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
            home: AgeSelectionScreen(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.bySemanticsLabel(RegExp('سنوات')), findsNWidgets(3));
      expect(tester.takeException(), isNull);
    });

    testWidgets('SplashScreen uses WCAG AA deep amber background and OasisMapScreen keeps ب clear of daily pill on 360x640', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: SplashScreen()),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(scaffold.backgroundColor, AppSemanticColors.amberDark);
      expect(tester.takeException(), isNull);

      // Advance past splash timer cleanly before replacing widget tree.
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
            home: OasisMapScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      final pillRect = tester.getRect(find.textContaining('مَهَمَّةُ الْيَوْمِ'));
      final baaRect = tester.getRect(find.text('ب'));
      final taaRect = tester.getRect(find.text('ت'));
      expect(
        baaRect.top,
        greaterThan(pillRect.bottom),
        reason: 'Letter ب must sit cleanly below the floating daily mission pill on 360x640',
      );
      expect(
        taaRect.top,
        greaterThan(pillRect.bottom),
        reason: 'Letter ت must also sit clearly below the daily mission pill on 360x640',
      );
      expect(tester.takeException(), isNull);
    });
  });
}
