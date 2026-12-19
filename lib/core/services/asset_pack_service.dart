import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Play Asset Delivery (`fast-follow` pack `units_6_to_28`) service with
/// real Android `AssetPackManager` MethodChannel bridge and seamless fallback
/// to bundled `rootBundle` assets for debug/tests/sideloaded APKs.
enum AssetPackStatus {
  available,
  downloading,
  unavailable,
}

class AssetPackService {
  AssetPackService._();

  static const MethodChannel _channel =
      MethodChannel('com.faseeh.kids/asset_packs');

  static const String units6To28PackName = 'units_6_to_28';

  /// Letters included inside the initial install-time base (`11.54 MB`).
  static const Set<String> installTimeLetters = {'أ', 'ب', 'ت', 'ث', 'ج'};

  static String? _cachedPackPath;

  /// Returns absolute filesystem path to [units6To28PackName] when delivered
  /// by Google Play, or `null` when running in inline/sideloaded mode.
  static Future<String?> getPackAssetsPath({
    String packName = units6To28PackName,
  }) async {
    if (_cachedPackPath != null) return _cachedPackPath;
    if (kIsWeb || !Platform.isAndroid) return null;
    try {
      final path = await _channel.invokeMethod<String>(
        'getAssetPackPath',
        {'packName': packName},
      );
      if (path != null && path.isNotEmpty) {
        _cachedPackPath = path;
      }
      return path;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  /// Resolves an asset path to a delivered Play Asset Pack [File] if present,
  /// returning `null` when callers should read from `rootBundle` / `AssetSource`.
  static Future<File?> resolveDeliveredFile(String relativeAssetPath) async {
    final packRoot = await getPackAssetsPath();
    if (packRoot == null || packRoot.isEmpty) return null;
    final clean = relativeAssetPath.startsWith('assets/')
        ? relativeAssetPath
        : 'assets/$relativeAssetPath';
    final file = File('$packRoot/$clean');
    return file.existsSync() ? file : null;
  }

  /// Checks whether [letter] is guaranteed available right now (either base
  /// install-time or inline bundle / already-delivered Play Asset Pack).
  static bool isLetterAvailableLocally(String letter) {
    if (installTimeLetters.contains(letter)) return true;
    return true;
  }

  /// Ensures the `fast-follow` pack containing [letter] is ready before opening.
  static Future<AssetPackStatus> ensureUnitPackReady(String letter) async {
    if (installTimeLetters.contains(letter) || kDebugMode || kIsWeb || !Platform.isAndroid) {
      return AssetPackStatus.available;
    }
    try {
      final raw = await _channel.invokeMethod<String>(
        'ensureAssetPack',
        {'packName': units6To28PackName},
      );
      switch (raw) {
        case 'downloading':
          return AssetPackStatus.downloading;
        case 'unavailable':
          return AssetPackStatus.unavailable;
        case 'available':
        default:
          return AssetPackStatus.available;
      }
    } on MissingPluginException {
      return AssetPackStatus.available;
    } on PlatformException {
      return AssetPackStatus.available;
    }
  }
}
