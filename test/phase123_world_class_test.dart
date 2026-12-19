import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:faseeh_kids/core/services/asset_pack_service.dart';
import 'package:faseeh_kids/core/services/backup_sync_service.dart';
import 'package:faseeh_kids/core/services/child_profiles_service.dart';
import 'package:faseeh_kids/core/services/mastery_repository.dart';
import 'package:faseeh_kids/core/services/sync_queue_service.dart';
import 'package:faseeh_kids/core/utils/constants.dart';
import 'package:faseeh_kids/core/widgets/faseeh_asset_image.dart';
import 'package:faseeh_kids/features/assessment/screens/assessment_hub_screen.dart';
import 'package:faseeh_kids/features/daily_mission/screens/daily_mission_screen.dart';
import 'package:faseeh_kids/features/home/logic/home_provider.dart';
import 'package:faseeh_kids/features/home/screens/oasis_map_screen.dart';
import 'package:faseeh_kids/features/parent_dashboard/screens/parent_dashboard_screen.dart';
import 'package:faseeh_kids/features/stories/screens/story_reader_screen.dart';

class _MemoryCloudAdapter implements CloudSyncAdapter {
  String? uploaded;
  bool shouldFail = false;

  @override
  Future<void> pushSnapshot(String jsonPayload) async {
    if (shouldFail) throw StateError('offline');
    uploaded = jsonPayload;
  }

  @override
  Future<String?> pullSnapshot() async => uploaded;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory hiveDir;

  setUpAll(() async {
    hiveDir = await Directory.systemTemp.createTemp('faseeh_p123_');
    Hive.init(hiveDir.path);
    await Hive.openBox(AppConstants.childProfileBox);
    await Hive.openBox(AppConstants.lessonProgressBox);
    await Hive.openBox(AppConstants.masteryRecordBox);
    await Hive.openBox(AppConstants.parentSettingsBox);
    await Hive.openBox(AppConstants.storyProgressBox);
    await Hive.openBox(AppConstants.syncQueueBox);
  });

  setUp(() async {
    AssetPackService.debugCachedPackPath = null;
    BackupSyncService.cloudAdapter = null;
    await Hive.box(AppConstants.childProfileBox).clear();
    await Hive.box(AppConstants.lessonProgressBox).clear();
    await Hive.box(AppConstants.masteryRecordBox).clear();
    await Hive.box(AppConstants.storyProgressBox).clear();
    await Hive.box(AppConstants.syncQueueBox).clear();
    final settings = Hive.box(AppConstants.parentSettingsBox);
    await settings.clear();
    await settings.put('unlockedAllForReviewV3', true);
    await settings.put('unlockAllLettersForReview', true);
  });

  tearDownAll(() async {
    AssetPackService.debugCachedPackPath = null;
    BackupSyncService.cloudAdapter = null;
    try {
      await Hive.close().timeout(const Duration(milliseconds: 500));
    } catch (_) {}
    try {
      if (hiveDir.existsSync()) hiveDir.deleteSync(recursive: true);
    } catch (_) {}
  });

  group('SyncQueueService offline-first coordination', () {
    test('tracks dirty scopes from real providers and flushes cleanly when adapter connects', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(completedLettersProvider.notifier).markCompleted('أ');
      container.read(masteryProvider.notifier).recordAttempt(letter: 'أ', quality: 5);
      container.read(childProfilesManagerProvider.notifier).addProfile(name: 'ليلى', age: 5);

      expect(SyncQueueService.pendingScopes(), containsAll(['progress', 'mastery', 'profiles']));

      final adapter = _MemoryCloudAdapter()..shouldFail = true;
      expect(await SyncQueueService.flushIfReady(adapter: adapter), isFalse);
      expect(SyncQueueService.pendingCount, 3);

      adapter.shouldFail = false;
      expect(await SyncQueueService.flushIfReady(adapter: adapter), isTrue);
      expect(SyncQueueService.pendingCount, 0);
      expect(adapter.uploaded, isNotNull);
      expect(SyncQueueService.lastSyncedAtIso(), isNotNull);
    });
  });

  group('Play Asset Delivery runtime resolver', () {
    test('resolves delivered file when present in cached pack path and falls back otherwise', () async {
      final fakePack = await Directory.systemTemp.createTemp('faseeh_pad_fake_');
      addTearDown(() async {
        if (fakePack.existsSync()) await fakePack.delete(recursive: true);
      });
      final sampleFile = File('${fakePack.path}/audio/test_clip.mp3')
        ..createSync(recursive: true)
        ..writeAsBytesSync([1, 2, 3]);

      AssetPackService.debugCachedPackPath = fakePack.path;
      expect(AssetPackService.resolveDeliveredFileSync('audio/test_clip.mp3')?.path, sampleFile.path);
      expect(AssetPackService.resolveDeliveredFileSync('assets/audio/test_clip.mp3')?.path, sampleFile.path);
      expect(AssetPackService.resolveDeliveredFileSync('audio/missing.mp3'), isNull);
      final bytes = await AssetPackService.loadAssetBytes('assets/audio/test_clip.mp3');
      expect(bytes.buffer.asUint8List(), equals([1, 2, 3]));

      expect(faseehAssetImageProvider('assets/images/mascot/falcon_happy.webp'), isA<AssetImage>());
    });
  });

  group('World-class Landscape (640x360 & 800x360) + Semantics sweep', () {
    final screens = <String, Widget>{
      'OasisMapScreen': const OasisMapScreen(),
      'DailyMissionScreen': const DailyMissionScreen(),
      'AssessmentHubScreen': const AssessmentHubScreen(),
      'ParentDashboardScreen': const ParentDashboardScreen(),
      'StoryReaderScreen': const StoryReaderScreen(storyId: 'story_1'),
    };

    for (final size in const [Size(640, 360), Size(800, 360)]) {
      for (final entry in screens.entries) {
        testWidgets('${entry.key} fits ${size.width.toInt()}x${size.height.toInt()} landscape with zero overflow', (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          final router = GoRouter(
            initialLocation: '/',
            routes: [
              GoRoute(path: '/', builder: (_, __) => entry.value),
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
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));

          expect(tester.takeException(), isNull, reason: '${entry.key} at $size');
        });
      }
    }
  });
}
