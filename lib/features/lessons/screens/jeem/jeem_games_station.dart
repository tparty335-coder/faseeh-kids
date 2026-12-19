import 'package:flutter/material.dart';
import 'package:faseeh_kids/features/lessons/data/manifests/jeem_manifest.dart';
import 'package:faseeh_kids/features/lessons/screens/universal/stations/universal_games_station.dart';

/// محطة ألعاب حرف الجيم — مفوَّضة إلى المحرك الموحّد [UniversalGamesStation].
class JeemGamesStation extends StatelessWidget {
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const JeemGamesStation({
    super.key,
    required this.onNext,
    required this.onPrevious,
  });

  @override
  Widget build(BuildContext context) {
    return UniversalGamesStation(
      manifest: jeemManifest,
      onNext: onNext,
      onPrevious: onPrevious,
    );
  }
}
