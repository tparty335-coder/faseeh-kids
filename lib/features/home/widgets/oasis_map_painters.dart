import 'package:flutter/material.dart';
import 'package:faseeh_kids/features/assessment/data/assessment_curriculum_data.dart';
import 'package:faseeh_kids/features/assessment/models/assessment_models.dart';

/// بوابة اختبار قياس المستوى الذهبية بعد كل ٧ حروف على خريطة الواحات
class UnitCheckpointGate extends StatelessWidget {
  final AssessmentUnitSpec unit;
  final UnitAssessmentResult? result;
  final double width;
  final double height;
  final bool compact;
  final VoidCallback onTap;

  const UnitCheckpointGate({
    super.key,
    required this.unit,
    required this.result,
    required this.width,
    required this.height,
    required this.compact,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final mastery = result?.masteryLevel;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          width: width,
          height: height,
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 10 : 14,
            vertical: compact ? 6 : 8,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [unit.primaryColor, unit.secondaryColor],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [
              BoxShadow(
                color: unit.primaryColor.withValues(alpha: 0.38),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: compact ? 36 : 42,
                height: compact ? 36 : 42,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.22),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  mastery?.badgeEmoji ?? '🏆',
                  style: TextStyle(fontSize: compact ? 20 : 24),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        'اخْتِبَارُ: ${unit.titleAr}',
                        maxLines: 1,
                        style: TextStyle(
                          fontFamily: 'NotoNaskhArabic',
                          fontSize: compact ? 12.5 : 14.5,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        result != null
                            ? 'النَّتِيجَةُ: ${result!.percent.round()}%'
                            : 'بَعْدَ ٧ حُرُوفٍ • ابْدَأْ',
                        maxLines: 1,
                        style: TextStyle(
                          fontFamily: 'NotoNaskhArabic',
                          fontSize: compact ? 10.5 : 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white.withValues(alpha: 0.94),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Custom Painter to draw smooth connecting desert trail between stage nodes
class OasisPathPainter extends CustomPainter {
  final List<Offset> positions;
  final int unlockedCount;

  OasisPathPainter({
    required this.positions,
    required this.unlockedCount,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (positions.length < 2) return;

    final path = Path();
    path.moveTo(positions.first.dx, positions.first.dy);

    for (int i = 0; i < positions.length - 1; i++) {
      final p1 = positions[i];
      final p2 = positions[i + 1];
      final controlPointX = (p1.dx + p2.dx) / 2;
      final controlPointY = (p1.dy + p2.dy) / 2;

      path.quadraticBezierTo(p1.dx, p1.dy, controlPointX, controlPointY);
    }
    path.lineTo(positions.last.dx, positions.last.dy);

    final borderPaint = Paint()
      ..color = const Color(0xFFD4A017).withValues(alpha: 0.4)
      ..strokeWidth = 16.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, borderPaint);

    final roadPaint = Paint()
      ..color = const Color(0xFFFFF3E0).withValues(alpha: 0.9)
      ..strokeWidth = 10.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, roadPaint);
  }

  @override
  bool shouldRepaint(covariant OasisPathPainter oldDelegate) {
    return oldDelegate.positions != positions ||
        oldDelegate.unlockedCount != unlockedCount;
  }
}
