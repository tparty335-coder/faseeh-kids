import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:faseeh_kids/core/services/asset_pack_service.dart';
import 'package:faseeh_kids/core/utils/app_error_reporter.dart';

// ─── WordMaskHitTester ───────────────────────────────────────────────────────
// يفكّ تشفير قنوات alpha لصور الشرائح مرة واحدة عند تحميل الجولة لتحديد الشريحة
// المطابقة لموضع اللمس بدقة البكسل (أو أقرب شريحة خلال نصف قطر لمس مريح للطفل).

class WordMaskHitTester {
  int _loadGen = 0;
  int _width = 0;
  int _height = 0;
  List<String> _loadedPaths = const [];
  List<Uint8List?> _alphas = const [];

  bool get isReady =>
      _width > 0 &&
      _height > 0 &&
      _alphas.isNotEmpty &&
      _alphas.every((a) => a != null);

  int get maskCount => _loadedPaths.length;

  /// يحمّل أقنعة الألفا لقائمة [paths] (لا يعيد التحميل إذا لم تتغير المسارات).
  Future<void> load(List<String> paths) async {
    if (_pathsEqual(_loadedPaths, paths) && isReady) return;
    final gen = ++_loadGen;
    _loadedPaths = List<String>.from(paths);
    _alphas = List<Uint8List?>.filled(paths.length, null);
    _width = 0;
    _height = 0;

    final decoded = List<Uint8List?>.filled(paths.length, null);
    int w = 0, h = 0;

    for (int i = 0; i < paths.length; i++) {
      try {
        final data = await AssetPackService.loadAssetBytes(paths[i]);
        final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
        final frame = await codec.getNextFrame();
        final img = frame.image;
        try {
          final bd = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
          if (bd != null) {
            w = img.width;
            h = img.height;
            final alpha = Uint8List(w * h);
            final src = bd.buffer.asUint8List();
            for (int p = 0, s = 3; p < alpha.length; p++, s += 4) {
              alpha[p] = src[s];
            }
            decoded[i] = alpha;
          }
        } finally {
          img.dispose();
        }
      } catch (_) {
      // Best-effort image disposal.
    }
      if (gen != _loadGen) return;
    }

    if (gen != _loadGen) return;
    _width = w;
    _height = h;
    _alphas = decoded;
  }

  /// يعيد فهرس الشريحة المناسبة عند [localPos] داخل [displaySize]،
  /// أو null إذا نقر المستخدم على هامش فارغ بعيداً عن كل الحروف.
  int? hitTest(
    Offset localPos,
    Size displaySize, {
    int searchRadiusImgPx = 38,
  }) {
    final count = _loadedPaths.length;
    if (count == 0 || displaySize.width <= 0 || displaySize.height <= 0) {
      return null;
    }
    if (!isReady) {
      return ((localPos.dx / displaySize.width) * count)
          .floor()
          .clamp(0, count - 1);
    }

    final px = ((localPos.dx / displaySize.width) * _width)
        .round()
        .clamp(0, _width - 1);
    final py = ((localPos.dy / displaySize.height) * _height)
        .round()
        .clamp(0, _height - 1);
    final centerIdx = py * _width + px;

    // 1. فحص مباشر لبكسل اللمس نفسه
    for (int i = 0; i < count; i++) {
      if (_alphas[i]![centerIdx] > 20) return i;
    }

    // 2. بحث ثنائي الأبعاد عن أقرب شريحة ضمن نصف قطر اللمس
    final x0 = math.max(0, px - searchRadiusImgPx);
    final x1 = math.min(_width - 1, px + searchRadiusImgPx);
    final y0 = math.max(0, py - searchRadiusImgPx);
    final y1 = math.min(_height - 1, py + searchRadiusImgPx);
    final maxD2 = searchRadiusImgPx * searchRadiusImgPx;

    int bestD2 = maxD2 + 1;
    int? bestSlice;

    for (int y = y0; y <= y1; y++) {
      final dy = y - py;
      final dy2 = dy * dy;
      if (dy2 >= bestD2) continue;
      final rowOffset = y * _width;
      for (int x = x0; x <= x1; x++) {
        final dx = x - px;
        final d2 = dx * dx + dy2;
        if (d2 >= bestD2) continue;
        final idx = rowOffset + x;
        for (int i = 0; i < count; i++) {
          if (_alphas[i]![idx] > 20) {
            bestD2 = d2;
            bestSlice = i;
            break;
          }
        }
      }
    }
    return bestSlice;
  }

