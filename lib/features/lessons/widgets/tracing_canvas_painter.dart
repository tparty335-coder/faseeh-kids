import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'tracing_stroke_data.dart';
import 'package:faseeh_kids/core/theme/app_semantic_colors.dart';

/// الرسام الفيكتوري المخصص بأسلوب المضمار المفرّغ ذي الإطار الملون (Kiwii / Montessori)
/// - إطار ملون خارجي حاد ومضمار أبيض ناصع مفرّغ بدون تقاطعات داخلية
/// - خط متقطع كحلي غامق (#1B2A4A) مع رؤوس أسهم مثلثية على المنعطفات والنهايات
/// - نقطة بداية صفراء ذهبية نابضة (#FBBF24) + ترقيم الخطوات
/// - دوائر مفرغة منقطة بأسهم دائرية للنقاط (ب، ت، ث، ن، ش، ذ، ز...)
/// - تلوين تفاعلي مقصوص بدقة داخل حدود المضمار (BlendMode.srcIn)
class ArabicLetterTracingPainter extends CustomPainter {
  final List<LetterStroke> strokes;
  final int currentStrokeIndex;
  final List<List<Offset>> completedStrokePaths;
  final List<Offset> currentDrawingPoints;
  final double pulseValue;
  final bool isAllCompleted;
  final Color outlineColor;

  static const Color _navyGuide = AppSemanticColors.navyInk;
  static const Color _goldStart = Color(0xFFFBBF24);
  static const Color _goldBorder = AppSemanticColors.amberMedium;

  ArabicLetterTracingPainter({
    required this.strokes,
    required this.currentStrokeIndex,
    required this.completedStrokePaths,
    required this.currentDrawingPoints,
    required this.pulseValue,
    required this.isAllCompleted,
    this.outlineColor = AppSemanticColors.redAccent,
  });

  double _trackWidthFor(LetterStroke stroke, double unit) {
    final factor = (stroke.strokeWidth / 22.0).clamp(0.62, 1.05);
    return (unit * 0.120 * factor).clamp(19.0, 54.0);
  }

  double _dotRadius(double unit) => (unit * 0.056).clamp(13.0, 24.0);

  /// يبني مسار Bezier ناعم يحافظ على الزوايا القائمة الحادة (مثل زاوية ب، س، د، ص)
  /// ويجعل المنحنيات (مثل قوس ن، م، هـ، و، ج) انسيابية تماماً كالخط المدرسي.
  Path _buildSmoothPath(List<Offset> pts) {
    final path = Path();
    if (pts.isEmpty) return path;
    path.moveTo(pts.first.dx, pts.first.dy);
    if (pts.length == 1) return path;
    if (pts.length == 2) {
      path.lineTo(pts[1].dx, pts[1].dy);
      return path;
    }

    for (int i = 1; i < pts.length - 1; i++) {
      final prev = pts[i - 1];
      final curr = pts[i];
      final next = pts[i + 1];
      final v1 = curr - prev;
      final v2 = next - curr;
      final d1 = v1.distance;
      final d2 = v2.distance;
      if (d1 < 0.001 || d2 < 0.001) continue;

      final cosAngle = (v1.dx * v2.dx + v1.dy * v2.dy) / (d1 * d2);
      if (cosAngle < 0.25) {
        // زاوية حادة مقصودة (≥ ~75°): نُبقيها حادة وأنيقة بحنيٍ صغير جداً
        final cornerPull = math.min(math.min(d1, d2) * 0.25, 10.0);
        final before = curr - (v1 / d1) * cornerPull;
        final after = curr + (v2 / d2) * cornerPull;
        path.lineTo(before.dx, before.dy);
        path.quadraticBezierTo(curr.dx, curr.dy, after.dx, after.dy);
      } else {
        // انحناء سلس: ربط عبر نقطة المنتصف بـ quadraticBezierTo
        final mid = Offset((curr.dx + next.dx) / 2, (curr.dy + next.dy) / 2);
        path.quadraticBezierTo(curr.dx, curr.dy, mid.dx, mid.dy);
      }
    }
    path.lineTo(pts.last.dx, pts.last.dy);
    return path;
  }

