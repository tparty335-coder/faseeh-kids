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

/// لعبة صيد الكلمات الموحّدة — تُغذَّى بالكامل من LetterUnitManifest
class GenericWordFishingGame extends StatefulWidget {
  final LetterUnitManifest manifest;
  final VoidCallback? onExit;

  const GenericWordFishingGame({
    super.key,
    required this.manifest,
    this.onExit,
  });

  @override
  State<GenericWordFishingGame> createState() => _GenericWordFishingGameState();
}

class _GenericWordFishingGameState extends State<GenericWordFishingGame> {
  late ConfettiController _confetti;
  int _round = 0;
  int _score = 0;
  int _token = 0;
  int? _tappedZoneIndex;
  bool _roundDone = false;
  bool _gameOver = false;
  int _wrongAttempts = 0;
  bool _showCorrectAnswer = false;
  final Set<Timer> _timers = <Timer>{};

  List<FishingRound> get _rounds => widget.manifest.games.fishing;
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
      if (mounted && t == _token && _rounds.isNotEmpty) {
        _startRound(isFirstRound: true);
      }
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
    AudioChannel channel = AudioChannel.voice,
    bool interruptCurrent = true,
  }) async {
    if (!mounted || _gameOver || path.isEmpty) return;
    try {
      await AudioService.instance.playAssetAndWait(
        path,
        channel: channel,
        interruptCurrent: interruptCurrent,
      );
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'fishing_say');
    }
  }

  Future<void> _startRound({bool isFirstRound = false}) async {
    if (!mounted || _gameOver) return;
    ++_token;
    final intro = isFirstRound ? _games.fishingIntroAudio : null;
    final prompt = _games.fishingPromptAudio;
    final clips = <AudioClipSpec>[
      if (intro != null && intro.isNotEmpty) AudioClipSpec(intro),
      if (prompt != null && prompt.isNotEmpty) AudioClipSpec(prompt),
    ];
    if (clips.isEmpty) return;
    try {
      await AudioService.instance.playSequenceAndWait(clips);
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'fishing_start_round');
    }
  }

  List<String> _distractorWords() {
    const pool = ['أَسَد', 'قَلَم', 'كِتَاب', 'فِيل', 'وَلَد', 'بَاب', 'عِنَب', 'مَوْز'];
    final ch = widget.manifest.letter.replaceAll('ـ', '').trim();
    final filtered = pool.where((w) => !w.contains(ch)).toList();
    return filtered.length >= 2 ? filtered : pool;
  }

  List<GameZoneChoice> _effectiveZones(FishingRound rd) {
    if (rd.zones != null && rd.zones!.isNotEmpty) return rd.zones!;
    // مواضع الأسماك الثلاث وترتيب الإجابة الصحيحة في قالب الأسطوانة الأصلي (800×490)
    const correctByRound = [0, 2, 1, 2];
    final corr = correctByRound[_round % 4];
    final distractors = _distractorWords();
    return [
      GameZoneChoice(
        label: corr == 0 ? rd.word : distractors[(_round * 2) % distractors.length],
        isCorrect: corr == 0,
        px: 120,
        py: 425,
        w: 215,
        h: 90,
      ),
      GameZoneChoice(
        label: corr == 1 ? rd.word : distractors[(_round * 2 + 1) % distractors.length],
        isCorrect: corr == 1,
        px: 382,
        py: 382,
        w: 220,
        h: 90,
      ),
      GameZoneChoice(
        label: corr == 2 ? rd.word : distractors[(_round * 2 + 2) % distractors.length],
        isCorrect: corr == 2,
        px: 625,
        py: 425,
        w: 215,
        h: 90,
      ),
    ];
  }

  Future<void> _onZoneTap(int idx) async {
    if (_roundDone || _showCorrectAnswer || _rounds.isEmpty) return;
    HapticFeedback.lightImpact();

    final t = ++_token;
    final rd = _rounds[_round];
    final zones = _effectiveZones(rd);
    final zone = zones[idx];

    if (zone.isCorrect) {
      setState(() {
        _tappedZoneIndex = idx;
        _roundDone = true;
        _score++;
      });
      _confetti.play();

      final clips = <AudioClipSpec>[
        if (rd.correctPraiseAudio != null && rd.correctPraiseAudio!.isNotEmpty)
          AudioClipSpec(rd.correctPraiseAudio!),
        if (rd.audioPath.isNotEmpty) AudioClipSpec(rd.audioPath),
        const AudioClipSpec(
          'audio/games/fishing/fish.mp3',
          channel: AudioChannel.sfx,
        ),
        if (rd.roundEndPraiseAudio != null && rd.roundEndPraiseAudio!.isNotEmpty)
          AudioClipSpec(rd.roundEndPraiseAudio!),
      ];
      try {
        await AudioService.instance.playSequenceAndWait(clips);
      } catch (e, stack) {
        AppErrorReporter.reportNonFatal(e, stack, reason: 'fishing_correct_seq');
      }
      if (!mounted || t != _token) return;
      await _waitMs(280);
      if (!mounted || t != _token) return;
      _advanceRound();
    } else {
      setState(() {
        _tappedZoneIndex = idx;
        _wrongAttempts++;
      });
      final wrongAudio = _games.fishingWrongAudio ?? 'audio/feedback/try_again.mp3';
      await _say(wrongAudio);
      if (!mounted || t != _token) return;

      if (_wrongAttempts >= 2) {
        setState(() => _showCorrectAnswer = true);
        await _say(rd.audioPath);
        if (!mounted || t != _token) return;
        await _waitMs(450);
        if (!mounted || t != _token) return;
        _advanceRound();
      } else {
        setState(() => _tappedZoneIndex = null);
      }
    }
  }

  void _advanceRound() {
    final t = ++_token;
    AudioService.instance.stop();
    if (_round + 1 >= _rounds.length) {
      setState(() => _gameOver = true);
      if (_score >= _rounds.length / 2) _confetti.play();
      final fin = _games.praiseFinishAudio ?? 'audio/feedback/correct.mp3';
      try {
        AudioService.instance.playExclusive(fin, channel: AudioChannel.voice);
      } catch (e, stack) {
        AppErrorReporter.reportNonFatal(e, stack, reason: 'fishing_game_over');
      }
    } else {
      setState(() {
        _round++;
        _tappedZoneIndex = null;
        _roundDone = false;
        _wrongAttempts = 0;
        _showCorrectAnswer = false;
      });
      _waitMs(300).then((_) {
        if (mounted && t == _token) _startRound();
      });
    }
  }

  void _prevRound() {
    if (_round <= 0) return;
    final t = ++_token;
    AudioService.instance.stop();
    setState(() {
      _round--;
      _tappedZoneIndex = null;
      _roundDone = false;
      _wrongAttempts = 0;
      _showCorrectAnswer = false;
    });
    _waitMs(300).then((_) {
      if (mounted && t == _token) _startRound();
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
            final sx = layout.scaleX, sy = layout.scaleY;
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
                    final zw = z.w * sx, zh = z.h * sy;
                    final left = layout.x(z.px) - zw / 2;
                    final top = layout.y(z.py) - zh / 2;

                    Color fill = Colors.transparent;
                    Color ring = Colors.transparent;
                    bool? isBadgeCorrect;
                    if (_showCorrectAnswer && z.isCorrect) {
                      fill = Colors.green.withValues(alpha: 0.22);
                      ring = AppSemanticColors.emeraldBright;
                      isBadgeCorrect = true;
                    } else if (_tappedZoneIndex == i) {
                      fill = (z.isCorrect ? Colors.green : Colors.red).withValues(alpha: 0.24);
                      ring = z.isCorrect ? AppSemanticColors.emeraldBright : AppSemanticColors.redSolid;
                      isBadgeCorrect = z.isCorrect;
                    }

                    return Positioned(
                      left: left,
                      top: top,
                      width: zw,
                      height: zh,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _onZoneTap(i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          decoration: BoxDecoration(
                            color: fill,
                            borderRadius: BorderRadius.circular(zh / 2),
                            border: Border.all(
                              color: ring,
                              width: ring == Colors.transparent ? 0 : 3.5,
                            ),
                          ),
                          // وضع الشارة في الزاوية حتى تظل الكلمة العربية واضحة تماماً دون حجب
                          child: isBadgeCorrect != null
                              ? Align(
                                  alignment: Alignment.topRight,
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 4, right: 8),
                                    child: GameResultBadge(
                                      isCorrect: isBadgeCorrect,
                                      size: (zh * 0.30).clamp(22.0, 32.0),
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
                    gameIcon: Icons.phishing_rounded,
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
      onPrevious: _round > 0 ? _prevRound : null,
      onNext: _advanceRound,
      onReplayAudio: () => _startRound(),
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
          const Text('🏆', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 12),
          Text(
            'أحسنت في صيد كلمات (${widget.manifest.letter})!',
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
                    _tappedZoneIndex = null;
                    _wrongAttempts = 0;
                    _showCorrectAnswer = false;
                  });
                  _startRound(isFirstRound: true);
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