  static bool _pathsEqual(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

// ─── WordColoringCanvas ─────────────────────────────────────────────────────
// يرسم كلمة قابلة للتلوين مقسّمة إلى شرائح، كلٌّ منها صورة قناع مستقلة
// (تعبئة بيضاء + حدّ أسود + خلفية شفافة)، باستخدام BlendMode.modulate
// حتى يتحوّل الأبيض إلى اللون المحدّد ويبقى الحدّ الأسود والشفافية بلا نزيف.

class WordColoringCanvas extends StatefulWidget {
  final List<String> sliceMaskPaths;
  final List<Color?> sliceColors;
  final double displayWidth;
  final double displayHeight;

  const WordColoringCanvas({
    super.key,
    required this.sliceMaskPaths,
    required this.sliceColors,
    required this.displayWidth,
    required this.displayHeight,
  });

  @override
  State<WordColoringCanvas> createState() => _WordColoringCanvasState();
}

class _WordColoringCanvasState extends State<WordColoringCanvas> {
  int _loadGen = 0;
  List<ui.Image?> _images = [];

  @override
  void initState() {
    super.initState();
    _loadImages(widget.sliceMaskPaths);
  }

  @override
  void didUpdateWidget(WordColoringCanvas old) {
    super.didUpdateWidget(old);
    if (!WordMaskHitTester._pathsEqual(old.sliceMaskPaths, widget.sliceMaskPaths)) {
      _loadImages(widget.sliceMaskPaths);
    }
  }

  @override
  void dispose() {
    _loadGen++;
    _disposeImages(_images);
    _images = const [];
    super.dispose();
  }

  void _disposeImages(List<ui.Image?> imgs) {
    for (final img in imgs) {
      img?.dispose();
    }
  }

  Future<void> _loadImages(List<String> paths) async {
    final gen = ++_loadGen;
    final newImages = List<ui.Image?>.filled(paths.length, null);
    for (int i = 0; i < paths.length; i++) {
      try {
        final data = await AssetPackService.loadAssetBytes(paths[i]);
        final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
        final frame = await codec.getNextFrame();
        if (gen != _loadGen || !mounted) {
          frame.image.dispose();
          _disposeImages(newImages);
          return;
        }
        newImages[i] = frame.image;
      } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'coloring_canvas');
    }
    }
    if (mounted && gen == _loadGen) {
      final old = _images;
      setState(() => _images = newImages);
      _disposeImages(old);
    } else {
      _disposeImages(newImages);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_images.isEmpty) {
      return SizedBox(width: widget.displayWidth, height: widget.displayHeight);
    }
    return RepaintBoundary(
      child: CustomPaint(
        size: Size(widget.displayWidth, widget.displayHeight),
        painter: _SlicesPainter(
          images: _images,
          colors: List<Color?>.from(widget.sliceColors),
          dispW: widget.displayWidth,
          dispH: widget.displayHeight,
        ),
      ),
    );
  }
}

class _SlicesPainter extends CustomPainter {
  final List<ui.Image?> images;
  final List<Color?> colors;
  final double dispW, dispH;

  const _SlicesPainter({
    required this.images,
    required this.colors,
    required this.dispW,
    required this.dispH,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final fullRect = Rect.fromLTWH(0, 0, dispW, dispH);
    for (int i = 0; i < images.length; i++) {
      final img = images[i];
      if (img == null) continue;
      final imgRect = Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble());
      final color = i < colors.length ? colors[i] : null;
      final paint = Paint()..isAntiAlias = true;
      if (color != null) {
        paint.colorFilter = ui.ColorFilter.mode(color, ui.BlendMode.modulate);
      }
      canvas.drawImageRect(img, imgRect, fullRect, paint);
    }
  }

  @override
  bool shouldRepaint(_SlicesPainter old) {
    if (old.images != images || old.colors.length != colors.length) return true;
    for (int i = 0; i < colors.length; i++) {
      if (old.colors[i] != colors[i]) return true;
    }
    return old.dispW != dispW || old.dispH != dispH;
  }
}
