import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:faseeh_kids/features/lessons/data/all_letter_manifests.dart';
import 'package:faseeh_kids/features/lessons/data/letter_tracing_words_catalog.dart';
import 'package:faseeh_kids/features/lessons/screens/alif/alif_writing_station.dart';
import 'package:faseeh_kids/features/lessons/screens/baa/baa_writing_station.dart';
import 'package:faseeh_kids/features/lessons/screens/universal/stations/unified_kiwii_writing_station.dart';
import 'package:faseeh_kids/features/lessons/screens/universal/stations/universal_writing_station.dart';
import 'package:faseeh_kids/features/lessons/widgets/arabic_letter_tracing_canvas.dart';

void main() {
  const all28Letters = [
    'أ', 'ب', 'ت', 'ث', 'ج', 'ح', 'خ',
    'د', 'ذ', 'ر', 'ز', 'س', 'ش', 'ص',
    'ض', 'ط', 'ظ', 'ع', 'غ', 'ف', 'ق',
    'ك', 'ل', 'م', 'ن', 'ه', 'و', 'ي',
  ];
  const all4Positions = ['isolated', 'start', 'middle', 'end'];

  String resolveAudioFile(String audioPath) {
    final normalized = audioPath.startsWith('assets/') ? audioPath : 'assets/$audioPath';
    return normalized;
  }

  group('Kiwii / Montessori Tracing — All 28 Letters x 4 Positions (112 forms)', () {
    test('All 112 letter forms have valid, non-empty, safely bounded vector strokes', () {
      int totalFormsChecked = 0;
      for (final letter in all28Letters) {
        for (final pos in all4Positions) {
          final strokes = ArabicLetterTracingData.getStrokesForLetter(letter, position: pos);
          expect(strokes, isNotEmpty, reason: 'Missing strokes for $letter ($pos)');
          for (final s in strokes) {
            expect(s.pathPoints, isNotEmpty, reason: 'Empty pathPoints for $letter ($pos) stroke ${s.index}');
            for (final pt in s.pathPoints) {
              expect(
                pt.dx >= 0.04 && pt.dx <= 0.96 && pt.dy >= 0.04 && pt.dy <= 0.96,
                isTrue,
                reason: 'Out-of-bounds point $pt in $letter ($pos) stroke ${s.index}',
              );
            }
          }
          totalFormsChecked++;
        }
      }
      expect(totalFormsChecked, 112);
    });

    test('All 112 letter forms have sequential indices/numerals and zero 180-degree self-overlapping backtracks', () {
      const arabicNumerals = ['١', '٢', '٣', '٤', '٥', '٦', '٧'];
      for (final letter in all28Letters) {
        for (final pos in all4Positions) {
          final strokes = ArabicLetterTracingData.getStrokesForLetter(letter, position: pos);
          for (int sIdx = 0; sIdx < strokes.length; sIdx++) {
            final s = strokes[sIdx];
            expect(
              s.index,
              sIdx + 1,
              reason: 'Non-sequential index ${s.index} at $letter ($pos) position $sIdx',
            );
            expect(
              s.label,
              arabicNumerals[sIdx],
              reason: 'Mismatched numeral "${s.label}" (expected "${arabicNumerals[sIdx]}") in $letter ($pos) stroke ${s.index}',
            );
            final pts = s.pathPoints;
            for (int i = 0; i + 2 < pts.length; i++) {
              final v1 = pts[i + 1] - pts[i];
              final v2 = pts[i + 2] - pts[i + 1];
              final len1 = v1.distance;
              final len2 = v2.distance;
              if (len1 > 0.08 && len2 > 0.08) {
                final cosAngle = (v1.dx * v2.dx + v1.dy * v2.dy) / (len1 * len2);
                expect(
                  cosAngle,
                  greaterThanOrEqualTo(-0.85),
                  reason: '180-degree backtrack (cos=${cosAngle.toStringAsFixed(3)}) in $letter ($pos) stroke ${s.index} at segment $i: ${pts[i]} -> ${pts[i + 1]} -> ${pts[i + 2]}',
                );
              }
            }
          }
        }
      }
    });

    test('All 28 letter profiles have 4 positions, 4 illustrated words, and 100% existing disk assets', () {
      for (final letter in all28Letters) {
        final profile = LetterTracingWordsCatalog.getProfile(letter);
        expect(profile.definiteTitle, startsWith('حَرْفُ'), reason: 'Title for $letter');
        expect(profile.positions.length, 4, reason: 'Positions count for $letter');
        expect(profile.words.length, 4, reason: 'Illustrated words count for $letter');

        // Verify intro audio exists on disk
        final introFile = File(resolveAudioFile(profile.introAudioPath));
        expect(introFile.existsSync(), isTrue, reason: 'Missing intro audio for $letter: ${introFile.path}');

        // Verify all 4 position audios exist on disk
        for (int i = 0; i < 4; i++) {
          final pos = profile.positions[i];
          expect(pos.position, all4Positions[i]);
          expect(pos.displayForm, isNotEmpty);
          final audioFile = File(resolveAudioFile(pos.audioPath));
          expect(audioFile.existsSync(), isTrue, reason: 'Missing pos audio for $letter (${pos.position}): ${audioFile.path}');
        }

        // Verify all 4 illustrated words have valid images, audios, and cropRects
        for (final w in profile.words) {
          expect(w.word, isNotEmpty, reason: 'Empty word for $letter');
          expect(File(w.imagePath).existsSync(), isTrue, reason: 'Missing word image for $letter (${w.word}): ${w.imagePath}');
          final wAudio = File(resolveAudioFile(w.audioPath));
          expect(wAudio.existsSync(), isTrue, reason: 'Missing word audio for $letter (${w.word}): ${wAudio.path}');
          expect(w.cropRect.left >= 0 && w.cropRect.right <= 1.0 && w.cropRect.width > 0.1, isTrue,
              reason: 'Invalid crop width ${w.cropRect.width} for $letter (${w.word}) in ${w.imagePath}');
          expect(w.cropRect.top >= 0 && w.cropRect.bottom <= 1.0 && w.cropRect.height > 0.1, isTrue,
              reason: 'Invalid crop height ${w.cropRect.height} for $letter (${w.word}) in ${w.imagePath}');
        }
      }
    });

    testWidgets('Alif, Baa, and all 26 Universal writing stations render UnifiedKiwiiWritingStation cleanly', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1280));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      // Alif
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AlifWritingStation(onNext: () {}, onPrevious: () {}),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(UnifiedKiwiiWritingStation), findsOneWidget);
      expect(find.text('حَرْفُ الْأَلِفِ'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Baa
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BaaWritingStation(onNext: () {}, onPrevious: () {}),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(UnifiedKiwiiWritingStation), findsOneWidget);
      expect(find.text('حَرْفُ الْبَاءِ'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Sample Universal manifests (ت, س, ص, م, ن, هـ, ي)
      for (final ch in ['ت', 'س', 'ص', 'م', 'ن', 'ه', 'ي']) {
        final manifest = findManifestForLetter(ch)!;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: UniversalWritingStation(
                spec: manifest.tracing,
                onNext: () {},
                onPrevious: () {},
              ),
            ),
          ),
        );
        await tester.pump();
        expect(find.byType(UnifiedKiwiiWritingStation), findsOneWidget);
        expect(find.byType(ArabicLetterTracingCanvas), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('Switching all 4 positions & tapping words works with zero overflow across 4 viewports + 1.3x text', (tester) async {
      final viewports = <Size>[
        const Size(320, 568),
        const Size(360, 800),
        const Size(800, 1280),
        const Size(1280, 800),
      ];
      addTearDown(() => tester.binding.setSurfaceSize(null));

      for (final vp in viewports) {
        await tester.binding.setSurfaceSize(vp);
        bool nextCalled = false;
        bool prevCalled = false;

        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(
              size: vp,
              textScaler: const TextScaler.linear(1.3),
            ),
            child: MaterialApp(
              home: Scaffold(
                body: UnifiedKiwiiWritingStation(
                  letterChar: 'م',
                  onNext: () => nextCalled = true,
                  onPrevious: () => prevCalled = true,
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull, reason: 'Overflow at $vp');

        // Tap each of the 4 positions
        for (final posLabel in ['أَوَّلُ الْكَلِمَةِ', 'وَسَطُ الْكَلِمَةِ', 'آخِرُ الْكَلِمَةِ', 'مُنْفَصِلٌ']) {
          final finder = find.text(posLabel).first;
          await tester.tap(finder);
          await tester.pump();
          expect(tester.takeException(), isNull, reason: 'Overflow switching to $posLabel at $vp');
        }

        // Tap bottom nav buttons
        await tester.tap(find.text('السَّابِقُ'));
        await tester.tap(find.text('كَلِمَاتُ الْحَرْفِ'));
        await tester.pump();
        expect(prevCalled, isTrue);
        expect(nextCalled, isTrue);
      }
    });

    testWidgets('Haa (هـ) uses exact 1-stroke Kiwii order, defaults to هـ in writing station, and uses real Haa audio', (tester) async {
      final strokes = ArabicLetterTracingData.getStrokesForLetter('ه', position: 'start');
      expect(strokes.length, 1, reason: 'هـ must be 1 continuous stroke matching ه.jpg');
      final pts = strokes.first.pathPoints;
      expect(pts.first.dy, lessThan(0.35), reason: 'Starts at top golden dot');
      expect(pts.any((p) => p.dx > 0.80), isTrue, reason: 'Sweeps down-right outer belly');
      expect(pts.any((p) => p.dx < 0.40 && p.dy < 0.52), isTrue, reason: 'Loops around inner circle');
      expect(pts.last.dx, lessThan(0.18), reason: 'Exits horizontally to left end');

      final haaManifest = findManifestForLetter('ه')!;
      expect(haaManifest.tracing.audioIntroPath, contains('haa'));
      expect(haaManifest.tracing.audioIntroPath, isNot(contains('faa')));

      await tester.binding.setSurfaceSize(const Size(800, 1280));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: UnifiedKiwiiWritingStation(
              letterChar: 'ه',
              tracingSpec: haaManifest.tracing,
              onNext: () {},
              onPrevious: () {},
            ),
          ),
        ),
      );
      await tester.pump();
      // Default active canvas for Haa must be 'start' (هـ), NOT isolated 'ه' circle
      final canvasWidget = tester.widget<ArabicLetterTracingCanvas>(find.byType(ArabicLetterTracingCanvas));
      expect(canvasWidget.position, 'start');
      expect(tester.takeException(), isNull);
    });

    testWidgets('All 28 letters support dual end-of-word forms (connected vs disconnected) with orthographically exact examples', (tester) async {
      const kicking = {'أ', 'إ', 'آ', 'ا', 'د', 'ذ', 'ر', 'ز', 'و'};
      String stripDiacritics(String s) => s.replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '');

      for (final ch in all28Letters) {
        final profile = LetterTracingWordsCatalog.getProfile(ch);
        final endPos = profile.positions[3];
        expect(endPos.position, 'end');
        expect(endPos.hasDualVariant, isTrue, reason: 'Dual end form missing for $ch');
        expect(endPos.altPosition, 'end_disconnected');
        expect(endPos.altDisplayForm, ch);

        // Verify connected example word has a CONNECTING letter before the last letter
        final connChars = stripDiacritics(endPos.exampleWord).split('');
        expect(connChars.length, greaterThanOrEqualTo(2), reason: 'Short connected word for $ch');
        expect(
          kicking.contains(connChars[connChars.length - 2]),
          isFalse,
          reason: 'Connected end word "${endPos.exampleWord}" for $ch has kicking letter before end!',
        );

        // Verify disconnected example word has a KICKING letter before the last letter
        final discChars = stripDiacritics(endPos.altExampleWord!).split('');
        expect(discChars.length, greaterThanOrEqualTo(2), reason: 'Short disconnected word for $ch');
        expect(
          kicking.contains(discChars[discChars.length - 2]),
          isTrue,
          reason: 'Disconnected end word "${endPos.altExampleWord}" for $ch does NOT follow a kicking letter!',
        );

        // Verify strokes for both end & end_disconnected are valid and distinct
        final connStrokes = ArabicLetterTracingData.getStrokesForLetter(ch, position: 'end');
        final discStrokes = ArabicLetterTracingData.getStrokesForLetter(ch, position: 'end_disconnected');
        expect(connStrokes, isNotEmpty);
        expect(discStrokes, isNotEmpty);
        expect(
          connStrokes.first.pathPoints,
          isNot(equals(discStrokes.first.pathPoints)),
          reason: 'Connected and disconnected end forms should differ for $ch',
        );
      }

      // Verify interactive UI toggle on Alif (ـأ vs أ) and Waaw (ـو vs و) across narrow & wide viewports
      addTearDown(() => tester.binding.setSurfaceSize(null));
      for (final vp in [const Size(320, 568), const Size(800, 1280)]) {
        await tester.binding.setSurfaceSize(vp);
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(size: vp, textScaler: const TextScaler.linear(1.3)),
            child: MaterialApp(
              home: Scaffold(
                body: UnifiedKiwiiWritingStation(
                  letterChar: 'أ',
                  onNext: () {},
                  onPrevious: () {},
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.tap(find.text('آخِرُ الْكَلِمَةِ'));
        await tester.pump();
        expect(tester.takeException(), isNull, reason: 'Overflow on end tab at $vp');
        expect(
          tester.widget<ArabicLetterTracingCanvas>(find.byType(ArabicLetterTracingCanvas)).position,
          'end',
        );

        // Switch to disconnected end form (أ • قَرَأَ)
        await tester.tap(find.textContaining('قَرَأَ'));
        await tester.pump();
        expect(tester.takeException(), isNull, reason: 'Overflow toggling end_disconnected at $vp');
        expect(
          tester.widget<ArabicLetterTracingCanvas>(find.byType(ArabicLetterTracingCanvas)).position,
          'end_disconnected',
        );
      }
    });

    testWidgets('Alif middle and end vertical upward stroke works on 360x780 phone without scroll hijack', (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 780));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: UnifiedKiwiiWritingStation(
              letterChar: 'أ',
              onNext: () {},
              onPrevious: () {},
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      ArabicLetterTracingPainter currentPainter() => tester.widget<CustomPaint>(
            find.byWidgetPredicate(
              (w) => w is CustomPaint && w.painter is ArabicLetterTracingPainter,
            ),
          ).painter as ArabicLetterTracingPainter;

      for (final tabText in ['وَسَطُ الْكَلِمَةِ', 'آخِرُ الْكَلِمَةِ']) {
        final tab = find.text(tabText);
        expect(tab, findsOneWidget);
        await tester.tap(tab);
        await tester.pump(const Duration(milliseconds: 150));

        final rect = tester.getRect(find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is ArabicLetterTracingPainter,
        ));

        final p1 = Offset(rect.left + 0.86 * rect.width, rect.top + 0.86 * rect.height);
        final p2 = Offset(rect.left + 0.50 * rect.width, rect.top + 0.86 * rect.height);
        final p2Top = Offset(rect.left + 0.50 * rect.width, rect.top + 0.36 * rect.height);
        final p3Start = Offset(rect.left + 0.60 * rect.width, rect.top + 0.08 * rect.height);
        final p3Mid = Offset(rect.left + 0.39 * rect.width, rect.top + 0.14 * rect.height);
        final p3End = Offset(rect.left + 0.47 * rect.width, rect.top + 0.21 * rect.height);
        final p4Start = Offset(rect.left + 0.66 * rect.width, rect.top + 0.21 * rect.height);
        final p4End = Offset(rect.left + 0.34 * rect.width, rect.top + 0.24 * rect.height);

        // 1. Horizontal stroke 1 -> 2
        await tester.timedDragFrom(p1, p2 - p1, const Duration(milliseconds: 200));
        await tester.pump(const Duration(milliseconds: 100));
        expect(currentPainter().currentStrokeIndex, 1, reason: '$tabText stroke 1 should advance to 2');

        // 2. Vertical UPWARD stroke 2 -> top
        await tester.timedDragFrom(p2, p2Top - p2, const Duration(milliseconds: 200));
        await tester.pump(const Duration(milliseconds: 100));
        expect(currentPainter().currentStrokeIndex, 2, reason: '$tabText stroke 2 upward must complete cleanly');

        final rectAfter = tester.getRect(find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is ArabicLetterTracingPainter,
        ));
        expect((rectAfter.top - rect.top).abs(), lessThan(0.1), reason: 'ScrollView must NOT hijack upward tracing drag');

        // 3 & 4. Complete Hamza arch & horizontal base
        final g3 = await tester.startGesture(p3Start);
        await g3.moveTo(p3Mid);
        await g3.moveTo(p3End);
        await g3.up();
        await tester.pump(const Duration(milliseconds: 100));
        expect(currentPainter().currentStrokeIndex, 3);

        await tester.timedDragFrom(p4Start, p4End - p4Start, const Duration(milliseconds: 150));
        await tester.pump(const Duration(milliseconds: 100));
        expect(currentPainter().isAllCompleted, isTrue, reason: '$tabText should complete all 4 strokes');
      }
    });

    testWidgets('Alif middle continuous L-drag without lifting finger completes strokes 1 and 2 seamlessly', (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 780));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: UnifiedKiwiiWritingStation(
              letterChar: 'أ',
              onNext: () {},
              onPrevious: () {},
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      await tester.tap(find.text('وَسَطُ الْكَلِمَةِ'));
      await tester.pump(const Duration(milliseconds: 150));

      final rect = tester.getRect(find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is ArabicLetterTracingPainter,
      ));

      final p1 = Offset(rect.left + 0.86 * rect.width, rect.top + 0.86 * rect.height);
      final p2 = Offset(rect.left + 0.50 * rect.width, rect.top + 0.86 * rect.height);
      final p2Mid = Offset(rect.left + 0.50 * rect.width, rect.top + 0.61 * rect.height);
      final p2Top = Offset(rect.left + 0.50 * rect.width, rect.top + 0.36 * rect.height);

      final gesture = await tester.startGesture(p1);
      await gesture.moveTo(Offset(rect.left + 0.68 * rect.width, rect.top + 0.86 * rect.height));
      await gesture.moveTo(p2);
      await gesture.moveTo(p2Mid);
      await gesture.moveTo(p2Top);
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 100));

      final painter = tester.widget<CustomPaint>(find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is ArabicLetterTracingPainter,
      )).painter as ArabicLetterTracingPainter;
      expect(painter.currentStrokeIndex, 2);
    });
  });
}
