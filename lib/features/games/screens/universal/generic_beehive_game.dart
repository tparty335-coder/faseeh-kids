import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:confetti/confetti.dart';
import 'package:faseeh_kids/core/utils/app_error_reporter.dart';
import 'package:faseeh_kids/features/lessons/data/letter_unit_manifest.dart';
import 'package:faseeh_kids/features/games/widgets/game_scene_helpers.dart';
import 'package:faseeh_kids/features/games/widgets/universal_game_bottom_bar.dart';
import 'package:faseeh_kids/services/audio_service.dart';
import 'package:faseeh_kids/core/theme/app_semantic_colors.dart';

/// لعبة خلية النحل الموحّدة — تُغذَّى بالكامل من LetterUnitManifest
class GenericBeehiveGame extends StatefulWidget {
  final LetterUnitManifest manifest;
  final VoidCallback? onExit;

  const GenericBeehiveGame({
    super.key,
    required this.manifest,
    this.onExit,
  });

  @override
  State<GenericBeehiveGame> createState() => _GenericBeehiveGameState();
}

class _GenericBeehiveGameState extends State<GenericBeehiveGame> {
  late ConfettiController _confetti;
  int _round = 0;
  int _score = 0;
  int _wrongAttempts = 0;
  int _token = 0;
  int? _tapped;
  bool _roundDone = false;
  bool _gameOver = false;
  bool _showCorrectAnswer = false;
  final Set<Timer> _timers = <Timer>{};

  List<BeehiveRound> get _rounds => widget.manifest.games.beehive;
  GamesSpec get _games => widget.manifest.games;

