import 'package:flutter/material.dart';
import 'package:faseeh_kids/core/widgets/faseeh_asset_image.dart';
import 'package:faseeh_kids/core/theme/app_semantic_colors.dart';

/// شارة الجولة والنقاط الموحّدة أعلى مشهد اللعبة — عالية التباين (WCAG AA+)
/// وتستخدم أيقونات متجهية واضحة بدلاً من الرموز التعبيرية المتكسّرة على Android.
class GameRoundScoreBadge extends StatelessWidget {
  final IconData gameIcon;
  final int roundIndex;
  final int totalRounds;
  final int score;

  const GameRoundScoreBadge({
    super.key,
    required this.gameIcon,
    required this.roundIndex,
    required this.totalRounds,
    required this.score,
  });

  @override
  Widget build(BuildContext context) {
    final current = roundIndex + 1;
    return Semantics(
      label: 'الجولة $current من $totalRounds، النقاط $score',
      excludeSemantics: true,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
          decoration: BoxDecoration(
            color: AppSemanticColors.slateDark.withValues(alpha: 0.90),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.20),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            textDirection: TextDirection.rtl,
            children: [
              Icon(gameIcon, color: const Color(0xFF93C5FD), size: 18),
              const SizedBox(width: 7),
              Text(
                'الجولة $current / $totalRounds',
                style: const TextStyle(
                  color: Colors.white,
                  fontFamily: 'NotoNaskhArabic',
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  height: 1.2,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Container(
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.55),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const Icon(
                Icons.star_rounded,
                color: Color(0xFFFACC15),
                size: 20,
              ),
              const SizedBox(width: 4),
              Text(
                '$score',
                style: const TextStyle(
                  color: Colors.white,
                  fontFamily: 'NotoNaskhArabic',
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// شارة صح/خطأ متجهية بزاوية العنصر حتى لا تحجب الكلمة أو الصورة العربية.
class GameResultBadge extends StatelessWidget {
  final bool isCorrect;
  final double size;

  const GameResultBadge({
    super.key,
    required this.isCorrect,
    this.size = 28,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Icon(
        isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
        color: isCorrect ? AppSemanticColors.greenDeep : AppSemanticColors.redDeep,
        size: size,
      ),
    );
  }
}

/// يحسب موضع شارة الجولة/النقاط ليلتصق أعلى إطار اللعبة مباشرةً
/// (قانون القرب في Gestalt) مع الحفاظ على مسافة آمنة في الشاشات الأفقية القصيرة.
double gameScoreBadgeTop(double imageTopOffset) {
  return imageTopOffset >= 52 ? imageTopOffset - 46 : 8;
}

/// يحسب أبعاد المشهد المرئي بعد قص حواف المصدر غير المرغوبة دون المساس بالملف الأصلي
/// ودون أي انحراف في إحداثيات مناطق اللمس.
class TrimmedSceneLayout {
  final double trimLeft;
  final double trimTop;
  final double drawWidth;
  final double drawHeight;
  final double offsetX;
  final double offsetY;
  final double scaleX;
  final double scaleY;

  const TrimmedSceneLayout({
    required this.trimLeft,
    required this.trimTop,
    required this.drawWidth,
    required this.drawHeight,
    required this.offsetX,
    required this.offsetY,
    required this.scaleX,
    required this.scaleY,
  });

  factory TrimmedSceneLayout.compute({
    required double containerW,
    required double containerH,
    required double imgW,
    required double imgH,
    required EdgeInsets sourceTrim,
  }) {
    final visW = (imgW - sourceTrim.left - sourceTrim.right).clamp(1.0, imgW);
    final visH = (imgH - sourceTrim.top - sourceTrim.bottom).clamp(1.0, imgH);
    final ia = visW / visH;
    final sa = containerW / containerH;

    double dW, dH, ox, oy;
    if (sa < ia) {
      dW = containerW;
      dH = containerW / ia;
      ox = 0;
      oy = (containerH - dH) / 2;
    } else {
      dH = containerH;
      dW = containerH * ia;
      ox = (containerW - dW) / 2;
      oy = 0;
    }

    return TrimmedSceneLayout(
      trimLeft: sourceTrim.left,
      trimTop: sourceTrim.top,
      drawWidth: dW,
      drawHeight: dH,
      offsetX: ox,
      offsetY: oy,
      scaleX: dW / visW,
      scaleY: dH / visH,
    );
  }

  /// يحوّل إحداثي بكسل من الصورة الأصلية إلى موضع داخل الإطار المقصوص.
  double x(double sourcePx) => (sourcePx - trimLeft) * scaleX;
  double y(double sourcePy) => (sourcePy - trimTop) * scaleY;

  /// يبني عنصر الصورة الأصلية مزاحاً داخل الـ ClipRRect المقصوص بدقة بكسلية.
  Widget buildClippedImage({
    required String imagePath,
    required double imgW,
    required double imgH,
    required double borderRadius,
    required List<Widget> overlays,
  }) {
    return Positioned(
      left: offsetX,
      top: offsetY,
      width: drawWidth,
      height: drawHeight,
      child: Container(
        decoration: borderRadius > 0
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(borderRadius),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              )
            : null,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: Stack(
            children: [
              Positioned(
                left: -trimLeft * scaleX,
                top: -trimTop * scaleY,
                width: imgW * scaleX,
                height: imgH * scaleY,
                child: FaseehAssetImage(imagePath, fit: BoxFit.fill),
              ),
              ...overlays,
            ],
          ),
        ),
      ),
    );
  }
}
