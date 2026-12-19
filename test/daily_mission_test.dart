import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:faseeh_kids/core/services/mastery_repository.dart';
import 'package:faseeh_kids/core/utils/constants.dart';
import 'package:faseeh_kids/features/daily_mission/logic/daily_mission_engine.dart';
import 'package:faseeh_kids/features/daily_mission/logic/daily_mission_provider.dart';
import 'package:faseeh_kids/features/daily_mission/screens/daily_mission_screen.dart';
import 'package:faseeh_kids/shared/models/mastery_record.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('DailyMissionEngine & SM-2 integration', () {
    test('picks most-overdue SM-2 letter, next uncompleted letter, and builds adaptive 5-question challenge', () {
      final now = DateTime(2026, 12, 19, 10, 0);
      final records = {
        'letter_ب': MasteryRecord(
          skillId: 'letter_ب',
          level: MasteryLevel.learning,
          consecutiveCorrect: 1,
          lastPracticed: now.subtract(const Duration(days: 5)),
          nextReview: now.subtract(const Duration(days: 3)),
        ),
        'letter_ت': MasteryRecord(
          skillId: 'letter_ت',
          level: MasteryLevel.practiced,
          consecutiveCorrect: 3,
          lastPracticed: now.subtract(const Duration(days: 2)),
          nextReview: now.subtract(const Duration(hours: 6)),
        ),
      };

      final plan = DailyMissionEngine.buildPlan(
        allLetters: const ['أ', 'ب', 'ت', 'ث'],
        completedLetters: const {'أ', 'ب'},
        masteryRecords: records,
        weakLetters: const ['ث'],
        completedStepIdsToday: const {'review'},
        streakDays: 3,
        now: now,
      );

      expect(plan.dueCount, 2);
      expect(plan.completedCount, 1);
      expect(plan.isAllDone, isFalse);
      expect(plan.streakDays, 3);
      expect(plan.totalMinutes, 5);
      expect(plan.steps[0].primaryLetter, 'ب'); // most overdue
      expect(plan.steps[0].isCompleted, isTrue);
      expect(plan.steps[1].primaryLetter, 'ت'); // next uncompleted
      expect(plan.steps[2].targetLetters, containsAll(['ب', 'ت', 'ث']));
    });

    test('midnight rollover clears daily steps while keeping active yesterday streak', () {
      final restored = DailyMissionProgressState.fromJson(
        {
          'dateKey': '2026-12-18',
          'completedStepIds': ['review', 'lesson', 'challenge'],
          'lastAllDoneDateKey': '2026-12-18',
          'streakDays': 4,
        },
        todayKey: '2026-12-19',
        yesterdayKey: '2026-12-18',
      );
      expect(restored.dateKey, '2026-12-19');
      expect(restored.completedStepIds, isEmpty);
      expect(restored.streakDays, 4);

      final broken = DailyMissionProgressState.fromJson(
        {
          'dateKey': '2026-12-16',
          'completedStepIds': ['review', 'lesson', 'challenge'],
          'lastAllDoneDateKey': '2026-12-16',
          'streakDays': 4,
        },
        todayKey: '2026-12-19',
        yesterdayKey: '2026-12-18',
      );
      expect(broken.streakDays, 0);
    });
  });

  group('MasteryNotifier persistence & DailyMissionScreen layout', () {
    late Directory hiveDir;

    setUp(() async {
      hiveDir = await Directory.systemTemp.createTemp('faseeh_daily_mission_');
      Hive.init(hiveDir.path);
      await Hive.openBox(AppConstants.masteryRecordBox);
      await Hive.openBox(AppConstants.lessonProgressBox);
      await Hive.openBox(AppConstants.parentSettingsBox);
    });

    tearDown(() async {
      await Hive.close();
      if (await hiveDir.exists()) {
        await hiveDir.delete(recursive: true);
      }
    });

    test('MasteryNotifier records and restores SM-2 attempts from Hive', () {
      final c1 = ProviderContainer();
      addTearDown(c1.dispose);

      final now = DateTime(2026, 12, 19, 9, 0);
      final rec = c1.read(masteryProvider.notifier).recordAttempt(
            letter: 'أ',
            quality: 4,
            now: now,
          );
      expect(rec.consecutiveCorrect, 1);
      expect(rec.intervalDays, 1);

      final c2 = ProviderContainer();
      addTearDown(c2.dispose);
      expect(c2.read(masteryProvider)['letter_أ']?.consecutiveCorrect, 1);
    });

    testWidgets('DailyMissionScreen fits 320x568, 360x800, 800x360 and 1.3x textScaler with zero overflow', (tester) async {
      final viewports = [
        (const Size(320, 568), 1.0),
        (const Size(360, 800), 1.3),
        (const Size(800, 360), 1.0),
        (const Size(1200, 2000), 1.0),
      ];

      for (final (vp, scale) in viewports) {
        tester.view.physicalSize = vp;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(scale),
                ),
                child: child!,
              ),
              home: const DailyMissionScreen(),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.takeException(), isNull, reason: 'DailyMissionScreen overflow at $vp scale=$scale');
        expect(find.text('مَهَمَّةُ الْيَوْمِ'), findsOneWidget);
        expect(find.text('خُطُوَاتُ الْيَوْمِ'), findsOneWidget);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 200));
      }
    });
  });
}
