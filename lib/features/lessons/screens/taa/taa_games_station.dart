import 'package:flutter/material.dart';
import 'package:faseeh_kids/features/lessons/data/manifests/taa_manifest.dart';
import 'package:faseeh_kids/features/lessons/screens/universal/stations/universal_games_station.dart';

/// محطة ألعاب حرف التاء — مفوَّضة إلى المحرك الموحّد [UniversalGamesStation].
class TaaGamesStation extends StatelessWidget {
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const TaaGamesStation({
    super.key,
    required this.onNext,
    required this.onPrevious,
  });

  @override
  Widget build(BuildContext context) {
    return UniversalGamesStation(
      manifest: taaManifest,
      onNext: onNext,
      onPrevious: onPrevious,
    );
  }
}