  bool _isDotStroke(LetterStroke s, List<Offset> pts) {
    return s.isTapOnly || pts.length == 1;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final unit = math.min(size.width, size.height);
    final borderW = (unit * 0.0095).clamp(2.2, 3.6);
    final dotR = _dotRadius(unit);
    final layerBounds = Offset.zero & size;

    final scaledPtsList = <List<Offset>>[];
    final smoothPaths = <Path?>[];
    for (final s in strokes) {
      final pts = s.pathPoints
          .map((p) => Offset(p.dx * size.width, p.dy * size.height))
          .toList();
      scaledPtsList.add(pts);
      smoothPaths.add(_isDotStroke(s, pts) ? null : _buildSmoothPath(pts));
    }

    // ── الطبقة 1: المضمار المفرّغ بإطار ملون متّصل نظيف (بدون خطوط متقاطعة بالداخل) ──
    canvas.saveLayer(layerBounds, Paint());
    // 1أ. الظل الخارجي الملون لكل المقاطع
    for (int i = 0; i < strokes.length; i++) {
      final s = strokes[i];
      final pts = scaledPtsList[i];
      if (pts.isEmpty) continue;
      if (_isDotStroke(s, pts)) {
        canvas.drawCircle(
          pts.first,
          dotR + borderW,
          Paint()..color = outlineColor..style = PaintingStyle.fill,
        );
      } else {
        final tw = _trackWidthFor(s, unit);
        canvas.drawPath(
          smoothPaths[i]!,
          Paint()
            ..color = outlineColor
            ..strokeWidth = tw + borderW * 2
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..style = PaintingStyle.stroke,
        );
      }
    }
    // 1ب. تفريغ الداخل باللون الأبيض الناصع لإزالة أي تقاطعات داخلية
    for (int i = 0; i < strokes.length; i++) {
      final s = strokes[i];
      final pts = scaledPtsList[i];
      if (pts.isEmpty) continue;
      if (_isDotStroke(s, pts)) {
        canvas.drawCircle(
          pts.first,
          dotR,
          Paint()..color = Colors.white..style = PaintingStyle.fill,
        );
      } else {
        final tw = _trackWidthFor(s, unit);
        canvas.drawPath(
          smoothPaths[i]!,
          Paint()
            ..color = Colors.white
            ..strokeWidth = tw
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..style = PaintingStyle.stroke,
        );
      }
    }
    canvas.restore();

    // ── الطبقة 2: التلوين التفاعلي للطفل مقصوصاً تماماً داخل حدود المضمار ──
    if (completedStrokePaths.isNotEmpty || currentDrawingPoints.isNotEmpty) {
      canvas.saveLayer(layerBounds, Paint());
      // قناع المضمار الداخلي (يمنع خروج تلوين الطفل خارج الحدود الملونة أبداً)
      for (int i = 0; i < strokes.length; i++) {
        final s = strokes[i];
        final pts = scaledPtsList[i];
        if (pts.isEmpty) continue;
        if (_isDotStroke(s, pts)) {
          canvas.drawCircle(pts.first, dotR - 0.8, Paint()..color = Colors.white);
        } else {
          final tw = _trackWidthFor(s, unit);
          canvas.drawPath(
            smoothPaths[i]!,
            Paint()
              ..color = Colors.white
              ..strokeWidth = tw - 1.2
              ..strokeCap = StrokeCap.round
              ..strokeJoin = StrokeJoin.round
              ..style = PaintingStyle.stroke,
          );
        }
      }

      // رسم تلوين الطفل داخل القناع بـ BlendMode.srcIn
      canvas.saveLayer(layerBounds, Paint()..blendMode = BlendMode.srcIn);
      final fillColor = isAllCompleted
          ? AppSemanticColors.emeraldAccent.withValues(alpha: 0.85)
          : outlineColor.withValues(alpha: 0.34);

      for (int i = 0; i < completedStrokePaths.length && i < strokes.length; i++) {
        final s = strokes[i];
        final pts = scaledPtsList[i];
        if (pts.isEmpty) continue;
        if (_isDotStroke(s, pts)) {
          canvas.drawCircle(pts.first, dotR, Paint()..color = fillColor);
        } else {
          final tw = _trackWidthFor(s, unit);
          canvas.drawPath(
            smoothPaths[i]!,
            Paint()
              ..color = fillColor
              ..strokeWidth = tw
              ..strokeCap = StrokeCap.round
              ..strokeJoin = StrokeJoin.round
              ..style = PaintingStyle.stroke,
          );
        }
      }

      if (currentDrawingPoints.isNotEmpty && currentStrokeIndex < strokes.length) {
        final activeStroke = strokes[currentStrokeIndex];
        final tw = _trackWidthFor(activeStroke, unit);
        final activeInk = outlineColor.withValues(alpha: 0.52);
        if (currentDrawingPoints.length == 1) {
          canvas.drawCircle(currentDrawingPoints.first, tw * 0.45, Paint()..color = activeInk);
        } else {
          final drawPath = Path()..moveTo(currentDrawingPoints.first.dx, currentDrawingPoints.first.dy);
          for (int j = 1; j < currentDrawingPoints.length; j++) {
            drawPath.lineTo(currentDrawingPoints[j].dx, currentDrawingPoints[j].dy);
          }
          canvas.drawPath(
            drawPath,
            Paint()
              ..color = activeInk
              ..strokeWidth = tw * 0.92
              ..strokeCap = StrokeCap.round
              ..strokeJoin = StrokeJoin.round
              ..style = PaintingStyle.stroke,
          );
        }
      }
      canvas.restore(); // srcIn
      canvas.restore(); // mask
    }

    // ── الطبقة 3: الخط المتقطع الكحلي (#1B2A4A) + رؤوس الأسهم المثلثية ──
    final dashLen = (unit * 0.025).clamp(6.0, 11.0);
    final gapLen = (unit * 0.018).clamp(4.5, 8.0);
    final dashStrokeW = (unit * 0.0085).clamp(2.0, 3.2);
    final arrowSize = (unit * 0.036).clamp(9.0, 15.0);

    for (int sIdx = 0; sIdx < strokes.length; sIdx++) {
      final s = strokes[sIdx];
      final pts = scaledPtsList[sIdx];
      if (pts.isEmpty) continue;
      final isCompleted = sIdx < currentStrokeIndex || isAllCompleted;
      final isCurrent = sIdx == currentStrokeIndex && !isAllCompleted;

      final guideColor = isCompleted
          ? Colors.white.withValues(alpha: isAllCompleted ? 0.45 : 0.0)
          : _navyGuide.withValues(alpha: isCurrent ? 0.95 : 0.65);

      if (guideColor.a == 0) continue;

      if (_isDotStroke(s, pts)) {
        // الدائرة المتقطعة بسهم دائري (مثل ب، ذ، ز، ش، ن في الصور المرجعية)
        _drawCircularDotGuide(
          canvas,
          pts.first,
          dotR * 0.54,
          guideColor,
          dashStrokeW,
          arrowSize * 0.72,
        );
      } else {
        final path = smoothPaths[sIdx]!;
        _drawDashedPathWithArrows(
          canvas,
          path,
          guideColor,
          dashStrokeW,
          dashLen,
          gapLen,
          arrowSize,
          unit,
        );
      }
    }

    // ── الطبقة 4: نقطة البداية الصفراء الذهبية (#FBBF24) + ترقيم الخطوات ──
    if (!isAllCompleted) {
      final dotStartR = (unit * 0.025).clamp(7.0, 11.5);
      final showNumbers = strokes.length > 1;

      for (int sIdx = strokes.length - 1; sIdx >= 0; sIdx--) {
        if (sIdx < currentStrokeIndex) continue;
        final s = strokes[sIdx];
        final pts = scaledPtsList[sIdx];
        if (pts.isEmpty) continue;

        final isCurrent = sIdx == currentStrokeIndex;
        final isDot = _isDotStroke(s, pts);
        final startPx = isDot
            ? Offset(pts.first.dx + dotR * 0.54, pts.first.dy)
            : pts.first;

        if (isCurrent) {
          final haloR = dotStartR * (1.45 + pulseValue * 0.65);
          canvas.drawCircle(
            startPx,
            haloR,
            Paint()..color = _goldStart.withValues(alpha: 0.36 * (1.0 - pulseValue)),
          );
        }

        final r = isDot ? dotStartR * 0.68 : (isCurrent ? dotStartR * 1.18 : dotStartR * 0.92);
        canvas.drawCircle(
          startPx,
          r,
          Paint()..color = isCurrent ? _goldStart : AppSemanticColors.brightYellow,
        );
        if (isCurrent) {
          canvas.drawCircle(
            startPx,
            r,
            Paint()
              ..color = _goldBorder
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6,
          );
        }

        if (showNumbers && !isDot) {
          final tp = TextPainter(
            text: TextSpan(
              text: s.label,
              style: TextStyle(
                fontFamily: 'NotoNaskhArabic',
                fontSize: (r * 1.15).clamp(9.0, 14.0),
                fontWeight: FontWeight.w900,
                color: _navyGuide,
                height: 1.0,
              ),
            ),
            textDirection: TextDirection.rtl,
          )..layout();
          tp.paint(canvas, startPx - Offset(tp.width / 2, tp.height / 2));
        }
      }
    }

    // مؤشر لطيف على طرف إصبع الطفل أثناء التتبع
    if (currentDrawingPoints.isNotEmpty && !isAllCompleted) {
      final tip = currentDrawingPoints.last;
      canvas.drawCircle(tip, 11.0, Paint()..color = Colors.white.withValues(alpha: 0.9));
      canvas.drawCircle(tip, 7.0, Paint()..color = _goldStart);
    }
  }

