import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:faseeh_kids/features/lessons/data/letter_unit_manifest.dart';
import 'package:faseeh_kids/features/games/screens/universal/generic_word_fishing_game.dart';
import 'package:faseeh_kids/features/games/screens/universal/generic_beehive_game.dart';
import 'package:faseeh_kids/features/games/screens/universal/generic_circus_game.dart';
import 'package:faseeh_kids/features/games/screens/universal/generic_words_match_game.dart';
import 'package:faseeh_kids/features/games/screens/universal/generic_coloring_game.dart';
import 'package:faseeh_kids/services/audio_service.dart';

enum _GameType { fishing, beehive, circus, words, coloring }

/// محطة الألعاب الموحّدة — تعمل لأي LetterUnitManifest دون تكرار شاشات
class UniversalGamesStation extends StatefulWidget {
  final LetterUnitManifest manifest;
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const UniversalGamesStation({
    super.key,
    required this.manifest,
    required this.onNext,
    required this.onPrevious,
  });

  @override
  State<UniversalGamesStation> createState() => _UniversalGamesStationState();
}

class _UniversalGamesStationState extends State<UniversalGamesStation> {
  _GameType? _selectedGame;
  int _menuToken = 0;
  Timer? _introTimer;

  @override
  void initState() {
    super.initState();
    final tk = ++_menuToken;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _introTimer?.cancel();
      _introTimer = Timer(const Duration(milliseconds: 350), () async {
        if (mounted && tk == _menuToken && _selectedGame == null) {
          try {
            await AudioService.instance.stop();
            await AudioService.instance.playAsset(
              'audio/games/games_intro.mp3',
              channel: AudioChannel.voice,
            );
          } catch (_) {}
        }
      });
    });
  }

  @override
  void dispose() {
    _menuToken++;
    _introTimer?.cancel();
    AudioService.instance.stop();
    super.dispose();
  }

  void _backToMenu() {
    AudioService.instance.stop();
    setState(() => _selectedGame = null);
  }

  @override
  Widget build(BuildContext context) {
    if (_selectedGame != null) {
      return Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            color: widget.manifest.topBarColor,
            child: Row(
              children: [
                Tooltip(
                  message: 'العودة للألعاب',
                  child: ElevatedButton.icon(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      _backToMenu();
                    },
                    icon: const Icon(Icons.apps_rounded, size: 19),
                    label: const Text(
                      'قائمة الألعاب',
                      style: TextStyle(
                        fontFamily: 'NotoNaskhArabic',
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: widget.manifest.topBarColor,
                      elevation: 2,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _gameTitle(_selectedGame!),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontFamily: 'NotoNaskhArabic',
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _buildSelectedGame(_selectedGame!)),
        ],
      );
    }
    return _buildMenu();
  }

  String _gameTitle(_GameType t) {
    final l = widget.manifest.letter;
    switch (t) {
      case _GameType.fishing:
        return '🎣 صيد الكلمات ($l)';
      case _GameType.beehive:
        return '🍯 خلية النحل ($l)';
      case _GameType.circus:
        return '🎪 السيرك ($l)';
      case _GameType.words:
        return '📝 مطابقة الكلمات ($l)';
      case _GameType.coloring:
        return '🎨 التلوين والمدود ($l)';
    }
  }

  Widget _buildSelectedGame(_GameType t) {
    switch (t) {
      case _GameType.fishing:
        return GenericWordFishingGame(manifest: widget.manifest, onExit: _backToMenu);
      case _GameType.beehive:
        return GenericBeehiveGame(manifest: widget.manifest, onExit: _backToMenu);
      case _GameType.circus:
        return GenericCircusGame(manifest: widget.manifest, onExit: _backToMenu);
      case _GameType.words:
        return GenericWordsMatchGame(manifest: widget.manifest, onExit: _backToMenu);
      case _GameType.coloring:
        return GenericColoringGame(manifest: widget.manifest, onExit: _backToMenu);
    }
  }

  Widget _buildMenu() {
    final m = widget.manifest;
    final letterDisp = m.letter == 'ه' ? 'هـ' : m.letter;
    final cards = [
      ('🎣', 'لُعْبَةُ صَيْدِ الْكَلِمَاتِ', 'اصْطَدِ الْكَلِمَاتِ الَّتِي تَحْتَوِي حَرْفَ ($letterDisp)', _GameType.fishing, const [Color(0xFF00838F), Color(0xFF26C6DA)]),
      ('🍯', 'خَلِيَّةُ النَّحْلِ', 'اخْتَرِ الْحَرَكَةَ الصَّحِيحَةَ لِحَرْفِ ($letterDisp)', _GameType.beehive, const [Color(0xFFF9A825), Color(0xFFFFD54F)]),
      ('🎪', 'السِّيرْكُ', 'اعْثُرْ عَلَى الصُّورَةِ الَّتِي بِهَا حَرْفُ ($letterDisp)', _GameType.circus, const [Color(0xFFC62828), Color(0xFFEF9A9A)]),
      ('📝', 'مُطَابَقَةُ الْكَلِمَاتِ', 'طَابِقِ الصُّورَةَ مَعَ الْكَلِمَةِ الصَّحِيحَةِ', _GameType.words, const [Color(0xFF6A1B9A), Color(0xFFBA68C8)]),
      ('🎨', 'التَّلْوِينُ وَالْمُدُودُ', 'لَوِّنِ الْكَلِمَاتِ الَّتِي بِهَا مَدٌّ', _GameType.coloring, const [Color(0xFF1565C0), Color(0xFF42A5F5)]),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth >= 600;

        return Column(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 18, vertical: isTablet ? 14 : 10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [m.topBarColor, m.topBarColor.withValues(alpha: 0.78)],
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(m.mascotEmoji, style: TextStyle(fontSize: isTablet ? 34 : 26)),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      'أَلْعَابُ حَرْفِ ($letterDisp)',
                      style: TextStyle(
                        fontSize: isTablet ? 26 : 20,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        fontFamily: 'NotoNaskhArabic',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        AudioService.instance.stop();
                        widget.onPrevious();
                      },
                      icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                      label: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'السابق',
                          maxLines: 1,
                          style: TextStyle(fontFamily: 'NotoNaskhArabic', fontWeight: FontWeight.w800),
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1E88E5),
                        foregroundColor: Colors.white,
                        elevation: 2,
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        AudioService.instance.stop();
                        widget.onNext();
                      },
                      icon: const Icon(Icons.arrow_back_rounded, size: 18),
                      label: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'إنهاء الدرس 🎉',
                          maxLines: 1,
                          style: TextStyle(fontFamily: 'NotoNaskhArabic', fontWeight: FontWeight.w800),
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: m.topBarColor,
                        foregroundColor: Colors.white,
                        elevation: 2,
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(isTablet ? 16 : 12),
                child: LayoutBuilder(
                  builder: (context, gridBox) {
                    final cols = gridBox.maxWidth >= 560 ? 3 : 2;
                    final rows = (cards.length / cols).ceil();
                    final spacing = gridBox.maxWidth >= 600 ? 14.0 : 10.0;
                    final cellW = (gridBox.maxWidth - (cols - 1) * spacing) / cols;
                    final cellH = ((gridBox.maxHeight - (rows - 1) * spacing) / rows)
                        .clamp(96.0, 210.0);
                    final ratio = (cellW / cellH).clamp(1.1, 2.5);

                    return GridView.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: cols,
                        crossAxisSpacing: spacing,
                        mainAxisSpacing: spacing,
                        childAspectRatio: ratio,
                      ),
                      itemCount: cards.length,
                      itemBuilder: (ctx, i) {
                  final (emoji, title, subtitle, type, grad) = cards[i];
                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.mediumImpact();
                      AudioService.instance.stop();
                      setState(() => _selectedGame = type);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: grad,
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: grad.first.withValues(alpha: 0.35),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: LayoutBuilder(
                        builder: (ctx, box) {
                          return FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.center,
                            child: SizedBox(
                              width: box.maxWidth,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(emoji, style: const TextStyle(fontSize: 34)),
                                  const SizedBox(height: 6),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      title,
                                      maxLines: 1,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                        fontFamily: 'NotoNaskhArabic',
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    subtitle,
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.white,
                                      fontFamily: 'NotoNaskhArabic',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
