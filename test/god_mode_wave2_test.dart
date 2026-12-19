import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:faseeh_kids/core/services/analytics_service.dart';
import 'package:faseeh_kids/core/services/backup_sync_service.dart';
import 'package:faseeh_kids/core/utils/constants.dart';
import 'package:faseeh_kids/features/lessons/widgets/arabic_letter_tracing_canvas.dart';
import 'package:faseeh_kids/features/parent_dashboard/screens/parent_dashboard_screen.dart';
import 'package:faseeh_kids/features/stories/data/stories_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory hiveDir;

  setUpAll(() async {
    hiveDir = await Directory.systemTemp.createTemp('faseeh_wave2_');
    Hive.init(hiveDir.path);
    await Hive.openBox(AppConstants.childProfileBox);
    await Hive.openBox(AppConstants.lessonProgressBox);
    await Hive.openBox(AppConstants.masteryRecordBox);
    await Hive.openBox(AppConstants.parentSettingsBox);
    await Hive.openBox(AppConstants.storyProgressBox);
  });

  setUp(() async {
    await Hive.box(AppConstants.childProfileBox).clear();
    await Hive.box(AppConstants.lessonProgressBox).clear();
    await Hive.box(AppConstants.masteryRecordBox).clear();
    await Hive.box(AppConstants.storyProgressBox).clear();
    final settings = Hive.box(AppConstants.parentSettingsBox);
    await settings.clear();
    await settings.put('unlockedAllForReviewV3', true);
    await settings.put('unlockAllLettersForReview', true);
  });

  tearDownAll(() async {
    try {
      await Hive.close().timeout(const Duration(milliseconds: 500));
    } catch (_) {}
    try {
      if (hiveDir.existsSync()) hiveDir.deleteSync(recursive: true);
    } catch (_) {}
  });

  group('28-Story Authentic Human Library', () {
    test('contains all 28 Arabic letter stories with valid images and audio on disk', () {
      expect(storiesData, hasLength(28));
      final tags = storiesData.map((s) => s.letterTag).toSet();
      expect(tags, hasLength(28));

      for (final story in storiesData) {
        expect(story.pages, isNotEmpty, reason: story.id);
        expect(story.pageImages.length, story.pages.length, reason: story.id);
        expect(story.pageAudios.length, story.pages.length, reason: story.id);
        for (final img in story.pageImages) {
          expect(File(img).existsSync(), isTrue, reason: 'Missing story image: $img (${story.id})');
        }
        for (final aud in story.pageAudios) {
          final path = aud.startsWith('assets/') ? aud : 'assets/$aud';
          expect(File(path).existsSync(), isTrue, reason: 'Missing story audio: $path (${story.id})');
        }
      }
    });
  });

  group('Local-First BackupSyncService & Analytics JSON export', () {
    test('round-trips family profiles, progress, and settings with checksum guard', () async {
      final profileBox = Hive.box(AppConstants.childProfileBox);
      await profileBox.put('child_name', 'سارة');
      await profileBox.put('child_age', 6);
      await Hive.box(AppConstants.lessonProgressBox).put('completed_letters', ['أ', 'ب']);
      await Hive.box(AppConstants.parentSettingsBox).put('parent_locale_v1', 'en');
      AnalyticsService.log(AnalyticsEvent.letterCompleted);

      final exported = BackupSyncService.exportBackupJson();
      final decodedSummary = jsonDecode(AnalyticsService.exportSummaryJson()) as Map;
      expect(decodedSummary['schema'], 1);
      expect((decodedSummary['counts'] as Map)['letter_completed'], 1);

      // Tampered checksum must be rejected without touching local data.
      expect(
        await BackupSyncService.restoreFromBackupJson(exported.replaceFirst('checksum":"', 'checksum":"0000')),
        BackupRestoreStatus.checksumMismatch,
      );
      expect(
        await BackupSyncService.restoreFromBackupJson('not json'),
        BackupRestoreStatus.invalidFormat,
      );

      // Wipe and restore cleanly.
      await profileBox.clear();
      await Hive.box(AppConstants.lessonProgressBox).clear();
      await Hive.box(AppConstants.parentSettingsBox).clear();

      final status = await BackupSyncService.restoreFromBackupJson(exported);
      expect(status, BackupRestoreStatus.success);
      expect(profileBox.get('child_name'), 'سارة');
      expect(Hive.box(AppConstants.lessonProgressBox).get('completed_letters'), ['أ', 'ب']);
      expect(Hive.box(AppConstants.parentSettingsBox).get('parent_locale_v1'), 'en');
    });

    test('decomposed tracing canvas re-exports data & painter cleanly', () {
      final strokes = ArabicLetterTracingData.getStrokesForLetter('أ');
      expect(strokes, isNotEmpty);
      expect(
        ArabicLetterTracingPainter(
          strokes: strokes,
          currentStrokeIndex: 0,
          completedStrokePaths: const [],
          currentDrawingPoints: const [],
          pulseValue: 0.5,
          isAllCompleted: false,
          outlineColor: Colors.blue,
        ),
        isA<CustomPainter>(),
      );
    });
  });

  group('ParentDashboardScreen modular layout & backup controls', () {
    testWidgets('renders backup/restore controls cleanly on 320x568 with zero overflow', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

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

      expect(find.text('نسخ نسخة احتياطية كاملة'), findsOneWidget);
      expect(find.text('استعادة من الحافظة'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
