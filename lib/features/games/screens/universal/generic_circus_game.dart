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

/// لعبة السيرك الموحّدة — تُغذَّى بالكامل من LetterUnitManifest
class GenericCircusGame extends StatefulWidget {
  final LetterUnitManifest manifest;
  final VoidCallback? onExit;

  const GenericCircusGame({
    super.key,
    required this.manifest,
    this.onExit,
  });

  @override
  State<GenericCircusGame> createState() => _GenericCircusGameState();
}

class _GenericCircusGameState extends State<GenericCircusGame> {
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

  List<CircusRound> get _rounds => widget.manifest.games.circus;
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
      AppErrorReporter.reportNonFatal(e, stack, reason: 'circus_say');
    }
  }

  Future<void> _playInstruction() async {
    if (!mounted || _gameOver) return;
    ++_token;
    final prompt = _games.circusPromptAudio;
    if (prompt != null && prompt.isNotEmpty) {
      await _say(prompt);
    }
  }

  List<String> _distractorLabels() {
    const pool = ['أَسَد', 'فِيل', 'قَلَم', 'كِتَاب', 'وَرْدَة', 'سَمَكَة'];
    final ch = widget.manifest.letter.replaceAll('ـ', '').trim();
    final filtered = pool.where((w) => !w.contains(ch)).toList();
    return filtered.length >= 2 ? filtered : pool;
  }

  List<GameZoneChoice> _effectiveZones(CircusRound rd) {
    if (rd.zones != null && rd.zones!.isNotEmpty) return rd.zones!;
    const correctByRound = [2, 1, 2];
    final corr = correctByRound[_round % 3];
    final d = _distractorLabels();
    return [
      GameZoneChoice(
        label: corr == 0 ? rd.word : d[(_round * 2) % d.length],
        isCorrect: corr == 0,
        px: 137,
        py: 98,
        wordAudio: corr == 0 ? rd.audioPath : null,
      ),
      GameZoneChoice(
        label: corr == 1 ? rd.word : d[(_round * 2 + 1) % d.length],
        isCorrect: corr == 1,
        px: 272,
        py: 240,
        wordAudio: corr == 1 ? rd.audioPath : null,
      ),
      GameZoneChoice(
        label: corr == 2 ? rd.word : d[(_round * 2 + 2) % d.length],
        isCorrect: corr == 2,
        px: 135,
        py: 373,
        wordAudio: corr == 2 ? rd.audioPath : null,
      ),
    ];
  }

  Future<void> _onTap(int idx) async {
    if (_roundDone || _showCorrectAnswer || _rounds.isEmpty) return;
    HapticFeedback.lightImpact();
    final t = ++_token;
    final rd = _rounds[_round];
    final zones = _effectiveZones(rd);
    final zone = zones[idx];

    if (zone.isCorrect) {
      setState(() {
        _tapped = idx;
        _roundDone = true;
        _score++;
      });
      _confetti.play();
      final praise = rd.praiseAudio ?? 'audio/common/encourage_1.mp3';
      final wordAudio = zone.wordAudio ?? rd.audioPath;
      try {
        await AudioService.instance.playSequenceAndWait([
          AudioClipSpec(praise),
          if (wordAudio.isNotEmpty) AudioClipSpec(wordAudio),
        ]);
      } catch (e, stack) {
        AppErrorReporter.reportNonFatal(e, stack, reason: 'circus_correct_seq');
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
      final wrong = _games.circusWrongAudio ?? 'audio/feedback/try_again.mp3';
      await _say(wrong);
      if (!mounted || t != _token) return;

      if (_wrongAttempts >= 2) {
        setState(() => _showCorrectAnswer = true);
        final correctZone = zones.firstWhere((z) => z.isCorrect, orElse: () => zones.first);
        final wordAudio = correctZone.wordAudio ?? rd.audioPath;
        if (wordAudio.isNotEmpty) {
          await _say(wordAudio);
          if (!mounted || t != _token) return;
        }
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
        AppErrorReporter.reportNonFatal(e, stack, reason: 'circus_game_over');
      }
    } else {
      setState(() {
        _round++;
        _tapped = null;
        _roundDone = false;
        _wrongAttempts = 0;
        _showCorrectAnswer = false;
      });
      _waitMs(350).then((_) {
        if (mounted && t == _token) _playInstruction();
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
    _waitMs(350).then((_) {
      if (mounted && t == _token) _playInstruction();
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
    final zones = _effectiveZones(rd);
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
            final sx = layout.scaleX;
            final isTablet = c.maxWidth >= 600;

            return Stack(
              children: [
                layout.buildClippedImage(
                  imagePath: rd.imagePath,
                  imgW: rd.imgW,
                  imgH: rd.imgH,
                  borderRadius: isTablet ? 14 : 0,
                  overlays: List.generate(zones.length, (i) {
                    final z = zones[i];
                    final cx = layout.x(z.px);
                    final cy = layout.y(z.py);
                    final r = 72.0 * sx * (rd.imgW / 800.0);

                    Color fill = Colors.transparent;
                    Color ring = Colors.transparent;
                    bool? isBadgeCorrect;
                    if (_showCorrectAnswer && z.isCorrect) {
                      fill = Colors.green.withValues(alpha: 0.22);
                      ring = AppSemanticColors.emeraldBright;
                      isBadgeCorrect = true;
                    } else if (_tapped == i) {
                      fill = (z.isCorrect ? Colors.green : Colors.red).withValues(alpha: 0.24);
                      ring = z.isCorrect ? AppSemanticColors.emeraldBright : AppSemanticColors.redSolid;
                      isBadgeCorrect = z.isCorrect;
                    }

                    return Positioned(
                      left: cx - r,
                      top: cy - r,
                      width: r * 2,
                      height: r * 2,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _onTap(i),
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
                                  child: Padding(
                                    padding: const EdgeInsets.all(6),
                                    child: GameResultBadge(
                                      isCorrect: isBadgeCorrect,
                                      size: (r * 0.34).clamp(24.0, 34.0),
                                    ),
                                  ),
                                )
                              : null,
                        ),
                      ),
                    );
                  }),
                ),
                Positioned(
                  top: gameScoreBadgeTop(layout.offsetY),
                  left: 0,
                  right: 0,
                  child: GameRoundScoreBadge(
                    gameIcon: Icons.attractions_rounded,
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
      onReplayAudio: _playInstruction,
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
          const Text('🎪', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 12),
          Text(
            'رائع في سيرك (${widget.manifest.letter})!',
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
