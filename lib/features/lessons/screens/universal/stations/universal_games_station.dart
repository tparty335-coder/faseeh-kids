import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:faseeh_kids/core/utils/app_error_reporter.dart';
import 'package:faseeh_kids/features/lessons/data/letter_unit_manifest.dart';
import 'package:faseeh_kids/features/games/screens/universal/generic_word_fishing_game.dart';
import 'package:faseeh_kids/features/games/screens/universal/generic_beehive_game.dart';
import 'package:faseeh_kids/features/games/screens/universal/generic_circus_game.dart';
import 'package:faseeh_kids/features/games/screens/universal/generic_words_match_game.dart';
import 'package:faseeh_kids/features/games/screens/universal/generic_coloring_game.dart';
import 'package:faseeh_kids/services/audio_service.dart';
import 'package:faseeh_kids/core/theme/app_semantic_colors.dart';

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
            await AudioService.instance.playExclusive(
              'audio/games/games_intro.mp3',
              channel: AudioChannel.voice,
            );
          } catch (e, stack) {
            AppErrorReporter.reportNonFatal(e, stack, reason: 'universal_games_intro');
          }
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
      final (icon, title) = _gameMeta(_selectedGame!);
      return Column(
        children: [
          // شريط عنوان اللعبة المركّز فقط — زر «قائمة الألعاب» في مكانه القياسي الوحيد أسفل الشاشة (منطقة الإبهام)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            decoration: BoxDecoration(
              color: widget.manifest.topBarColor,
              border: Border(
                top: BorderSide(
                  color: Colors.white.withValues(alpha: 0.14),
                  width: 1,
                ),
              ),
            ),
            child: Semantics(
              header: true,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: Colors.white, size: 22),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontFamily: 'NotoNaskhArabic',
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(child: _buildSelectedGame(_selectedGame!)),
        ],
      );
    }
    return _buildMenu();
  }

  (IconData, String) _gameMeta(_GameType t) {
    final l = widget.manifest.letter == 'ه' ? 'هـ' : widget.manifest.letter;
    switch (t) {
      case _GameType.fishing:
        return (Icons.phishing_rounded, 'صيد الكلمات ($l)');
      case _GameType.beehive:
        return (Icons.hexagon_rounded, 'خلية النحل ($l)');
      case _GameType.circus:
        return (Icons.attractions_rounded, 'السيرك ($l)');
      case _GameType.words:
        return (Icons.edit_note_rounded, 'مطابقة الكلمات ($l)');
      case _GameType.coloring:
        return (Icons.palette_rounded, 'التلوين والمدود ($l)');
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
    // جميع الدرجات اللونية تحقق تباين WCAG AA (>= 4.5:1) مع النص الأبيض على كلا الطرفين
    final cards = [
      (Icons.phishing_rounded, 'لُعْبَةُ صَيْدِ الْكَلِمَاتِ', 'اصْطَدِ الْكَلِمَاتِ الَّتِي تَحْتَوِي حَرْفَ\u00A0($letterDisp)', _GameType.fishing, const [Color(0xFF006064), AppSemanticColors.cyanDeep]),
      (Icons.hexagon_rounded, 'خَلِيَّةُ النَّحْلِ', 'اخْتَرِ الْحَرَكَةَ الصَّحِيحَةَ لِحَرْفِ\u00A0($letterDisp)', _GameType.beehive, const [AppSemanticColors.amberDark, AppSemanticColors.amberDeep]),
      (Icons.attractions_rounded, 'السِّيرْكُ', 'اعْثُرْ عَلَى الصُّورَةِ الَّتِي بِهَا حَرْفُ\u00A0($letterDisp)', _GameType.circus, const [Color(0xFF991B1B), AppSemanticColors.rubyDark]),
      (Icons.edit_note_rounded, 'مُطَابَقَةُ الْكَلِمَاتِ', 'طَابِقِ الصُّورَةَ مَعَ الْكَلِمَةِ الصَّحِيحَةِ', _GameType.words, const [Color(0xFF5B21B6), Color(0xFF7E22CE)]),
      (Icons.palette_rounded, 'التَّلْوِينُ وَالْمُدُودُ', 'لَوِّنِ الْكَلِمَاتِ الَّتِي بِهَا مَدٌّ', _GameType.coloring, const [Color(0xFF1E40AF), Color(0xFF1D4ED8)]),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth >= 600;
        final isShort = constraints.maxHeight < 300;
        final isCompactPhone = !isTablet && constraints.maxHeight < 460;

        return Column(
          children: [
            if (!isShort)
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: isTablet ? 14 : (isCompactPhone ? 6 : 10),
                ),
                decoration: BoxDecoration(
                  color: m.topBarColor,
                  border: Border(
                    top: BorderSide(
                      color: Colors.white.withValues(alpha: 0.14),
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(m.mascotEmoji, style: TextStyle(fontSize: isTablet ? 32 : 22)),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'أَلْعَابُ حَرْفِ\u00A0($letterDisp)',
                        style: TextStyle(
                          fontSize: isTablet ? 25 : (isCompactPhone ? 17 : 20),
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
              padding: EdgeInsets.symmetric(
                horizontal: isShort ? 12 : 16,
                vertical: isShort ? 6 : (isCompactPhone ? 6 : 10),
              ),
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
                      // arrow_back_rounded ينعكس تلقائياً في RTL ليشير يميناً (→ السابق)
                      icon: const Icon(Icons.arrow_back_rounded, size: 19),
                      label: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'السابق',
                          maxLines: 1,
                          style: TextStyle(fontFamily: 'NotoNaskhArabic', fontWeight: FontWeight.w800),
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppSemanticColors.blueDeep,
                        foregroundColor: Colors.white,
                        elevation: 2,
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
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
                      icon: const Icon(Icons.check_circle_rounded, size: 19),
                      label: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'إنهاء الدرس',
                          maxLines: 1,
                          style: TextStyle(fontFamily: 'NotoNaskhArabic', fontWeight: FontWeight.w800),
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: m.topBarColor,
                        foregroundColor: Colors.white,
                        elevation: 2,
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 20 : 10,
                  vertical: isShort ? 4 : (isTablet ? 16 : 6),
                ),
                child: LayoutBuilder(
                  builder: (context, gridBox) {
                    final cols = gridBox.maxWidth >= 560 ? 3 : 2;
                    final spacing = isShort ? 8.0 : (gridBox.maxWidth >= 600 ? 18.0 : 8.0);
                    final maxCardW = isTablet ? 340.0 : double.infinity;
                    final cardW = ((gridBox.maxWidth - (cols - 1) * spacing) / cols)
                        .clamp(120.0, maxCardW);
                    final rows = (cards.length / cols).ceil();
                    final idealH = isShort
                        ? 86.0
                        : (isTablet ? 210.0 : (isCompactPhone ? 116.0 : 148.0));
                    final maxFitH = ((gridBox.maxHeight - (rows - 1) * spacing) / rows)
                        .clamp(68.0, 220.0);
                    final cardH = idealH < maxFitH ? idealH : maxFitH;
                    final useRowCard = cardH < 96;

                    return Center(
                      child: SingleChildScrollView(
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          runAlignment: WrapAlignment.center,
                          spacing: spacing,
                          runSpacing: spacing,
                          children: List.generate(cards.length, (i) {
                            final (icon, title, subtitle, type, grad) = cards[i];
                            return Semantics(
                              button: true,
                              excludeSemantics: true,
                              label: '$title. $subtitle',
                              child: Material(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(useRowCard ? 16 : 22),
                                child: Ink(
                                  width: cardW,
                                  height: cardH,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: grad,
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    borderRadius: BorderRadius.circular(useRowCard ? 16 : 22),
                                    boxShadow: [
                                      BoxShadow(
                                        color: grad.first.withValues(alpha: 0.32),
                                        blurRadius: useRowCard ? 6 : 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(useRowCard ? 16 : 22),
                                    onTap: () {
                                      HapticFeedback.mediumImpact();
                                      _introTimer?.cancel();
                                      _menuToken++;
                                      AudioService.instance.stop();
                                      setState(() => _selectedGame = type);
                                    },
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: useRowCard ? 10 : (isTablet ? 16 : 8),
                                        vertical: useRowCard ? 6 : (isTablet ? 16 : 7),
                                      ),
                                      child: useRowCard
                                          ? Row(
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets.all(8),
                                                  decoration: BoxDecoration(
                                                    color: Colors.white.withValues(alpha: 0.20),
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: Icon(icon, color: Colors.white, size: 22),
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Column(
                                                    mainAxisSize: MainAxisSize.min,
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        title,
                                                        maxLines: 1,
                                                        overflow: TextOverflow.ellipsis,
                                                        style: const TextStyle(
                                                          fontSize: 13.5,
                                                          fontWeight: FontWeight.w900,
                                                          color: Colors.white,
                                                          fontFamily: 'NotoNaskhArabic',
                                                        ),
                                                      ),
                                                      Text(
                                                        subtitle,
                                                        maxLines: 1,
                                                        overflow: TextOverflow.ellipsis,
                                                        style: TextStyle(
                                                          fontSize: 10.5,
                                                          color: Colors.white.withValues(alpha: 0.94),
                                                          fontFamily: 'NotoNaskhArabic',
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            )
                                          : FittedBox(
                                              fit: BoxFit.scaleDown,
                                              alignment: Alignment.center,
                                              child: SizedBox(
                                                width: (cardW - (isTablet ? 32 : 16)).clamp(80.0, 320.0),
                                                child: Column(
                                                  mainAxisSize: MainAxisSize.min,
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    Container(
                                                      padding: EdgeInsets.all(
                                                        isTablet ? 14 : (cardH < 120 ? 7 : 9),
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: Colors.white.withValues(alpha: 0.20),
                                                        shape: BoxShape.circle,
                                                      ),
                                                      child: Icon(
                                                        icon,
                                                        color: Colors.white,
                                                        size: isTablet ? 34 : (cardH < 120 ? 22 : 26),
                                                      ),
                                                    ),
                                                    SizedBox(height: isTablet ? 12 : (cardH < 120 ? 4 : 7)),
                                                    FittedBox(
                                                      fit: BoxFit.scaleDown,
                                                      child: Text(
                                                        title,
                                                        maxLines: 1,
                                                        textAlign: TextAlign.center,
                                                        style: TextStyle(
                                                          fontSize: isTablet ? 19 : (cardH < 120 ? 13.5 : 15),
                                                          fontWeight: FontWeight.w900,
                                                          color: Colors.white,
                                                          fontFamily: 'NotoNaskhArabic',
                                                        ),
                                                      ),
                                                    ),
                                                    SizedBox(height: cardH < 120 ? 2 : 5),
                                                    Text(
                                                      subtitle,
                                                      textAlign: TextAlign.center,
                                                      maxLines: 2,
                                                      overflow: TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        fontSize: isTablet ? 14 : (cardH < 120 ? 10.5 : 11.5),
                                                        height: 1.25,
                                                        fontWeight: FontWeight.w600,
                                                        color: Colors.white.withValues(alpha: 0.96),
                                                        fontFamily: 'NotoNaskhArabic',
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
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
