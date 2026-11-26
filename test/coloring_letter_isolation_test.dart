import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:faseeh_kids/features/games/screens/universal/generic_coloring_game.dart';
import 'package:faseeh_kids/features/games/widgets/word_coloring_canvas.dart';
import 'package:faseeh_kids/features/lessons/data/all_letter_manifests.dart';
import 'package:faseeh_kids/features/lessons/data/manifests/alif_manifest.dart';

Future<(int w, int h, Uint8List alpha)> _decodeAlpha(String assetPath) async {
  final bytes = File(assetPath).readAsBytesSync();
  final codec = await ui.instantiateImageCodec(bytes);
  final frame = await codec.getNextFrame();
  final img = frame.image;
  try {
    final bd = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
    final raw = bd!.buffer.asUint8List();
    final alpha = Uint8List(img.width * img.height);
    for (int p = 0, s = 3; p < alpha.length; p++, s += 4) {
      alpha[p] = raw[s];
    }
    return (img.width, img.height, alpha);
  } finally {
    img.dispose();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Unit 1 & 2 coloring manifests (أ-س) use distinct non-overlapping per-letter masks', () async {
    final unit1And2 = allCurriculumManifests.take(12).toList();
    for (final m in unit1And2) {
      for (final rd in m.games.coloring) {
        final paths = rd.slices.map((s) => s.maskImagePath).toList();
        expect(
          paths.toSet().length,
          paths.length,
          reason: '${m.letter} (${rd.word}) must use distinct per-letter mask files',
        );
        final decoded = [for (final p in paths) await _decodeAlpha(p)];
        final pixelCount = decoded.first.$1 * decoded.first.$2;
        for (int p = 0; p < pixelCount; p++) {
          int hits = 0;
          for (final d in decoded) {
            if (d.$3[p] > 20) hits++;
          }
          expect(
            hits,
            lessThanOrEqualTo(1),
            reason: '${m.letter} (${rd.word}) has overlapping slice masks at pixel $p',
          );
        }
      }
    }
  });

  test('WordMaskHitTester resolves exact Arabic letters in أُولَى without bleeding across x-overlapping parts', () async {
    final round1 = alifManifest.games.coloring[0];
    final tester = WordMaskHitTester();
    await tester.load(round1.slices.map((s) => s.maskImagePath).toList());
    expect(tester.isReady, isTrue);

    const disp = Size(490, 185);
    // Slice 3 = أُ (401..444)
    expect(tester.hitTest(const Offset(428, 120), disp), 3);
    // Slice 2 = و (304..402), even at leftmost tail x=310, y=177 under ل
    expect(tester.hitTest(const Offset(365, 130), disp), 2);
    expect(tester.hitTest(const Offset(310, 177), disp), 2);
    // Slice 1 = ل (221..315), including right serif x=307, y=85 above و
    expect(tester.hitTest(const Offset(275, 110), disp), 1);
    expect(tester.hitTest(const Offset(307, 85), disp), 1);
    // Slice 0 = ى (63..220)
    expect(tester.hitTest(const Offset(115, 160), disp), 0);
  });

  testWidgets('GenericColoringGame(alifManifest) colors single letter without OverflowBox band clipping', (tester) async {
    tester.view.physicalSize = const Size(1200, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: GenericColoringGame(manifest: alifManifest)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);

    // Choose the 3rd option card (أُولَى ✅) at (84, 343) scaled to 1024x490 -> (1200 x 574.2)
    final scene = find.byType(LayoutBuilder).first;
    final rect = tester.getRect(scene);
    final sx = rect.width / 1024.0;
    final dH = rect.width / (1024.0 / 490.0);
    final oy = rect.top + (rect.height - dH) / 2;
    final sy = dH / 490.0;

    await tester.tapAt(Offset(rect.left + 84 * sx, oy + 343 * sy));
    await tester.pump(const Duration(milliseconds: 600));
    expect(tester.takeException(), isNull);

    // Tap أُ at ~428 inside word box (wordX=210, wordY=175, wordW=490, wordH=185)
    await tester.tapAt(Offset(rect.left + (210 + 428) * sx, oy + (175 + 120) * sy));
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);

    // Must render via per-mask ColorFiltered (NOT OverflowBox rectangular vertical slicing)
    expect(find.byType(ColorFiltered), findsWidgets);
    expect(find.byType(OverflowBox), findsNothing);
  });
}
