import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:faseeh_kids/core/services/daily_usage_tracker.dart';
import 'package:faseeh_kids/core/utils/constants.dart';
import 'package:faseeh_kids/features/home/logic/home_provider.dart';
import 'package:faseeh_kids/features/parent_dashboard/logic/parent_provider.dart';
import 'package:faseeh_kids/features/rewards/logic/rewards_provider.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('faseeh_real_stats_test_');
    Hive.init(tempDir.path);
    await Hive.openBox(AppConstants.parentSettingsBox);
    await Hive.openBox(AppConstants.lessonProgressBox);
  });

  tearDownAll(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  setUp(() async {
    await Hive.box(AppConstants.parentSettingsBox).clear();
    await Hive.box(AppConstants.lessonProgressBox).clear();
  });

  test('Fresh install reports 0 mastered, 0 XP, 0 streak, and 0 weekly minutes even when all 28 letters are free', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // Free access unlocks all 28 letters on the map
    expect(container.read(unlockedUnitsProvider).length, 28);

    // Progress stats MUST remain honestly 0 until the child actually finishes work
    final stats = container.read(progressStatsProvider);
    expect(stats.lettersMastered, 0);
    expect(stats.completionPercentage, 0.0);
    expect(container.read(xpProvider), 0);
    expect(container.read(streakProvider), 0);

    final weekly = container.read(weeklyStatsProvider);
    expect(weekly.length, 7);
    expect(weekly.every((m) => m == 0.0), isTrue);

    final mastery = container.read(letterMasteryGridProvider);
    expect(mastery.values.every((v) => v == 0.0), isTrue);

    final badges = container.read(badgesProvider);
    expect(badges.every((b) => !b.isEarned), isTrue);
  });

  test('Completing lessons and logging daily use updates mastery, XP, badges, streak, and weekly chart', () {
    final today = DateTime(2026, 12, 19, 10, 0); // Saturday
    final yesterday = today.subtract(const Duration(days: 1));
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final usage = container.read(dailyUsageProvider.notifier);
    usage.nowProvider = () => yesterday;
    usage.tick(deltaSeconds: 180); // 3 min Friday
    usage.nowProvider = () => today;
    usage.tick(deltaSeconds: 300); // 5 min Saturday

    final usageState = container.read(dailyUsageProvider);
    expect(usageState.computeStreakDays(now: today), 2);
    final weekly = usageState.weeklyMinutesSatToFri(now: today);
    expect(weekly[0], 5.0); // Saturday index 0

    container.read(unlockedUnitsProvider.notifier).unlockNext('أ');
    container.read(unlockedUnitsProvider.notifier).unlockNext('ي');

    expect(container.read(progressStatsProvider).lettersMastered, 2);
    expect(container.read(xpProvider), 100);
    expect(container.read(letterMasteryGridProvider)['أ'], 1.0);
    expect(container.read(letterMasteryGridProvider)['ي'], 1.0);
    expect(container.read(letterMasteryGridProvider)['ب'], 0.0);

    final badges = container.read(badgesProvider);
    expect(badges.firstWhere((b) => b.id == 'explorer').isEarned, isTrue);
    expect(badges.firstWhere((b) => b.id == 'alif_star').isEarned, isTrue);
    expect(badges.firstWhere((b) => b.id == 'diamond').isEarned, isFalse);
  });
}
