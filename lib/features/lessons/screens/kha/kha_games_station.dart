import 'package:flutter/material.dart';
import 'package:faseeh_kids/features/lessons/data/manifests/kha_manifest.dart';
import 'package:faseeh_kids/features/lessons/screens/universal/stations/universal_games_station.dart';

/// محطة ألعاب حرف الخاء — مفوَّضة إلى المحرك الموحّد [UniversalGamesStation].
class KhaGamesStation extends StatelessWidget {
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const KhaGamesStation({
    super.key,
    required this.onNext,
    required this.onPrevious,
  });

  @override
  Widget build(BuildContext context) {
    return UniversalGamesStation(
      manifest: khaManifest,
      onNext: onNext,
      onPrevious: onPrevious,
    );
  }
}
