import 'package:flutter/material.dart';
import 'package:faseeh_kids/features/lessons/data/manifests/raa_manifest.dart';
import 'package:faseeh_kids/features/lessons/screens/universal/stations/universal_games_station.dart';

/// محطة ألعاب حرف الراء — مفوَّضة إلى المحرك الموحّد [UniversalGamesStation].
class RaaGamesStation extends StatelessWidget {
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const RaaGamesStation({
    super.key,
    required this.onNext,
    required this.onPrevious,
  });

  @override
  Widget build(BuildContext context) {
    return UniversalGamesStation(
      manifest: raaManifest,
      onNext: onNext,
      onPrevious: onPrevious,
    );
  }
}
