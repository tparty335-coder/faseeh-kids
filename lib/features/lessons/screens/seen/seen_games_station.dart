import 'package:flutter/material.dart';
import 'package:faseeh_kids/features/lessons/data/manifests/seen_manifest.dart';
import 'package:faseeh_kids/features/lessons/screens/universal/stations/universal_games_station.dart';

/// محطة ألعاب حرف السين — مفوَّضة إلى المحرك الموحّد [UniversalGamesStation].
class SeenGamesStation extends StatelessWidget {
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const SeenGamesStation({
    super.key,
    required this.onNext,
    required this.onPrevious,
  });

  @override
  Widget build(BuildContext context) {
    return UniversalGamesStation(
      manifest: seenManifest,
      onNext: onNext,
      onPrevious: onPrevious,
    );
  }
}
