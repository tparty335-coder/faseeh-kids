import 'package:flutter/material.dart';
import 'package:faseeh_kids/features/lessons/data/manifests/alif_manifest.dart';
import 'package:faseeh_kids/features/lessons/screens/universal/stations/universal_games_station.dart';

/// محطة ألعاب حرف الألف — مفوَّضة إلى المحرك الموحّد [UniversalGamesStation].
class AlifGamesStation extends StatelessWidget {
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const AlifGamesStation({
    super.key,
    required this.onNext,
    required this.onPrevious,
  });

  @override
  Widget build(BuildContext context) {
    return UniversalGamesStation(
      manifest: alifManifest,
      onNext: onNext,
      onPrevious: onPrevious,
    );
  }
}
