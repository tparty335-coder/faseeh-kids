import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:faseeh_kids/core/widgets/faseeh_asset_image.dart';

class CroppedWhiteIllustration extends StatefulWidget {
  final String imagePath;
  final Rect cropRect;

  const CroppedWhiteIllustration({
    super.key,
    required this.imagePath,
    required this.cropRect,
  });

  @override
  State<CroppedWhiteIllustration> createState() => CroppedWhiteIllustrationState();
}

class CroppedWhiteIllustrationState extends State<CroppedWhiteIllustration> {
  ImageStream? _stream;
  ImageStreamListener? _listener;
  ui.Image? _image;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolveImage();
  }

  @override
  void didUpdateWidget(covariant CroppedWhiteIllustration oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imagePath != widget.imagePath) {
      _resolveImage();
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
        if (mounted) {
          setState(() => _image = info.image);
        }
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
    final img = _image;
    if (img == null) {
      return const ColoredBox(color: Colors.white);
    }
    return CustomPaint(
      painter: CroppedImagePainter(image: img, cropRect: widget.cropRect),
    );
  }
}

class CroppedImagePainter extends CustomPainter {
  final ui.Image image;
  final Rect cropRect;

  const CroppedImagePainter({required this.image, required this.cropRect});

  @override
  void paint(Canvas canvas, Size size) {
    final imgW = image.width.toDouble();
    final imgH = image.height.toDouble();
    final src = Rect.fromLTRB(
      cropRect.left * imgW,
      cropRect.top * imgH,
      cropRect.right * imgW,
      cropRect.bottom * imgH,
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
  bool shouldRepaint(covariant CroppedImagePainter oldDelegate) {
    return oldDelegate.image != image || oldDelegate.cropRect != cropRect;
  }
}
