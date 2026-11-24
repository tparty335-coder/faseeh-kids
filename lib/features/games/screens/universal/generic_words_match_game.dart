import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:confetti/confetti.dart';
import 'package:faseeh_kids/features/lessons/data/letter_unit_manifest.dart';
import 'package:faseeh_kids/features/games/widgets/universal_game_bottom_bar.dart';
import 'package:faseeh_kids/services/audio_service.dart';

/// لعبة مطابقة الكلمات الموحّدة — تُغذَّى بالكامل من LetterUnitManifest
class GenericWordsMatchGame extends StatefulWidget {
  final LetterUnitManifest manifest;
  final VoidCallback? onExit;

  const GenericWordsMatchGame({
    super.key,
    required this.manifest,
    this.onExit,
  });

  @override
  State<GenericWordsMatchGame> createState() => _GenericWordsMatchGameState();
}

class _GenericWordsMatchGameState extends State<GenericWordsMatchGame> {
  late ConfettiController _confetti;
  int _round = 0;
  int _score = 0;
  int _token = 0;
  bool _gameOver = false;
  bool _roundDone = false;
  bool _showCorrectAnswer = false;
  int _wrongAttempts = 0;
  String? _droppedWord;
  int? _shakingCard;
  bool _isDraggingOver = false;
  final Set<Timer> _timers = <Timer>{};

  List<WordsMatchPair> get _rounds => widget.manifest.games.wordsMatch;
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

  Future<void> _say(String path, {int maxMs = 4500}) async {
    if (!mounted || _gameOver) return;
    try {
      await AudioService.instance.stop();
      if (!mounted || _gameOver) return;
      await AudioService.instance.playAsset(path, channel: AudioChannel.voice);
      if (!mounted || _gameOver) return;
      final done = AudioService.instance.onPlayerComplete(AudioChannel.voice);
      if (done != null) {
        final c = Completer<void>();
        late final Timer timer;
        StreamSubscription<void>? sub;
        timer = Timer(Duration(milliseconds: maxMs), () {
          _timers.remove(timer);
          if (!c.isCompleted) c.complete();
        });
        _timers.add(timer);
        sub = done.listen((_) {
          _timers.remove(timer);
          timer.cancel();
          if (!c.isCompleted) c.complete();
        });
        await c.future;
        await sub.cancel();
      } else {
        await _waitMs(maxMs);
      }
    } catch (_) {}
  }

  Future<void> _playInstruction() async {
    if (!mounted || _gameOver) return;
    ++_token;
    final prompt = _games.wordsMatchPromptAudio ?? 'audio/instructions/words_drag_instruction.mp3';
    await _say(prompt, maxMs: 5600);
  }

  List<String> _distractorWords() {
    const pool = ['أَسَد', 'قَلَم', 'كِتَاب', 'فِيل', 'وَلَد', 'بَاب', 'عِنَب', 'مَوْز'];
    final ch = widget.manifest.letter.replaceAll('ـ', '').trim();
    final filtered = pool.where((w) => !w.contains(ch)).toList();
    return filtered.length >= 2 ? filtered : pool;
  }

  List<GameZoneChoice> _effectiveCards(WordsMatchPair rd) {
    if (rd.cards != null && rd.cards!.isNotEmpty) return rd.cards!;
    const correctByRound = [1, 0, 2, 0];
    final corr = correctByRound[_round % 4];
    final d = _distractorWords();
    return [
      GameZoneChoice(
        label: corr == 0 ? rd.word : d[(_round * 2) % d.length],
        isCorrect: corr == 0,
        colorValue: 0xFF5AC8FA,
      ),
      GameZoneChoice(
        label: corr == 1 ? rd.word : d[(_round * 2 + 1) % d.length],
        isCorrect: corr == 1,
        colorValue: 0xFFFF9EB5,
      ),
      GameZoneChoice(
        label: corr == 2 ? rd.word : d[(_round * 2 + 2) % d.length],
        isCorrect: corr == 2,
        colorValue: 0xFFFFD17A,
      ),
    ];
  }

