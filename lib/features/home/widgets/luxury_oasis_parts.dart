import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:faseeh_kids/core/theme/app_semantic_colors.dart';

// ─── Luxury Oasis Node Widget (Pond + Island + Glowing Letter + Falcon) ───
class LuxuryOasisNode extends StatelessWidget {
  final String letter;
  final int index;
  final bool isCurrent;
  final bool isUnlocked;
  final AnimationController pulse;
  final VoidCallback onTap;

  const LuxuryOasisNode({
    super.key,
    required this.letter,
    required this.index,
    required this.isCurrent,
    required this.isUnlocked,
    required this.pulse,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 180,
        height: 180,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // 1. Crystal Water Pond & Radial Glow
            AnimatedBuilder(
              animation: pulse,
              builder: (context, _) {
                final glow = isCurrent ? (pulse.value * 12.0 + 8.0) : 6.0;
                return Container(
                  width: 130,
                  height: 90,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(
                      Radius.elliptical(130, isCurrent ? 95 : 90),
                    ),
                    gradient: RadialGradient(
                      colors: isUnlocked
                          ? [
                              AppSemanticColors.cyanGlow,
                              const Color(0xFF0091EA),
                              const Color(0xFF01579B),
                              const Color(0xFF002244),
                            ]
                          : [
                              Colors.blueGrey.shade700,
                              Colors.blueGrey.shade900,
                            ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (isUnlocked ? AppSemanticColors.cyanGlow : Colors.blueGrey)
                            .withValues(alpha: isCurrent ? 0.6 : 0.3),
                        blurRadius: glow + 10,
                        spreadRadius: isCurrent ? 3 : 0,
                      ),
                      BoxShadow(
                        color: AppSemanticColors.sunYellow.withValues(alpha: isCurrent ? 0.35 : 0.1),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                );
              },
            ),

            // 2. Palm Trees Framing
            Positioned(
              left: 10,
              top: 25,
              child: const Text('🌴', style: TextStyle(fontSize: 34)),
            ),
            Positioned(
              right: 12,
              top: 30,
              child: const Text('🌴', style: TextStyle(fontSize: 28)),
            ),

            // 3. Central Island / Falcon Mascot for Current Node
            if (isCurrent)
              Positioned(
                top: 40,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Golden Falcon Mascot
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFFFF9C4).withValues(alpha: 0.2),
                        boxShadow: [
                          BoxShadow(
                            color: AppSemanticColors.sunYellow.withValues(alpha: 0.6),
                            blurRadius: 16,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const Text('🦅', style: TextStyle(fontSize: 38)),
                    ).animate(onPlay: (c) => c.repeat(reverse: true)).moveY(
                          begin: 0,
                          end: -6,
                          duration: 1500.ms,
                          curve: Curves.easeInOut,
                        ),
                  ],
                ),
              ),

            // 4. Floating Luminescent Arabic Letter
            Positioned(
              top: isCurrent ? 0 : 35,
              child: AnimatedBuilder(
                animation: pulse,
                builder: (context, _) {
                  final glowRadius = isCurrent ? (pulse.value * 14.0 + 12.0) : 8.0;
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    decoration: BoxDecoration(
                      color: isCurrent
                          ? AppSemanticColors.sunYellow.withValues(alpha: 0.2)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      letter,
                      style: TextStyle(
                        fontFamily: 'NotoNaskhArabic',
                        fontSize: isCurrent ? 44 : 36,
                        fontWeight: FontWeight.w900,
                        color: isUnlocked ? const Color(0xFFFFF9C4) : Colors.white38,
                        shadows: isUnlocked
                            ? [
                                Shadow(
                                  color: AppSemanticColors.sunYellow,
                                  blurRadius: glowRadius,
                                ),
                                Shadow(
                                  color: AppSemanticColors.tangerine,
                                  blurRadius: glowRadius + 12,
                                ),
                                const Shadow(
                                  color: Colors.black54,
                                  blurRadius: 6,
                                  offset: Offset(0, 3),
                                ),
                              ]
                            : null,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Custom Painter: Arabian Night Sky & Layered Dunes ───
class NightSkyAndDunesPainter extends CustomPainter {
  final Animation<double> pulse;

  NightSkyAndDunesPainter({required this.pulse}) : super(repaint: pulse);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // 1. Sky Deep Gradient
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF040714),
          Color(0xFF0A1128),
          Color(0xFF101B3B),
          Color(0xFF1C274C),
        ],
        stops: [0.0, 0.35, 0.7, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, skyPaint);

    // 2. Crescent Moon (Top Center-Right)
    final moonCenter = Offset(size.width * 0.72, 80);
    final moonGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFF9C4).withValues(alpha: 0.3),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: moonCenter, radius: 45));
    canvas.drawCircle(moonCenter, 45, moonGlow);

    final moonPaint = Paint()..color = const Color(0xFFFFF9C4);
    canvas.drawCircle(moonCenter, 14, moonPaint);
    final moonCutout = Paint()..color = const Color(0xFF060B1C);
    canvas.drawCircle(moonCenter.translate(-5, -3), 12, moonCutout);

    // 3. Distant Stars Particle Field
    final starPaint = Paint()..color = Colors.white.withValues(alpha: 0.8);
    final random = math.Random(42);
    for (int i = 0; i < 45; i++) {
      final sx = random.nextDouble() * size.width;
      final sy = random.nextDouble() * (size.height * 0.45);
      final r = random.nextDouble() * 1.5 + 0.5;
      canvas.drawCircle(Offset(sx, sy), r, starPaint);
    }

    // 4. Layered Rolling Dunes Silhouettes with Gold Crests
    _drawDune(canvas, size, 0.45, const Color(0xFF0F1A36), const Color(0xFFD4AF37), 0.3);
    _drawDune(canvas, size, 0.65, const Color(0xFF131F3F), const Color(0xFFE5C07B), 0.4);
    _drawDune(canvas, size, 0.85, const Color(0xFF18264D), AppSemanticColors.sunYellow, 0.5);
  }

  void _drawDune(Canvas canvas, Size size, double heightFactor, Color fillColor, Color crestColor, double crestAlpha) {
    final path = Path();
    final y = size.height * heightFactor;
    path.moveTo(0, y);
    path.quadraticBezierTo(size.width * 0.3, y - 40, size.width * 0.6, y + 20);
    path.quadraticBezierTo(size.width * 0.85, y + 60, size.width, y);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    final fillPaint = Paint()..color = fillColor;
    canvas.drawPath(path, fillPaint);

    // Golden Rim Light on Dune Crest
    final crestPaint = Paint()
      ..color = crestColor.withValues(alpha: crestAlpha)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    canvas.drawPath(path, crestPaint);
  }

  @override
  bool shouldRepaint(covariant NightSkyAndDunesPainter oldDelegate) => true;
}

// ─── Custom Painter: Winding Golden Path with Glowing Streams ───
class LuxuryGoldenPathPainter extends CustomPainter {
  final List<Offset> positions;
  final Animation<double> pulse;

  LuxuryGoldenPathPainter({required this.positions, required this.pulse})
      : super(repaint: pulse);

  @override
  void paint(Canvas canvas, Size size) {
    if (positions.length < 2) return;

    final path = Path();
    path.moveTo(positions.first.dx, positions.first.dy);

    for (int i = 0; i < positions.length - 1; i++) {
      final p0 = positions[i];
      final p1 = positions[i + 1];
      final midY = (p0.dy + p1.dy) / 2;
      path.cubicTo(p0.dx, midY, p1.dx, midY, p1.dx, p1.dy);
    }

    // 1. Path Ambient Golden Glow
    final glowPaint = Paint()
      ..color = AppSemanticColors.sunYellow.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 64.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16);
    canvas.drawPath(path, glowPaint);

    // 2. Solid Sand Gold Path Body
    final pathPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFFE6C280),
          Color(0xFFD4AF37),
          Color(0xFFC59B53),
          Color(0xFFE6C280),
        ],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 44.0
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, pathPaint);

    // 3. Delicate Inner Water Flow Stream
    final streamPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          AppSemanticColors.cyanGlow,
          Color(0xFF00B0FF),
          AppSemanticColors.cyanGlow,
        ],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7.0
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, streamPaint);
  }

  @override
  bool shouldRepaint(covariant LuxuryGoldenPathPainter oldDelegate) => true;
}
