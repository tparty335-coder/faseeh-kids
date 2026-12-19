import 'package:flutter/material.dart';
import 'package:faseeh_kids/features/lessons/data/manifests/zaay_manifest.dart';
import 'package:faseeh_kids/features/lessons/screens/universal/stations/universal_games_station.dart';

/// محطة ألعاب حرف الزاي — مفوَّضة إلى المحرك الموحّد [UniversalGamesStation].
class ZaayGamesStation extends StatelessWidget {
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const ZaayGamesStation({
    super.key,
    required this.onNext,
    required this.onPrevious,
  });

  @override
  Widget build(BuildContext context) {
    return UniversalGamesStation(
      manifest: zaayManifest,
      onNext: onNext,
      onPrevious: onPrevious,
    );
  }
}
