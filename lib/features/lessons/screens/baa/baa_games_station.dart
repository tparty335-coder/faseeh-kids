import 'package:flutter/material.dart';
import 'package:faseeh_kids/features/lessons/data/manifests/baa_manifest.dart';
import 'package:faseeh_kids/features/lessons/screens/universal/stations/universal_games_station.dart';

/// محطة ألعاب حرف الباء — مفوَّضة إلى المحرك الموحّد [UniversalGamesStation].
class BaaGamesStation extends StatelessWidget {
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const BaaGamesStation({
    super.key,
    required this.onNext,
    required this.onPrevious,
  });

  @override
  Widget build(BuildContext context) {
    return UniversalGamesStation(
      manifest: baaManifest,
      onNext: onNext,
      onPrevious: onPrevious,
    );
  }
}
