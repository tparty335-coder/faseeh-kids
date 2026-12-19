import 'package:flutter/material.dart';
import 'package:faseeh_kids/features/lessons/data/manifests/ha_manifest.dart';
import 'package:faseeh_kids/features/lessons/screens/universal/stations/universal_games_station.dart';

/// محطة ألعاب حرف الحاء — مفوَّضة إلى المحرك الموحّد [UniversalGamesStation].
class HaGamesStation extends StatelessWidget {
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const HaGamesStation({
    super.key,
    required this.onNext,
    required this.onPrevious,
  });

  @override
  Widget build(BuildContext context) {
    return UniversalGamesStation(
      manifest: haManifest,
      onNext: onNext,
      onPrevious: onPrevious,
    );
  }
}
