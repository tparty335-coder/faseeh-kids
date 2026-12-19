import 'package:flutter/material.dart';
import 'package:faseeh_kids/core/services/asset_pack_service.dart';

/// Resolves an asset path to a delivered Play Asset Delivery [FileImage]
/// when present on disk, or seamlessly falls back to bundled [AssetImage].
ImageProvider<Object> faseehAssetImageProvider(String assetPath) {
  final delivered = AssetPackService.resolveDeliveredFileSync(assetPath);
  if (delivered != null) {
    return FileImage(delivered);
  }
  return AssetImage(assetPath);
}

/// Drop-in replacement for [Image.asset] that supports `fast-follow`
/// Play Asset Delivery packs with zero layout flicker.
class FaseehAssetImage extends StatelessWidget {
  final String assetPath;
  final BoxFit? fit;
  final double? width;
  final double? height;
  final AlignmentGeometry alignment;
  final Widget Function(BuildContext, Object, StackTrace?)? errorBuilder;

  const FaseehAssetImage(
    this.assetPath, {
    super.key,
    this.fit,
    this.width,
    this.height,
    this.alignment = Alignment.center,
    this.errorBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final delivered = AssetPackService.resolveDeliveredFileSync(assetPath);
    if (delivered != null) {
      return Image.file(
        delivered,
        fit: fit,
        width: width,
        height: height,
        alignment: alignment,
        errorBuilder: errorBuilder,
      );
    }
    return Image.asset(
      assetPath,
      fit: fit,
      width: width,
      height: height,
      alignment: alignment,
      errorBuilder: errorBuilder,
    );
  }
}