  void _drawDashedPathWithArrows(
    Canvas canvas,
    Path path,
    Color color,
    double strokeW,
    double dashLen,
    double gapLen,
    double arrowSize,
    double unit,
  ) {
    final dashPaint = Paint()
      ..color = color
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (final metric in path.computeMetrics()) {
      final total = metric.length;
      if (total < 4.0) continue;

      // ترك هامش صغير قبل رأس السهم النهائي
      final dashEndLimit = math.max(0.0, total - arrowSize * 0.55);
      double dist = 0.0;
      while (dist < dashEndLimit) {
        final nextEnd = math.min(dist + dashLen, dashEndLimit);
        canvas.drawPath(metric.extractPath(dist, nextEnd), dashPaint);
        dist += dashLen + gapLen;
      }

      // سهم عند نهاية المسار دائماً
      final endOffset = math.max(0.0, total - 1.0);
      final endTan = metric.getTangentForOffset(endOffset);
      if (endTan != null) {
        _drawArrowHead(canvas, endTan.position, -endTan.angle, arrowSize, color);
      }

      // أسهم إضافية موزّعة بانتظام على المسارات الطويلة والحلقية (مطابقة لـ هـ، م، ص، ن، ب)
      if (total > unit * 0.42) {
        final List<double> midFractions;
        if (total > unit * 1.85) {
          midFractions = const [0.13, 0.28, 0.54, 0.72, 0.87];
        } else if (total > unit * 1.35) {
          midFractions = const [0.22, 0.50, 0.76];
        } else if (total > unit * 0.95) {
          midFractions = const [0.33, 0.66];
        } else {
          midFractions = const [0.50];
        }
        for (final f in midFractions) {
          final tan = metric.getTangentForOffset(total * f);
          if (tan != null) {
            _drawArrowHead(canvas, tan.position, -tan.angle, arrowSize * 0.88, color);
          }
        }
      }
    }
  }

