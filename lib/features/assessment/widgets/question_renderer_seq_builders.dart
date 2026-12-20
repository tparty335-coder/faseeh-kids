part of 'question_renderer_widgets.dart';

extension _QuestionRendererSeqBuilders on _InteractiveQuestionBodyState {
  // ═══════════════════════════════════════════════════════════════════════════
  // 9 & 12. ترتيب حروف الكلمة / تكوين الجملة (بطاقات أفقية ثلاثية الأبعاد)
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildSequenceAssembler(
    BuildContext context,
    GeneratedQuestion q,
    double maxW,
    bool isCompact,
    bool isWide, {
    required bool isSentence,
  }) {
    final slotsCount = q.correctSequence.length;
    final imgSize = isCompact ? 96.0 : (isWide ? 164.0 : 126.0);

    return Column(
      children: [
        Juicy3DCard(
          color: Colors.white,
          borderColor: _solved
              ? PlayfulPalette.emerald
              : (_sequenceWrongFlash
                  ? PlayfulPalette.coral
                  : q.accentColor.withValues(alpha: 0.45)),
          lipColor: _solved
              ? PlayfulPalette.emeraldDeep
              : (_sequenceWrongFlash
                  ? PlayfulPalette.coralDeep
                  : q.accentColor.withValues(alpha: 0.25)),
          radius: 28,
          lipDepth: 6,
          padding: EdgeInsets.all(isCompact ? 14 : 22),
          child: Column(
            children: [
              if (q.imagePath != null && q.imageCropRect != null) ...[
                CroppedIllustrationBox(
                  imagePath: q.imagePath!,
                  cropRect: q.imageCropRect!,
                  width: imgSize,
                  height: imgSize,
                  borderRadius: 20,
                  borderColor: AppSemanticColors.butterTint,
                ),
                const SizedBox(height: 16),
              ],
              Wrap(
                alignment: WrapAlignment.center,
                spacing: isCompact ? 8 : 12,
                runSpacing: 10,
                children: List.generate(slotsCount, (slotIdx) {
                  final filled = slotIdx < _assembledIndices.length;
                  final text = filled
                      ? q.sequenceItems[_assembledIndices[slotIdx]]
                      : '${slotIdx + 1}';

                  return GestureDetector(
                    onTap: filled ? () => _removeAssembledSlot(slotIdx) : null,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      constraints: BoxConstraints(
                        minWidth: isSentence
                            ? (isCompact ? 82 : 112)
                            : (isCompact ? 54 : 70),
                        minHeight: isCompact ? 52 : 66,
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: isSentence ? 16 : 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: _solved
                            ? PlayfulPalette.emerald
                            : (_sequenceWrongFlash
                                ? AppSemanticColors.roseTint
                                : (filled
                                    ? q.accentColor.withValues(alpha: 0.14)
                                    : AppSemanticColors.slateSurface)),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: _solved
                              ? PlayfulPalette.emeraldDeep
                              : (_sequenceWrongFlash
                                  ? PlayfulPalette.coral
                                  : (filled ? q.accentColor : AppSemanticColors.slateBorder)),
                          width: 2.2,
                        ),
                      ),
                      child: Center(
                        widthFactor: 1,
                        heightFactor: 1,
                        child: Text(
                          text,
                          style: TextStyle(
                            fontFamily: 'NotoNaskhArabic',
                            fontSize: isSentence
                                ? context.scaledFont(19, min: 15, max: 24)
                                : context.scaledFont(30, min: 24, max: 38),
                            fontWeight: FontWeight.w900,
                            color: _solved
                                ? Colors.white
                                : (filled
                                    ? PlayfulPalette.ink
                                    : AppSemanticColors.slateHint),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              if (_solved && q.correctText != null) ...[
                const SizedBox(height: 14),
                Text(
                  '✨ ${q.correctText!} ✨',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'NotoNaskhArabic',
                    fontSize: context.scaledFont(24, min: 18, max: 32),
                    fontWeight: FontWeight.w900,
                    color: PlayfulPalette.emeraldDeep,
                  ),
                ),
              ],
            ],
          ),
        ),
        SizedBox(height: isCompact ? 16 : 24),

        // بطاقات مبعثرة ثلاثية الأبعاد
        Wrap(
          alignment: WrapAlignment.center,
          spacing: isCompact ? 10 : 14,
          runSpacing: isCompact ? 10 : 14,
          children: List.generate(q.sequenceItems.length, (idx) {
            final used = _assembledIndices.contains(idx);
            final blockColor = PlayfulPalette.blockColorForIndex(idx);
            return Opacity(
              opacity: used ? 0.30 : 1.0,
              child: GestureDetector(
                onTap: used ? null : () => _handleSequencePoolTap(idx),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  constraints: BoxConstraints(
                    minWidth: isSentence
                        ? (isCompact ? 92 : 124)
                        : (isCompact ? 62 : 78),
                    minHeight: isCompact ? 54 : 68,
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: isSentence ? 18 : 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: used ? AppSemanticColors.slateDivider : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: used ? AppSemanticColors.slateBorder : blockColor,
                      width: 2.4,
                    ),
                    boxShadow: used
                        ? null
                        : [
                            BoxShadow(
                              color: blockColor.withValues(alpha: 0.45),
                              offset: const Offset(0, 5),
                              blurRadius: 0,
                            ),
                          ],
                  ),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Text(
                      q.sequenceItems[idx],
                      style: TextStyle(
                        fontFamily: 'NotoNaskhArabic',
                        fontSize: isSentence
                            ? context.scaledFont(19, min: 15, max: 24)
                            : context.scaledFont(32, min: 24, max: 40),
                        fontWeight: FontWeight.w900,
                        color: PlayfulPalette.ink,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // 10. ركّب الكلمة من الحروف المقطّعة
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildJoinLetters(
    BuildContext context,
    GeneratedQuestion q,
    double maxW,
    bool isCompact,
    bool isWide,
  ) {
    return Column(
      children: [
        Juicy3DCard(
          color: Colors.white,
          borderColor: q.accentColor.withValues(alpha: 0.45),
          lipColor: q.accentColor.withValues(alpha: 0.25),
          radius: 28,
          lipDepth: 6,
          padding: EdgeInsets.all(isCompact ? 14 : 24),
          child: Column(
            children: [
              if (q.imagePath != null && q.imageCropRect != null) ...[
                CroppedIllustrationBox(
                  imagePath: q.imagePath!,
                  cropRect: q.imageCropRect!,
                  width: isCompact ? 92 : (isWide ? 156 : 120),
                  height: isCompact ? 92 : (isWide ? 156 : 120),
                  borderRadius: 20,
                  borderColor: AppSemanticColors.butterTint,
                ),
                const SizedBox(height: 14),
              ],
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: isCompact ? 6 : 12,
                runSpacing: 10,
                children: [
                  for (int i = 0; i < q.sequenceItems.length; i++) ...[
                    if (i > 0)
                      Text(
                        '+',
                        style: TextStyle(
                          fontFamily: 'NotoNaskhArabic',
                          fontSize: context.scaledFont(24, min: 18, max: 32),
                          fontWeight: FontWeight.w900,
                          color: q.accentColor,
                        ),
                      ),
                    Container(
                      constraints: BoxConstraints(
                        minWidth: isCompact ? 52 : 68,
                        minHeight: isCompact ? 52 : 68,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: PlayfulPalette.blockColorForIndex(i)
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: PlayfulPalette.blockColorForIndex(i),
                          width: 2.2,
                        ),
                      ),
                      child: Center(
                        widthFactor: 1,
                        heightFactor: 1,
                        child: Text(
                          q.sequenceItems[i],
                          style: TextStyle(
                            fontFamily: 'NotoNaskhArabic',
                            fontSize: context.scaledFont(30, min: 22, max: 40),
                            fontWeight: FontWeight.w900,
                            color: PlayfulPalette.ink,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: isCompact ? 14 : 22),
        _buildSingleChoiceGrid(context, q, isCompact: isCompact, isWide: isWide),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // 11. أكمل الحرف الناقص (في الكلمة أو تسلسل حروف الوحدة)
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildMissingLetter(
    BuildContext context,
    GeneratedQuestion q,
    double maxW,
    bool isCompact,
    bool isWide,
  ) {
    return Column(
      children: [
        Juicy3DCard(
          color: Colors.white,
          borderColor: q.accentColor.withValues(alpha: 0.45),
          lipColor: q.accentColor.withValues(alpha: 0.25),
          radius: 28,
          lipDepth: 6,
          padding: EdgeInsets.all(isCompact ? 14 : 24),
          child: Column(
            children: [
              if (q.imagePath != null && q.imageCropRect != null) ...[
                CroppedIllustrationBox(
                  imagePath: q.imagePath!,
                  cropRect: q.imageCropRect!,
                  width: isCompact ? 96 : (isWide ? 168 : 124),
                  height: isCompact ? 96 : (isWide ? 168 : 124),
                  borderRadius: 20,
                  borderColor: AppSemanticColors.butterTint,
                ),
                const SizedBox(height: 16),
              ],
              Wrap(
                alignment: WrapAlignment.center,
                spacing: isCompact ? 6 : 12,
                runSpacing: 10,
                children: q.sequenceItems.map((tile) {
                  final isBlank = tile.trim() == '؟';
                  return Container(
                    constraints: BoxConstraints(
                      minWidth: isCompact ? 46 : 60,
                      minHeight: isCompact ? 50 : 64,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isBlank
                          ? (_solved
                              ? const Color(0xFFDCFCE7)
                              : const Color(0xFFFEF3C7))
                          : AppSemanticColors.slateSurface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isBlank
                            ? (_solved
                                ? PlayfulPalette.emerald
                                : PlayfulPalette.sunny)
                            : AppSemanticColors.slateBorder,
                        width: isBlank ? 2.8 : 1.8,
                      ),
                    ),
                    child: Center(
                      widthFactor: 1,
                      heightFactor: 1,
                      child: Text(
                        isBlank && _solved ? (q.correctText ?? tile) : tile,
                        style: TextStyle(
                          fontFamily: 'NotoNaskhArabic',
                          fontSize: context.scaledFont(28, min: 20, max: 36),
                          fontWeight: FontWeight.w900,
                          color: isBlank
                              ? (_solved
                                  ? PlayfulPalette.emeraldDeep
                                  : PlayfulPalette.sunnyDeep)
                              : PlayfulPalette.ink,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        SizedBox(height: isCompact ? 14 : 22),
        _buildSingleChoiceGrid(context, q, isCompact: isCompact, isWide: isWide),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // 13. التتبع الحركي بأسلوب Kiwii / Montessori داخل العيادة العلاجية
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildTracingDrill(
    BuildContext context,
    GeneratedQuestion q,
    double maxW,
    bool isCompact,
    bool isWide,
  ) {
    final canvasH = isCompact ? 270.0 : (isWide ? 420.0 : 330.0);
    return Juicy3DCard(
      color: Colors.white,
      borderColor: q.accentColor.withValues(alpha: 0.5),
      lipColor: q.accentColor.withValues(alpha: 0.25),
      radius: 28,
      lipDepth: 6,
      padding: const EdgeInsets.all(10),
      child: SizedBox(
        width: double.infinity,
        height: canvasH,
        child: ArabicLetterTracingCanvas(
          key: ValueKey('remedial_trace_${q.id}'),
          letterChar: q.letter,
          position: q.tracingPosition ?? 'isolated',
          exampleWord: q.secondaryPrompt ?? q.letter,
          primaryColor: q.accentColor,
          compactChrome: true,
          onComplete: () {
            if (!_solved) {
              _applyState(() => _solved = true);
              widget.onAttempt(isCorrect: true);
              widget.onQuestionSolved();
            }
          },
        ),
      ),
    );
  }

  // ── شبكة المكعبات اللمسية ثلاثية الأبعاد (٢×٢ على الهاتف، ٤×١ أو ٢×٢ مبهجة على التابلت) ──
  Widget _buildSingleChoiceGrid(
    BuildContext context,
    GeneratedQuestion q, {
    required bool isCompact,
    required bool isWide,
  }) {
    final cols = 2; // ٢×٢ كبيرة ومريحة وواضحة جداً للطفل على التابلت والهاتف وتمنع الفراغ الفارغ!
    final gap = isCompact ? 10.0 : (isWide ? 18.0 : 14.0);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: q.choices.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        crossAxisSpacing: gap,
        mainAxisSpacing: gap,
        childAspectRatio: isCompact ? 1.5 : (isWide ? 2.05 : 1.65),
      ),
      itemBuilder: (context, index) {
        final c = q.choices[index];
        final isCorrectSelected = _solved && c.isCorrect;
        final isWrong = _wrongChoiceIds.contains(c.id);
        final isChosenWrong = _selectedChoiceId == c.id && !c.isCorrect;

        return ToyBlockChoiceTile(
          label: c.label,
          sublabel: c.sublabel,
          isSelectedCorrect: isCorrectSelected,
          isSelectedWrong: isWrong || isChosenWrong,
          accent: c.accentColor ?? PlayfulPalette.blockColorForIndex(index),
          compact: isCompact,
          isWide: isWide,
          onTap: () => _handleSingleChoiceTap(c),
        );
      },
    );
  }
}