  Future<void> _waitMs(int ms) {
    final c = Completer<void>();
    late final Timer timer;
    timer = Timer(Duration(milliseconds: ms), () {
      _timers.remove(timer);
      if (!c.isCompleted) c.complete();
    });
    _timers.add(timer);
    return c.future;
  }

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 3));
    final t = _token;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _waitMs(350).then((_) {
        if (mounted && t == _token && _rounds.isNotEmpty) _playInstruction();
      });
    });
  }

  @override
  void dispose() {
    _token++;
    for (final timer in _timers) {
      timer.cancel();
    }
    _timers.clear();
    AudioService.instance.stop();
    _confetti.dispose();
    super.dispose();
  }

  Future<void> _say(
    String path, {
    bool interruptCurrent = true,
    AudioChannel channel = AudioChannel.voice,
  }) async {
    if (!mounted || _gameOver || path.isEmpty) return;
    try {
      await AudioService.instance.playAssetAndWait(
        path,
        channel: channel,
        interruptCurrent: interruptCurrent,
      );
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'beehive_say');
    }
  }

  Future<void> _playInstruction() async {
    if (!mounted || _gameOver || _rounds.isEmpty) return;
    ++_token;
    final prompt = _games.beehivePromptAudio ?? 'audio/games/beehive/5_khalea2.mp3';
    try {
      await AudioService.instance.playSequenceAndWait([
        AudioClipSpec(prompt),
        AudioClipSpec(_rounds[_round].audioPath),
      ]);
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'beehive_instruction');
    }
  }

  Future<void> _playCurrentWordOnly() async {
    if (!mounted || _gameOver || _rounds.isEmpty) return;
    ++_token;
    await _say(_rounds[_round].audioPath);
  }

  int _detectCorrectCellIndex(String word, String letter) {
    final base = letter.replaceAll('ـ', '').trim();
    final target = base.isEmpty ? letter : base[0];
    for (int i = 0; i < word.length; i++) {
      if (word[i] == target) {
        for (int j = i + 1; j < word.length && j <= i + 2; j++) {
          final code = word.codeUnitAt(j);
          if (code == 0x064F) return 0; // ضمة ُ
          if (code == 0x064E) return 1; // فتحة َ
          if (code == 0x0650) return 2; // كسرة ِ
          if (code == 0x0652) return 3; // سكون ْ
        }
      }
    }
    const order = [1, 2, 0, 3];
    return order[_round % 4];
  }

  List<GameZoneChoice> _effectiveCells(BeehiveRound rd) {
    if (rd.cells != null && rd.cells!.isNotEmpty) return rd.cells!;
    final ch = widget.manifest.letter.replaceAll('ـ', '').trim();
    final corr = _detectCorrectCellIndex(rd.word, ch);
    return [
      GameZoneChoice(label: '$chُ', isCorrect: corr == 0, px: 692, py: 181),
      GameZoneChoice(label: '$chَ', isCorrect: corr == 1, px: 546, py: 269),
      GameZoneChoice(label: '$chِ', isCorrect: corr == 2, px: 739, py: 255),
      GameZoneChoice(label: '$chْ', isCorrect: corr == 3, px: 595, py: 350),
    ];
  }

  Future<void> _onCellTap(int idx) async {
    if (_roundDone || _showCorrectAnswer || _rounds.isEmpty) return;
    HapticFeedback.lightImpact();
    final t = ++_token;
    final rd = _rounds[_round];
    final cells = _effectiveCells(rd);
    final cell = cells[idx];

    if (cell.isCorrect) {
      setState(() {
        _tapped = idx;
        _roundDone = true;
        _score++;
      });
      _confetti.play();
      final praise = rd.praiseAudio ?? 'audio/common/encourage_1.mp3';
      try {
        await AudioService.instance.playSequenceAndWait([
          AudioClipSpec(praise),
          AudioClipSpec(rd.audioPath),
        ]);
      } catch (e, stack) {
        AppErrorReporter.reportNonFatal(e, stack, reason: 'beehive_correct_seq');
      }
      if (!mounted || t != _token) return;
      await _waitMs(350);
      if (!mounted || t != _token) return;
      _advance();
    } else {
      setState(() {
        _tapped = idx;
        _wrongAttempts++;
      });
      final wrong = _games.beehiveWrongAudio ?? 'audio/feedback/try_again.mp3';
      await _say(wrong);
      if (!mounted || t != _token) return;

      if (_wrongAttempts >= 2) {
        setState(() => _showCorrectAnswer = true);
        try {
          await AudioService.instance.playSequenceAndWait([
            const AudioClipSpec('audio/feedback/smart.mp3'),
            AudioClipSpec(rd.audioPath),
          ]);
        } catch (e, stack) {
          AppErrorReporter.reportNonFatal(e, stack, reason: 'beehive_reveal_seq');
        }
        if (!mounted || t != _token) return;
        await _waitMs(450);
        if (!mounted || t != _token) return;
        _advance();
      } else {
        setState(() => _tapped = null);
      }
    }
  }

  void _advance() {
    final t = ++_token;
    AudioService.instance.stop();
    if (_round + 1 >= _rounds.length) {
      setState(() => _gameOver = true);
      if (_score >= _rounds.length / 2) _confetti.play();
      final fin = _games.praiseFinishAudio ?? 'audio/feedback/correct.mp3';
      try {
        AudioService.instance.playExclusive(fin, channel: AudioChannel.voice);
      } catch (e, stack) {
        AppErrorReporter.reportNonFatal(e, stack, reason: 'beehive_game_over');
      }
    } else {
      setState(() {
        _round++;
        _tapped = null;
        _roundDone = false;
        _wrongAttempts = 0;
        _showCorrectAnswer = false;
      });
      _waitMs(300).then((_) {
        if (mounted && t == _token) _playCurrentWordOnly();
      });
    }
  }

  void _prev() {
    if (_round <= 0) return;
    final t = ++_token;
    AudioService.instance.stop();
    setState(() {
      _round--;
      _tapped = null;
      _roundDone = false;
      _wrongAttempts = 0;
      _showCorrectAnswer = false;
    });
    _waitMs(300).then((_) {
      if (mounted && t == _token) _playCurrentWordOnly();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_rounds.isEmpty) {
      return const Center(child: Text('لا توجد جولات متاحة', style: TextStyle(fontFamily: 'NotoNaskhArabic')));
    }
    if (_gameOver) return _buildGameOver();
    return Column(
      children: [
        Expanded(child: _buildScene()),
        _buildBottomBar(),
      ],
    );
  }

  Widget _buildScene() {
    final rd = _rounds[_round];
    final cells = _effectiveCells(rd);
    return Stack(
      children: [
        LayoutBuilder(
          builder: (ctx, c) {
            final layout = TrimmedSceneLayout.compute(
              containerW: c.maxWidth,
              containerH: c.maxHeight,
              imgW: rd.imgW,
              imgH: rd.imgH,
              sourceTrim: rd.sourceTrim,
            );
            final sx = layout.scaleX, sy = layout.scaleY;
            final ref = rd.imgW / 800.0;
            final isTablet = c.maxWidth >= 600;

            return Stack(
              children: [
                layout.buildClippedImage(
                  imagePath: rd.imagePath,
                  imgW: rd.imgW,
                  imgH: rd.imgH,
                  borderRadius: isTablet ? 14 : 0,
                  overlays: [
                    Positioned(
                      left: layout.x(rd.speakerPx) - 32 * sx * ref,
                      top: layout.y(rd.speakerPy) - 32 * sy * ref,
                      width: 64 * sx * ref,
                      height: 64 * sy * ref,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _playCurrentWordOnly,
                        child: const SizedBox.expand(),
                      ),
                    ),
                    ...List.generate(cells.length, (i) {
                      final cell = cells[i];
                      final r = 42.0 * sx * ref;
                      final cx = layout.x(cell.px);
                      final cy = layout.y(cell.py);

                      Color fill = Colors.transparent;
                      Color ring = Colors.transparent;
                      bool? isBadgeCorrect;
                      if (_showCorrectAnswer && cell.isCorrect) {
                        fill = Colors.green.withValues(alpha: 0.22);
                        ring = AppSemanticColors.emeraldBright;
                        isBadgeCorrect = true;
                      } else if (_tapped == i) {
                        fill = (cell.isCorrect ? Colors.green : Colors.red).withValues(alpha: 0.24);
                        ring = cell.isCorrect ? AppSemanticColors.emeraldBright : AppSemanticColors.redSolid;
                        isBadgeCorrect = cell.isCorrect;
                      }

                      return Positioned(
                        left: cx - r,
                        top: cy - r,
                        width: r * 2,
                        height: r * 2,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _onCellTap(i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: fill,
                              border: Border.all(
                                color: ring,
                                width: ring == Colors.transparent ? 0 : 3.5,
                              ),
                            ),
                            child: isBadgeCorrect != null
                                ? Align(
                                    alignment: Alignment.topRight,
                                    child: GameResultBadge(
                                      isCorrect: isBadgeCorrect,
                                      size: (r * 0.52).clamp(20.0, 28.0),
                                    ),
                                  )
                                : null,
                          ),
                        ),
                      );
                    }),
                  ],
                ),
                Positioned(
                  top: gameScoreBadgeTop(layout.offsetY),
                  left: 0,
                  right: 0,
                  child: GameRoundScoreBadge(
                    gameIcon: Icons.hexagon_rounded,
                    roundIndex: _round,
                    totalRounds: _rounds.length,
                    score: _score,
                  ),
                ),
              ],
            );
          },
        ),
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confetti,
            blastDirectionality: BlastDirectionality.explosive,
            numberOfParticles: 28,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return UniversalGameBottomBar(
      onPrevious: _round > 0 ? _prev : null,
      onNext: _advance,
      onReplayAudio: _playCurrentWordOnly,
      onGamesMenu: widget.onExit,
      accentColor: widget.manifest.topBarColor,
      isLastRound: _round + 1 >= _rounds.length,
    );
  }

  Widget _buildGameOver() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🍯', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 12),
          Text(
            'أحسنت في خلية (${widget.manifest.letter})!',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, fontFamily: 'NotoNaskhArabic'),
          ),
          const SizedBox(height: 8),
          Text('النتيجة: $_score / ${_rounds.length}', style: const TextStyle(fontSize: 18, fontFamily: 'NotoNaskhArabic')),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            children: [
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _round = 0;
                    _score = 0;
                    _gameOver = false;
                    _roundDone = false;
                    _tapped = null;
                    _wrongAttempts = 0;
                    _showCorrectAnswer = false;
                  });
                  _playInstruction();
                },
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('العب مجدداً', style: TextStyle(fontFamily: 'NotoNaskhArabic')),
              ),
              if (widget.onExit != null)
                OutlinedButton.icon(
                  onPressed: widget.onExit,
                  icon: const Icon(Icons.grid_view_rounded, size: 18),
                  label: const Text('قائمة الألعاب', style: TextStyle(fontFamily: 'NotoNaskhArabic')),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
