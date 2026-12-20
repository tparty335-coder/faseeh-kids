part of 'question_renderer_widgets.dart';

extension _QuestionRendererPosBuilders on _InteractiveQuestionBodyState {
  // ═══════════════════════════════════════════════════════════════════════════
  // 6. أين يقع الحرف في الكلمة؟ (أول / وسط / آخر)
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildIdentifyPosition(
    BuildContext context,
    GeneratedQuestion q,
    double maxW,
    bool isCompact,
  ) {
    final isWide = maxW >= 540;
    return Column(
      children: [
        Juicy3DCard(
          color: Colors.white,
          borderColor: q.accentColor.withValues(alpha: 0.45),
          lipColor: q.accentColor.withValues(alpha: 0.25),
          radius: 28,
          lipDepth: 6,
          padding: EdgeInsets.symmetric(
            horizontal: isCompact ? 14 : 24,
            vertical: isCompact ? 16 : 28,
          ),
          child: Column(
            children: [
              if (q.imagePath != null && q.imageCropRect != null) ...[
                CroppedIllustrationBox(
                  imagePath: q.imagePath!,
                  cropRect: q.imageCropRect!,
                  width: isCompact ? 92 : (isWide ? 156 : 118),
                  height: isCompact ? 92 : (isWide ? 156 : 118),
                  borderRadius: 20,
                  borderColor: q.accentColor.withValues(alpha: 0.25),
                ),
                const SizedBox(height: 12),
              ],
              if (q.secondaryPrompt != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 5),
                  decoration: BoxDecoration(
                    color: q.accentColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'الْحَرْفُ الْمَطْلُوبُ: (${q.secondaryPrompt})',
                    style: TextStyle(
                      fontFamily: 'NotoNaskhArabic',
                      fontSize: context.scaledFont(16, min: 13.5, max: 20),
                      fontWeight: FontWeight.w900,
                      color: PlayfulPalette.darken(q.accentColor, 0.12),
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  q.displayPrompt ?? '',
                  style: TextStyle(
                    fontFamily: 'NotoNaskhArabic',
                    fontSize: context.scaledFont(52, min: 36, max: 68),
                    fontWeight: FontWeight.w700,
                    color: PlayfulPalette.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: isCompact ? 14 : 22),
        if (maxW >= 460)
          Row(
            children: [
              for (int i = 0; i < q.choices.length; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(
                  child: PositionChoiceTile(
                    label: q.choices[i].label,
                    activeSlotIndex: int.tryParse(q.choices[i].sublabel ?? '') ?? i,
                    isSelectedCorrect: _solved && q.choices[i].isCorrect,
                    isSelectedWrong: _wrongChoiceIds.contains(q.choices[i].id),
                    accent: q.choices[i].accentColor ?? PlayfulPalette.ocean,
                    compact: isCompact,
                    isWide: isWide,
                    minHeight: isWide ? 128 : 104,
                    onTap: () => _handleSingleChoiceTap(q.choices[i]),
                  ),
                ),
              ],
            ],
          )
        else
          Column(
            children: [
              for (int i = 0; i < q.choices.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                PositionChoiceTile(
                  label: q.choices[i].label,
                  activeSlotIndex: int.tryParse(q.choices[i].sublabel ?? '') ?? i,
                  isSelectedCorrect: _solved && q.choices[i].isCorrect,
                  isSelectedWrong: _wrongChoiceIds.contains(q.choices[i].id),
                  accent: q.choices[i].accentColor ?? PlayfulPalette.ocean,
                  compact: isCompact,
                  isWide: false,
                  minHeight: 76,
                  onTap: () => _handleSingleChoiceTap(q.choices[i]),
                ),
              ],
            ],
          ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // 7. اختر الحركة المناسبة (مسرح صوتي + صورة مطابقة تماماً + ٣ مكعبات ملونة)
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildChooseHaraka(
    BuildContext context,
    GeneratedQuestion q,
    double maxW,
    bool isCompact,
    bool isWide,
  ) {
    final imgSize = isCompact ? 114.0 : (isWide ? 210.0 : 156.0);
    return Column(
      children: [
        GestureDetector(
          onTap: () => widget.onPlayAudio(q.audioPath),
          child: Juicy3DCard(
            color: Colors.white,
            borderColor: q.accentColor.withValues(alpha: 0.45),
            lipColor: q.accentColor.withValues(alpha: 0.25),
            radius: 28,
            lipDepth: 6,
            padding: EdgeInsets.symmetric(
              horizontal: isCompact ? 14 : 26,
              vertical: isCompact ? 16 : 26,
            ),
            child: Column(
              children: [
                if (q.imagePath != null && q.imageCropRect != null) ...[
                  CroppedIllustrationBox(
                    imagePath: q.imagePath!,
                    cropRect: q.imageCropRect!,
                    width: imgSize,
                    height: imgSize,
                    borderRadius: 22,
                    borderColor: q.accentColor.withValues(alpha: 0.22),
                  ),
                  const SizedBox(height: 14),
                ] else ...[
                  Container(
                    width: isCompact ? 68 : 88,
                    height: isCompact ? 68 : 88,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          q.accentColor,
                          PlayfulPalette.darken(q.accentColor, 0.14),
                        ],
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: q.accentColor.withValues(alpha: 0.35),
                          blurRadius: 14,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.graphic_eq_rounded,
                      color: Colors.white,
                      size: isCompact ? 34 : 44,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (q.displayPrompt != null)
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _solved
                          ? (q.secondaryPrompt ?? q.displayPrompt!)
                          : q.displayPrompt!,
                      style: TextStyle(
                        fontFamily: 'NotoNaskhArabic',
                        fontSize: context.scaledFont(40, min: 28, max: 54),
                        fontWeight: FontWeight.w900,
                        color: _solved
                            ? PlayfulPalette.emeraldDeep
                            : PlayfulPalette.ink,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        SizedBox(height: isCompact ? 14 : 22),
        Row(
          children: [
            for (int i = 0; i < q.choices.length; i++) ...[
              if (i > 0) SizedBox(width: isCompact ? 10 : 14),
              Expanded(
                child: ToyBlockChoiceTile(
                  label: q.choices[i].label,
                  sublabel: q.choices[i].sublabel,
                  isSelectedCorrect: _solved && q.choices[i].isCorrect,
                  isSelectedWrong: _wrongChoiceIds.contains(q.choices[i].id),
                  accent: q.choices[i].accentColor ?? q.accentColor,
                  compact: isCompact,
                  isWide: isWide,
                  minHeight: isCompact ? 92 : (isWide ? 138 : 112),
                  onTap: () => _handleSingleChoiceTap(q.choices[i]),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // 8. صل الصورة بحرفها الأول (إطار بولارويد مبهج + ٤ مكعبات ملونة)
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildMatchPicture(
    BuildContext context,
    GeneratedQuestion q,
    double maxW,
    bool isCompact,
    bool isWide,
  ) {
    final imgSize = isCompact ? 132.0 : (isWide ? 240.0 : 178.0);
    return Column(
      children: [
        GestureDetector(
          onTap: () => widget.onPlayAudio(q.audioPath),
          child: Juicy3DCard(
            color: Colors.white,
            borderColor: q.accentColor.withValues(alpha: 0.45),
            lipColor: q.accentColor.withValues(alpha: 0.25),
            radius: 30,
            lipDepth: 6,
            padding: EdgeInsets.symmetric(
              horizontal: isCompact ? 14 : 26,
              vertical: isCompact ? 16 : 26,
            ),
            child: Column(
              children: [
                if (q.imagePath != null && q.imageCropRect != null)
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppSemanticColors.creamAmber,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: AppSemanticColors.butterTint,
                        width: 2,
                      ),
                    ),
                    child: CroppedIllustrationBox(
                      imagePath: q.imagePath!,
                      cropRect: q.imageCropRect!,
                      width: imgSize,
                      height: imgSize,
                      borderRadius: 20,
                      borderColor: Colors.transparent,
                    ),
                  ),
                const SizedBox(height: 12),
                if (q.displayPrompt != null || _solved)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _solved
                          ? const Color(0xFFDCFCE7)
                          : q.accentColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      q.secondaryPrompt ?? q.displayPrompt ?? '',
                      style: TextStyle(
                        fontFamily: 'NotoNaskhArabic',
                        fontSize: context.scaledFont(26, min: 20, max: 34),
                        fontWeight: FontWeight.w900,
                        color: _solved
                            ? PlayfulPalette.emeraldDeep
                            : PlayfulPalette.ink,
                      ),
                    ),
                  )
                else
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.touch_app_rounded,
                        size: 18,
                        color: q.accentColor,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'اضْغَطْ عَلَى الصُّورَةِ لِسَمَاعِ اسْمِهَا',
                        style: TextStyle(
                          fontFamily: 'NotoNaskhArabic',
                          fontSize: context.scaledFont(13.5, min: 11.5, max: 16),
                          fontWeight: FontWeight.w800,
                          color: AppSemanticColors.slateTextMuted,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        SizedBox(height: isCompact ? 16 : 24),
        _buildSingleChoiceGrid(context, q, isCompact: isCompact, isWide: isWide),
      ],
    );
  }

}
