import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:faseeh_kids/features/games/screens/universal/generic_coloring_game.dart';
import 'package:faseeh_kids/features/lessons/data/all_letter_manifests.dart';

void main() {
  testWidgets(
    'All 28 letters render uniform vector word option cards with zero pre-tap visual hints',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      expect(allCurriculumManifests.length, 28);

      for (final manifest in allCurriculumManifests) {
        final rounds = manifest.games.coloring;
        expect(rounds, isNotEmpty, reason: '${manifest.letter} has coloring rounds');

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: GenericColoringGame(manifest: manifest),
              ),
            ),
          ),
        );
        await tester.pump();

        final firstRound = rounds.first;
        final opts = firstRound.options ?? const [];
        expect(opts.length, 3, reason: '${manifest.letter} R1 must have 3 options');

        final styles = <TextStyle>[];
        for (final opt in opts) {
          final finder = find.text(opt.label);
          expect(finder, findsOneWidget,
              reason: '${manifest.letter} card "${opt.label}" must render as vector Text');
          final widget = tester.widget<Text>(finder);
          expect(widget.style?.fontFamily, 'NotoNaskhArabic');
          expect(widget.style?.fontWeight, FontWeight.w900);
          expect(widget.style?.color, const Color(0xFF1B2A4A));
          styles.add(widget.style!);
        }

        // All 3 cards in the same round MUST share identical font size, color, and weight!
        expect(styles[0].fontSize, equals(styles[1].fontSize));
        expect(styles[1].fontSize, equals(styles[2].fontSize));

        // Zero selection or wrong hints before any user tap
        expect(find.byIcon(Icons.check_circle_rounded), findsNothing);
        expect(find.byIcon(Icons.cancel_rounded), findsNothing);
      }
    },
  );
}
