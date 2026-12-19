import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:faseeh_kids/core/router/app_router.dart';
import 'package:faseeh_kids/core/utils/age_group.dart';
import 'package:faseeh_kids/features/onboarding/logic/placement_algorithm.dart';
import 'package:faseeh_kids/features/onboarding/screens/name_input_screen.dart';
import 'package:faseeh_kids/features/onboarding/screens/placement_test_screen.dart';
import 'package:faseeh_kids/services/audio_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await AudioService.instance.resetForTest();
  });

  tearDown(() async {
    await AudioService.instance.resetForTest();
  });

  GoRouter buildTestRouter({
    required AgeGroup ageGroup,
    String initialLocation = '/name',
  }) {
    return GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: AppRouter.avatarSelection,
          builder: (_, __) => const Scaffold(body: Text('AVATAR')),
        ),
        GoRoute(
          path: '/name',
          builder: (_, __) => NameInputScreen(
            ageGroup: ageGroup,
            avatarIndex: 0,
          ),
        ),
        GoRoute(
          path: AppRouter.placementTest,
          builder: (_, state) {
            final args = state.extra as PlacementTestArgs? ??
                PlacementTestArgs(ageGroup: ageGroup);
            return PlacementTestScreen(
              ageGroup: args.ageGroup,
              avatarIndex: args.avatarIndex,
              childName: args.childName,
            );
          },
        ),
        GoRoute(
          path: AppRouter.homeMap,
          builder: (_, state) {
            final extra = state.extra as Map<String, dynamic>?;
            return Scaffold(
              body: Text('HOME:${extra?['startingUnit'] ?? 'none'}'),
            );
          },
        ),
      ],
    );
  }

  group('3-Tier Age Placement Flow', () {
    testWidgets('1. AgeGroup.preschool3to5 (3-5) skips placement test and enters Alif directly', (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 780));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final router = buildTestRouter(ageGroup: AgeGroup.preschool3to5);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text('هيا نبدأ!'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), 'سلمى');
      await tester.ensureVisible(find.text('هيا نبدأ!'));
      await tester.tap(find.text('هيا نبدأ!'));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('HOME:unit_01_alif'), findsOneWidget);
      expect(find.byType(PlacementTestScreen), findsNothing);
    });

    testWidgets('2. Guard: direct route to PlacementTestScreen for preschool3to5 redirects cleanly to Alif', (tester) async {
      final router = buildTestRouter(
        ageGroup: AgeGroup.preschool3to5,
        initialLocation: AppRouter.placementTest,
      );
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('HOME:unit_01_alif'), findsOneWidget);
    });

    testWidgets('3. AgeGroup.emerging6to8 (6-8) runs 100% Audio-First placement test with zero reading-meta words', (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 780));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final playedLabels = <String>[];
      AudioService.instance.debugOnPlay = (channel, label, volume) async {
        playedLabels.add(label);
      };

      final router = buildTestRouter(ageGroup: AgeGroup.emerging6to8);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pump(const Duration(milliseconds: 250));

      await tester.enterText(find.byType(TextFormField), 'عمر');
      await tester.ensureVisible(find.text('التالي'));
      await tester.tap(find.text('التالي'));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();

      expect(find.byType(PlacementTestScreen), findsOneWidget);
      expect(find.text('اضْغَطْ هُنَا لِإِعَادَةِ السَّمَاعِ'), findsOneWidget);
      expect(
        playedLabels.any((l) => l.contains('audio/letters/core/alif_name.mp3')),
        isTrue,
        reason: 'Expected alif_name.mp3 in playedLabels=$playedLabels',
      );

      // Verify all 10 audio question clips exist on disk!
      const expectedClips = [
        'assets/audio/letters/core/alif_name.mp3',
        'assets/audio/letters/core/baa_name.mp3',
        'assets/audio/letters/core/seen_name.mp3',
        'assets/audio/letters/core/jeem_name.mp3',
        'assets/audio/words_game/alif_word_lion.mp3',
        'assets/audio/letters/short_vowels/baa_fatha.mp3',
        'assets/audio/letters/short_vowels/kaaf_damma.mp3',
        'assets/audio/letters/short_vowels/jeem_kasra.mp3',
        'assets/audio/letters/long_vowels/baa_madd_alif.mp3',
        'assets/audio/letters/long_vowels/meem_waw.mp3',
      ];
      for (final p in expectedClips) {
        expect(File(p).existsSync(), isTrue, reason: 'Missing audio asset $p');
      }

      // Answer all 10 audio questions accurately
      const answers = ['أ', 'ب', 'سـ', 'ـجـ', '🦁', 'بَ', 'كُ', 'جِ', 'بَا', 'مُو'];
      for (final ans in answers) {
        await tester.ensureVisible(find.text(ans));
        await tester.tap(find.text(ans));
        await tester.pump(const Duration(milliseconds: 200));
      }
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();

      expect(find.text('10'), findsOneWidget);
      expect(find.text('مستواك: متميز'), findsOneWidget);
      expect(playedLabels.any((l) => l.contains('audio/feedback/wonderful.mp3')), isTrue);

      // Flush remaining flutter_animate delay timers (800ms on Result CTA) before test disposal
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('4. AgeGroup.independent9to10 (9-10) keeps reading-based test cleanly without overflow on 320x533', (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 533));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final playedLabels = <String>[];
      AudioService.instance.debugOnPlay = (channel, label, volume) async {
        playedLabels.add(label);
      };

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: PlacementTestScreen(
              ageGroup: AgeGroup.independent9to10,
              avatarIndex: 2,
              childName: 'يوسف',
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text('أين حرف الألف؟'), findsOneWidget);
      expect(find.text('اضْغَطْ هُنَا لِإِعَادَةِ السَّمَاعِ'), findsNothing);
      expect(playedLabels, isEmpty);
    });

    test('5. PlacementAlgorithm always starts preschool3to5 at unit_01_alif', () {
      final res = PlacementAlgorithm.calculate(
        answers: List.filled(10, true),
        ageGroup: AgeGroup.preschool3to5,
      );
      expect(res.startingUnit, 'unit_01_alif');
    });
  });
}