  Future<void> _onCardSelected(int cardIdx) async {
    if (_roundDone || _showCorrectAnswer || _rounds.isEmpty) return;
    HapticFeedback.mediumImpact();
    final t = ++_token;
    try {
      AudioService.instance.stop();
    } catch (_) {}
    final rd = _rounds[_round];
    final cards = _effectiveCards(rd);
    final card = cards[cardIdx];

    if (card.isCorrect) {
      setState(() {
        _roundDone = true;
        _score++;
        _droppedWord = card.label;
      });
      _confetti.play();
      final praise = rd.praiseAudio ?? 'audio/common/encourage_1.mp3';
      await _say(praise, maxMs: 2500);
      if (!mounted || t != _token) return;
      await _say(rd.audioPath, maxMs: 2800);
      if (!mounted || t != _token) return;
      await _waitMs(350);
      if (!mounted || t != _token) return;
      _advance();
    } else {
      setState(() {
        _shakingCard = cardIdx;
        _wrongAttempts++;
      });
      final wrong = _games.wordsMatchWrongAudio ?? 'audio/feedback/try_again.mp3';
      await _say(wrong, maxMs: 2500);
      if (!mounted || t != _token) return;

      if (_wrongAttempts >= 2) {
        setState(() {
          _showCorrectAnswer = true;
          _droppedWord = rd.word;
        });
        await _say('audio/feedback/smart.mp3', maxMs: 2500);
        if (!mounted || t != _token) return;
        await _say(rd.audioPath, maxMs: 2800);
        if (!mounted || t != _token) return;
        await _waitMs(450);
        if (!mounted || t != _token) return;
        _advance();
      } else {
        setState(() => _shakingCard = null);
      }
    }
  }

  void _advance() {
    ++_token;
    AudioService.instance.stop();
    if (_round + 1 >= _rounds.length) {
      setState(() => _gameOver = true);
      if (_score >= _rounds.length / 2) _confetti.play();
      final fin = _games.praiseFinishAudio ?? 'audio/feedback/correct.mp3';
      try {
        AudioService.instance.playAsset(fin, channel: AudioChannel.voice);
      } catch (_) {}
    } else {
      setState(() {
        _round++;
        _roundDone = false;
        _wrongAttempts = 0;
        _showCorrectAnswer = false;
        _droppedWord = null;
        _shakingCard = null;
        _isDraggingOver = false;
      });
    }
  }