  void _drawCircularDotGuide(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
    double strokeW,
    double arrowSize,
  ) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    // قوس منقط يبدأ من الساعة 3 ويدور مع عقارب الساعة 270 درجة (مثل الصور المرجعية)
    const startAngle = 0.25;
    const sweepTotal = math.pi * 1.48;
    const segments = 6;
    const segStep = sweepTotal / segments;
    final p = Paint()
      ..color = color
      ..strokeWidth = strokeW * 0.9
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < segments; i++) {
      canvas.drawArc(rect, startAngle + i * segStep, segStep * 0.58, false, p);
    }

    const endAngle = startAngle + sweepTotal;
    final tip = Offset(
      center.dx + radius * math.cos(endAngle),
      center.dy + radius * math.sin(endAngle),
    );
    final tangentAngle = endAngle + math.pi / 2;
    _drawArrowHead(canvas, tip, tangentAngle, arrowSize, color);
  }

  void _drawArrowHead(
    Canvas canvas,
    Offset tip,
    double angle,
    double size,
    Color color,
  ) {
    final path = Path();
    final p1 = tip - Offset(size * math.cos(angle - 0.52), size * math.sin(angle - 0.52));
    final p2 = tip - Offset(size * math.cos(angle + 0.52), size * math.sin(angle + 0.52));
    path.moveTo(tip.dx, tip.dy);
    path.lineTo(p1.dx, p1.dy);
    path.lineTo(p2.dx, p2.dy);
    path.close();
    canvas.drawPath(path, Paint()..color = color..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(covariant ArabicLetterTracingPainter oldDelegate) => true;
}
