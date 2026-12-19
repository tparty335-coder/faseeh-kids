import 'package:flutter/material.dart';
import 'package:faseeh_kids/features/lessons/data/manifests/dhaal_manifest.dart';
import 'package:faseeh_kids/features/lessons/screens/universal/stations/universal_games_station.dart';

/// محطة ألعاب حرف الذال — مفوَّضة إلى المحرك الموحّد [UniversalGamesStation].
class DhaalGamesStation extends StatelessWidget {
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const DhaalGamesStation({
    super.key,
    required this.onNext,
    required this.onPrevious,
  });

  @override
  Widget build(BuildContext context) {
    return UniversalGamesStation(
      manifest: dhaalManifest,
      onNext: onNext,
      onPrevious: onPrevious,
    );
  }
}