  void _prev() {
    if (_round <= 0) return;
    ++_token;
    AudioService.instance.stop();
    setState(() {
      _round--;
      _roundDone = false;
      _wrongAttempts = 0;
      _showCorrectAnswer = false;
      _droppedWord = null;
      _shakingCard = null;
      _isDraggingOver = false;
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
    final cards = _effectiveCards(rd);
    return Stack(
      children: [
        LayoutBuilder(
          builder: (ctx, c) {
            final sw = c.maxWidth, sh = c.maxHeight;
            final ia = rd.imgW / rd.imgH, sa = sw / sh;
            double dW, dH, ox, oy;
            if (sa < ia) {
              dW = sw;
              dH = sw / ia;
              ox = 0;
              oy = (sh - dH) / 2;
            } else {
              dH = sh;
              dW = sh * ia;
              ox = (sw - dW) / 2;
              oy = 0;
            }
            final sx = dW / rd.imgW, sy = dH / rd.imgH;
            final refX = rd.imgW / 800.0;
            final refY = rd.imgH / 446.0;
            final dropW = 165 * refX * sx;
            final dropH = 54 * refY * sy;

            return Stack(
              children: [
                Positioned.fill(child: Image.asset(rd.imagePath, fit: BoxFit.contain)),
                // منطقة الإسقاط
                Positioned(
                  left: ox + rd.dropPx * sx - dropW / 2,
                  top: oy + rd.dropPy * sy - dropH / 2,
                  width: dropW,
                  height: dropH,
                  child: DragTarget<int>(
                    onWillAcceptWithDetails: (_) {
                      setState(() => _isDraggingOver = true);
                      return !_roundDone && !_showCorrectAnswer;
                    },
                    onLeave: (_) => setState(() => _isDraggingOver = false),
                    onAcceptWithDetails: (d) {
                      setState(() => _isDraggingOver = false);
                      _onCardSelected(d.data);
                    },
                    builder: (_, __, ___) {
                      final hasWord = _droppedWord != null;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        decoration: BoxDecoration(
                          color: hasWord
                              ? (_showCorrectAnswer ? Colors.amber.shade50 : Colors.green.shade50)
                              : (_isDraggingOver ? Colors.blue.shade50 : Colors.transparent),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: hasWord
                                ? (_showCorrectAnswer ? Colors.amber.shade700 : Colors.green)
                                : (_isDraggingOver ? Colors.blue : Colors.transparent),
                            width: hasWord || _isDraggingOver ? 2.5 : 0,
                          ),
                        ),
                        child: hasWord
                            ? Center(
                                child: Text(
                                  _droppedWord!,
                                  style: TextStyle(
                                    fontFamily: 'NotoNaskhArabic',
                                    fontSize: (22 * refX * sx).clamp(12.0, 28.0),
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green.shade900,
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
                      );
                    },
                  ),
                ),
                // بطاقات الاختيار (نقر أو سحب — اللمس أولاً دون أي حاجز)
                ...List.generate(cards.length, (i) {
                  final card = cards[i];
                  final py = rd.cardPyList[i % rd.cardPyList.length];
                  // عرض كافٍ ليغطي تماماً البطاقة القديمة المرسومة في الصورة ويحتوي النص العربي بأناقة
                  final cardW = 144 * refX * sx, cardH = 74 * refY * sy;
                  final cx = ox + rd.cardPx * sx;
                  final cy = oy + py * sy;
                  final isShaking = _shakingCard == i;
                  final isDone = _roundDone || _showCorrectAnswer;

                  final cardColor = Color(card.colorValue ?? 0xFF5AC8FA);
                  final box = Container(
                    width: cardW,
                    height: cardH,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color.lerp(cardColor, Colors.white, 0.35)!,
                          cardColor,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: (card.isCorrect && _showCorrectAnswer)
                            ? Colors.green.shade700
                            : (isShaking
                                ? Colors.red.shade600
                                : Color.lerp(cardColor, Colors.black, 0.20)!),
                        width: (card.isCorrect && _showCorrectAnswer) || isShaking
                            ? 3.0
                            : 2.0,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.14),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        card.label,
                        maxLines: 1,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontFamily: 'NotoNaskhArabic',
                          fontWeight: FontWeight.w900,
                          fontSize: (22 * refX * sx).clamp(13.0, 26.0),
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                    ),
                  );

                  final displayedBox = isShaking ? box.animate().shake(duration: 380.ms) : box;

                  return Positioned(
                    left: cx - cardW / 2,
                    top: cy - cardH / 2,
                    width: cardW,
                    height: cardH,
                    child: isDone
                        ? box
                        : GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _onCardSelected(i),
                            child: Draggable<int>(
                              data: i,
                              maxSimultaneousDrags: isDone ? 0 : 1,
                              feedback: Material(
                                color: Colors.transparent,
                                child: Container(
                                  width: cardW,
                                  height: cardH,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: Color(card.colorValue ?? 0xFF5AC8FA).withValues(alpha: 0.92),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: Colors.white, width: 2),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.22),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    card.label,
                                    style: TextStyle(
                                      fontFamily: 'NotoNaskhArabic',
                                      fontWeight: FontWeight.bold,
                                      fontSize: (20 * refX * sx).clamp(12.0, 24.0),
                                      color: Colors.black87,
                                    ),
                                  ),
                                ),
                              ),
                              childWhenDragging: Opacity(opacity: 0.3, child: box),
                              child: displayedBox,
                            ),
                          ),
                  );
                }),
                Positioned(
                  top: 8,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '📝 الجولة ${_round + 1} / ${_rounds.length}  •  ⭐ $_score',
                        style: const TextStyle(
                          color: Colors.white,
                          fontFamily: 'NotoNaskhArabic',
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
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
          const Text('📝', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 12),
          Text(
            'ممتاز في مطابقة (${widget.manifest.letter})!',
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
                    _wrongAttempts = 0;
                    _showCorrectAnswer = false;
                    _droppedWord = null;
                  });
                  _playInstruction();
                },
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('العب مجدداً', style: TextStyle(fontFamily: 'NotoNaskhArabic')),
              ),
              if (widget.onExit != null)
                OutlinedButton(
                  onPressed: widget.onExit,
                  child: const Text('قائمة الألعاب', style: TextStyle(fontFamily: 'NotoNaskhArabic')),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
