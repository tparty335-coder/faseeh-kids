part of 'generic_coloring_game.dart';

extension _GenericColoringViews on _GenericColoringGameState {
  Widget _buildScene() {
    final rd = _rounds[_round];
    final opts = _effectiveOptions(rd);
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

            return Stack(
              children: [
                Positioned.fill(child: FaseehAssetImage(rd.bgImagePath, fit: BoxFit.contain)),

                // بطاقات الخطوة 1 (نصوص متجهية موحدة التباين والوضوح تماماً على خلفية بيضاء نقية)
                ...List.generate(opts.length, (i) {
                  final opt = opts[i];
                  final cw = rd.cardW * sx, ch = rd.cardH * sy;
                  final cy = rd.cardCyList[i % rd.cardCyList.length];
                  final isSel = _selectedOption == i;
                  final isCorr = isSel && opt.isCorrect;
                  final isWrong = isSel && !opt.isCorrect;
                  final isWrongDimmed = !isSel && _wrongPressed.contains(i);
                  return Positioned(
                    left: ox + rd.cardCx * sx - cw / 2,
                    top: oy + cy * sy - ch / 2,
                    width: cw,
                    height: ch,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _onOptionTap(i),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: (8 * sx).clamp(4.0, 12.0),
                                vertical: (6 * sy).clamp(3.0, 10.0),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  opt.label,
                                  textDirection: TextDirection.rtl,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'NotoNaskhArabic',
                                    fontSize: (ch * 0.38).clamp(18.0, 42.0),
                                    fontWeight: FontWeight.w900,
                                    height: 1.25,
                                    color: AppSemanticColors.navyInk,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (isSel)
                            Stack(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: isCorr ? Colors.green.shade600 : Colors.red.shade600,
                                      width: 3.5,
                                    ),
                                    color: (isCorr ? Colors.green : Colors.red).withValues(alpha: 0.16),
                                  ),
                                ),
                                Align(
                                  alignment: Alignment.topRight,
                                  child: Padding(
                                    padding: const EdgeInsets.all(4),
                                    child: Icon(
                                      isCorr ? Icons.check_circle_rounded : Icons.cancel_rounded,
                                      color: isCorr ? Colors.green.shade600 : Colors.red.shade600,
                                      size: (22 * sx).clamp(16.0, 28.0),
                                    ),
                                  ),
                                ),
                              ],
                            ).animate().shake(duration: isWrong ? 380.ms : 0.ms)
                          else if (isWrongDimmed)
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                color: Colors.black.withValues(alpha: 0.14),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                }),

                // الخطوة 2: الكلمة المفرغة وشرائح التلوين
                if (_isWordSelected) _buildHollowWord(rd, ox, oy, sx, sy),

                // شريط الألوان أسفل الكلمة (متموضع نسبياً مع أبعاد الكلمة)
                if (_isWordSelected)
                  () {
                    final palH = (58.0 * (rd.imgH / 450.0)) * sy;
                    final palTop = (oy + (rd.wordY + rd.wordH + 14.0 * (rd.imgH / 450.0)) * sy)
                        .clamp(oy, oy + dH - palH - 4);
                    return Positioned(
                      left: ox + rd.wordX * sx,
                      top: palTop,
                      width: rd.wordW * sx,
                      height: palH,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 8 * sx),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.94),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: widget.manifest.topBarColor, width: 2),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: _GenericColoringGameState._palette.map((col) {
                              final sel = _selectedPaletteColor == col;
                              final sz = (sel ? 34.0 : 26.0) * sx;
                              return Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 2),
                                child: GestureDetector(
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    _applyState(() => _selectedPaletteColor = col);
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 160),
                                    width: sz.clamp(18.0, 42.0),
                                    height: sz.clamp(18.0, 42.0),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: col,
                                      border: Border.all(
                                        color: sel ? Colors.black : Colors.white,
                                        width: sel ? 3 : 1.5,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    );
                  }(),

                Positioned(
                  top: gameScoreBadgeTop(oy),
                  left: 0,
                  right: 0,
                  child: GameRoundScoreBadge(
                    gameIcon: Icons.palette_rounded,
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

  Widget _buildHollowWord(ColoringRound rd, double ox, double oy, double sx, double sy) {
    final wW = rd.wordW * sx;
    final wH = rd.wordH * sy;
    final n = rd.slices.length;
    final distinctMasks = _hasDistinctMasks(rd);
    return Positioned(
      left: ox + rd.wordX * sx,
      top: oy + rd.wordY * sy,
      width: wW,
      height: wH,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (d) => _paintAt(d.localPosition, wW, wH, n, distinctMasks),
        onPanUpdate: (d) => _paintAt(d.localPosition, wW, wH, n, distinctMasks),
        child: Stack(
          children: [
            Positioned.fill(child: FaseehAssetImage(rd.wordRevealImagePath, fit: BoxFit.fill)),
            ...List.generate(n, (i) {
              final slice = rd.slices[i];
              final color = _sliceColors[i];
              if (color == null) return const SizedBox.shrink();
              final maskPath = slice.maskImagePath.isNotEmpty
                  ? slice.maskImagePath
                  : rd.wordRevealImagePath;
              if (distinctMasks) {
                return Positioned.fill(
                  child: ColorFiltered(
                    colorFilter: ColorFilter.mode(color, BlendMode.modulate),
                    child: FaseehAssetImage(
                      maskPath,
                      width: wW,
                      height: wH,
                      fit: BoxFit.fill,
                    ),
                  ),
                );
              }
              final bandW = wW / n;
              return Positioned(
                left: bandW * i,
                top: 0,
                width: bandW,
                height: wH,
                child: ClipRect(
                  child: OverflowBox(
                    alignment: Alignment.topLeft,
                    minWidth: wW,
                    maxWidth: wW,
                    minHeight: wH,
                    maxHeight: wH,
                    child: Transform.translate(
                      offset: Offset(-bandW * i, 0),
                      child: ColorFiltered(
                        colorFilter: ColorFilter.mode(color, BlendMode.modulate),
                        child: FaseehAssetImage(
                          maskPath,
                          width: wW,
                          height: wH,
                          fit: BoxFit.fill,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ).animate().fadeIn(duration: 280.ms),
    );
  }

  void _paintAt(
    Offset localPos,
    double totalW,
    double totalH,
    int count,
    bool distinctMasks,
  ) {
    if (totalW <= 0 || totalH <= 0 || count <= 0) return;
    if (distinctMasks) {
      final idx = _hitTester.hitTest(localPos, Size(totalW, totalH));
      if (idx != null && idx < count) {
        _colorSlice(idx);
      }
      return;
    }
    final idx = ((localPos.dx / totalW) * count).floor().clamp(0, count - 1);
    _colorSlice(idx);
  }

  Widget _buildBottomBar() {
    return UniversalGameBottomBar(
      onPrevious: _round > 0 ? _prev : null,
      onNext: _advance,
      onReplayAudio: () => _playRoundIntro(),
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
          const Text('🎨', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 12),
          Text(
            'أبدعت في تلوين (${widget.manifest.letter})!',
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
                  _applyState(() {
                    _round = 0;
                    _score = 0;
                    _gameOver = false;
                    _resetRoundState();
                  });
                  _playRoundIntro(isFirstRound: true);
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
