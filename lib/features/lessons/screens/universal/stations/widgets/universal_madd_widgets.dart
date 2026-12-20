import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:faseeh_kids/core/widgets/faseeh_asset_image.dart';
import 'package:faseeh_kids/core/theme/app_semantic_colors.dart';

class HighlightedMaddWord extends StatelessWidget {
  final String word;
  final String maddSegment;
  final Color highlightColor;
  final double fontSize;

  const HighlightedMaddWord({
    super.key,
    required this.word,
    required this.maddSegment,
    required this.highlightColor,
    required this.fontSize,
  });

  static bool _isDiacritic(int codeUnit) =>
      (codeUnit >= 0x064B && codeUnit <= 0x065F) || codeUnit == 0x0670;

  @override
  Widget build(BuildContext context) {
    final baseStyle = TextStyle(
      fontFamily: 'NotoNaskhArabic',
      fontSize: fontSize,
      fontWeight: FontWeight.w900,
      color: AppSemanticColors.navyInk,
      height: 1.2,
    );

    // نستخرج الحروف الأساسية فقط للعثور الدقيق على موقع مقطع المد مع الحفاظ على التشكيل الكامل
    final wordUnits = word.codeUnits;
    final cleanWordChars = <int>[];
    final cleanToOrigStart = <int>[];
    for (int i = 0; i < wordUnits.length; i++) {
      if (!_isDiacritic(wordUnits[i])) {
        cleanWordChars.add(wordUnits[i]);
        cleanToOrigStart.add(i);
      }
    }
    final cleanSeg = maddSegment.codeUnits.where((u) => !_isDiacritic(u)).toList();

    int matchCleanIdx = -1;
    if (cleanSeg.isNotEmpty && cleanWordChars.length >= cleanSeg.length) {
      for (int i = 0; i <= cleanWordChars.length - cleanSeg.length; i++) {
        bool ok = true;
        for (int j = 0; j < cleanSeg.length; j++) {
          if (cleanWordChars[i + j] != cleanSeg[j]) {
            ok = false;
            break;
          }
        }
        if (ok) {
          matchCleanIdx = i;
          break;
        }
      }
    }

    if (matchCleanIdx < 0) {
      return Text(word, style: baseStyle.copyWith(color: highlightColor));
    }

    final startOrig = cleanToOrigStart[matchCleanIdx];
    final endClean = matchCleanIdx + cleanSeg.length;
    final endOrig = endClean < cleanToOrigStart.length
        ? cleanToOrigStart[endClean]
        : word.length;

    final before = word.substring(0, startOrig);
    final middle = word.substring(startOrig, endOrig);
    final after = word.substring(endOrig);

    return Text.rich(
      TextSpan(
        style: baseStyle,
        children: [
          if (before.isNotEmpty) TextSpan(text: before),
          TextSpan(
            text: middle,
            style: baseStyle.copyWith(color: highlightColor),
          ),
          if (after.isNotEmpty) TextSpan(text: after),
        ],
      ),
      textDirection: TextDirection.rtl,
    );
  }
}

/// يعرض صورة مثال المد سواء كاملة أو مقصوصة بدقة (`imageCropRect`) بدون تشويه أو زوائد
class MaddIllustration extends StatefulWidget {
  final String imagePath;
  final Rect? cropRect;

  const MaddIllustration({super.key, required this.imagePath, this.cropRect});

  @override
  State<MaddIllustration> createState() => MaddIllustrationState();
}

class MaddIllustrationState extends State<MaddIllustration> {
  ImageStream? _stream;
  ImageStreamListener? _listener;
  ui.Image? _image;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.cropRect != null) _resolveImage();
  }

  @override
  void didUpdateWidget(covariant MaddIllustration oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imagePath != widget.imagePath || oldWidget.cropRect != widget.cropRect) {
      if (widget.cropRect != null) {
        _resolveImage();
      } else {
        _unsubscribe();
      }
    }
  }

  void _unsubscribe() {
    if (_stream != null && _listener != null) {
      _stream!.removeListener(_listener!);
    }
    _stream = null;
    _listener = null;
  }

  void _resolveImage() {
    _unsubscribe();
    final provider = faseehAssetImageProvider(widget.imagePath);
    final stream = provider.resolve(createLocalImageConfiguration(context));
    _stream = stream;
    _listener = ImageStreamListener(
      (ImageInfo info, bool _) {
        if (mounted) setState(() => _image = info.image);
      },
      onError: (Object _, StackTrace? __) {},
    );
    stream.addListener(_listener!);
  }

  @override
  void dispose() {
    _unsubscribe();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final crop = widget.cropRect;
    if (crop == null) {
      return FaseehAssetImage(
        widget.imagePath,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const Center(
          child: Icon(Icons.image_outlined, size: 42, color: AppSemanticColors.slateHint),
        ),
      );
    }
    final img = _image;
    if (img == null) {
      return const ColoredBox(color: Color(0xFFFFF7E8));
    }
    return CustomPaint(
      painter: CroppedMaddPainter(image: img, cropRect: crop),
    );
  }
}

class CroppedMaddPainter extends CustomPainter {
  final ui.Image image;
  final Rect cropRect;

  const CroppedMaddPainter({required this.image, required this.cropRect});

  @override
  void paint(Canvas canvas, Size size) {
    final w = image.width.toDouble();
    final h = image.height.toDouble();
    final src = Rect.fromLTRB(
      cropRect.left * w,
      cropRect.top * h,
      cropRect.right * w,
      cropRect.bottom * h,
    );
    if (src.width <= 0 || src.height <= 0 || size.isEmpty) return;
    final fitted = applyBoxFit(BoxFit.contain, src.size, size);
    final dst = Alignment.center.inscribe(fitted.destination, Offset.zero & size);
    canvas.drawImageRect(
      image,
      src,
      dst,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  @override
  bool shouldRepaint(covariant CroppedMaddPainter oldDelegate) =>
      oldDelegate.image != image || oldDelegate.cropRect != cropRect;
}
