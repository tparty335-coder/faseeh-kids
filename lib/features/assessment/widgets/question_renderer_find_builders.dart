part of 'question_renderer_widgets.dart';

extension _QuestionRendererFindBuilders on _InteractiveQuestionBodyState {
  // ═══════════════════════════════════════════════════════════════════════════
  // 1. شبكة البحث والتلوين (مكعبات ملونة تتحول لنجوم ذهبية عند الاصطياد!)
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildFindGrid(
    BuildContext context,
    GeneratedQuestion q,
    double maxW,
    bool isCompact,
    bool isWide,
  ) {
    final totalTargets = q.choices.where((c) => c.isCorrect).length;
    final found = _foundTargetIds.length;
    final cols = isCompact ? 3 : 4;
    final gap = isCompact ? 10.0 : 14.0;

    return Column(
      children: [
        // شريط الهدف والنجوم
        Juicy3DCard(
          color: Colors.white,
          borderColor: q.accentColor.withValues(alpha: 0.45),
          lipColor: q.accentColor.withValues(alpha: 0.25),
          radius: 24,
          lipDepth: 5,
          padding: EdgeInsets.symmetric(
            horizontal: isCompact ? 14 : 22,
            vertical: isCompact ? 10 : 14,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: isCompact ? 54 : (isWide ? 74 : 62),
                height: isCompact ? 54 : (isWide ? 74 : 62),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      q.accentColor,
                      PlayfulPalette.darken(q.accentColor, 0.12),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: q.accentColor.withValues(alpha: 0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(
                      q.displayPrompt ?? q.letter,
                      style: TextStyle(
                        fontFamily: 'NotoNaskhArabic',
                        fontSize: isCompact ? 28 : (isWide ? 40 : 34),
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: isCompact ? 12 : 18),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'تَمَّ اصْطِيَادُ $found مِنْ $totalTargets',
                      style: TextStyle(
                        fontFamily: 'NotoNaskhArabic',
                        fontSize: context.scaledFont(17, min: 14, max: 22),
                        fontWeight: FontWeight.w900,
                        color: PlayfulPalette.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      children: List.generate(
                        totalTargets,
                        (i) => Icon(
                          i < found ? Icons.star_rounded : Icons.star_border_rounded,
                          color: i < found
                              ? AppSemanticColors.goldenAmber
                              : AppSemanticColors.slateBorder,
                          size: isCompact ? 24 : 30,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: isCompact ? 14 : 20),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: q.choices.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            crossAxisSpacing: gap,
            mainAxisSpacing: gap,
            childAspectRatio: isCompact ? 1.12 : (isWide ? 1.25 : 1.15),
          ),
          itemBuilder: (context, index) {
            final c = q.choices[index];
            final isFound = _foundTargetIds.contains(c.id);
            final isWrong = _wrongChoiceIds.contains(c.id);

            return ToyBlockChoiceTile(
              label: c.label,
              isSelectedCorrect: isFound,
              isSelectedWrong: isWrong,
              accent: PlayfulPalette.blockColorForIndex(index),
              compact: isCompact,
              isWide: isWide,
              showStarBadge: isFound,
              onTap: () => _handleMultiFindTap(c),
            );
          },
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // 2. صل الحرف بالدائرة المركزية (ميدالية ذهبية + بطاقات لمسية ملونة)
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildCircleMatch(
    BuildContext context,
    GeneratedQuestion q,
    double maxW,
    bool isCompact,
    bool isWide,
  ) {
    final totalTargets = q.choices.where((c) => c.isCorrect).length;
    final found = _foundTargetIds.length;
    final centerSize = isCompact ? 92.0 : (isWide ? 136.0 : 112.0);
    final thumbSize = isCompact ? 76.0 : (isWide ? 124.0 : 94.0);

    return Column(
      children: [
        Juicy3DCard(
          color: Colors.white,
          borderColor: q.accentColor.withValues(alpha: 0.45),
          lipColor: q.accentColor.withValues(alpha: 0.25),
          radius: 28,
          lipDepth: 6,
          padding: EdgeInsets.all(isCompact ? 14 : 22),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (q.imagePath != null && q.imageCropRect != null) ...[
                CroppedIllustrationBox(
                  imagePath: q.imagePath!,
                  cropRect: q.imageCropRect!,
                  width: thumbSize,
                  height: thumbSize,
                  borderRadius: 20,
                  borderColor: q.accentColor.withValues(alpha: 0.25),
                ),
                SizedBox(width: isCompact ? 12 : 24),
              ],
              Container(
                width: centerSize,
                height: centerSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      q.accentColor.withValues(alpha: 0.18),
                      q.accentColor.withValues(alpha: 0.06),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(color: q.accentColor, width: 4),
                  boxShadow: [
                    BoxShadow(
                      color: q.accentColor.withValues(alpha: 0.2),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Text(
                      q.displayPrompt ?? q.letter,
                      style: TextStyle(
                        fontFamily: 'NotoNaskhArabic',
                        fontSize: isCompact ? 42 : (isWide ? 64 : 52),
                        fontWeight: FontWeight.w900,
                        color: q.accentColor,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: isCompact ? 10 : 22),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (q.secondaryPrompt != null)
                      Text(
                        q.secondaryPrompt!,
                        style: TextStyle(
                          fontFamily: 'NotoNaskhArabic',
                          fontSize: context.scaledFont(19, min: 15, max: 25),
                          fontWeight: FontWeight.w900,
                          color: PlayfulPalette.ink,
                        ),
                      ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      children: List.generate(
                        totalTargets,
                        (i) => Container(
                          width: isCompact ? 26 : 32,
                          height: isCompact ? 26 : 32,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i < found
                                ? PlayfulPalette.emerald
                                : AppSemanticColors.slateChipBg,
                            border: Border.all(
                              color: i < found
                                  ? PlayfulPalette.emeraldDeep
                                  : q.accentColor,
                              width: 2,
                            ),
                          ),
                          child: Icon(
                            i < found ? Icons.star_rounded : Icons.circle_outlined,
                            size: isCompact ? 16 : 19,
                            color: i < found
                                ? Colors.white
                                : q.accentColor.withValues(alpha: 0.45),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: isCompact ? 14 : 20),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: q.choices.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: isCompact ? 8 : 14,
            mainAxisSpacing: isCompact ? 8 : 14,
            childAspectRatio: isCompact ? 1.0 : 1.18,
          ),
          itemBuilder: (context, index) {
            final c = q.choices[index];
            final isFound = _foundTargetIds.contains(c.id);
            final isWrong = _wrongChoiceIds.contains(c.id);
            return ToyBlockChoiceTile(
              label: c.label,
              isSelectedCorrect: isFound,
              isSelectedWrong: isWrong,
              accent: PlayfulPalette.blockColorForIndex(index),
              compact: isCompact,
              isWide: isWide,
              showStarBadge: isFound,
              onTap: () => _handleMultiFindTap(c),
            );
          },
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // 3. تحدّي الحروف المتشابهة والنقاط
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildSimilarSpot(
    BuildContext context,
    GeneratedQuestion q,
    double maxW,
    bool isCompact,
    bool isWide,
  ) {
    final imgSize = isCompact ? 82.0 : (isWide ? 148.0 : 108.0);
    return Column(
      children: [
        Juicy3DCard(
          color: const Color(0xFFF5F3FF),
          borderColor: PlayfulPalette.grape.withValues(alpha: 0.55),
          lipColor: PlayfulPalette.grape.withValues(alpha: 0.30),
          radius: 26,
          lipDepth: 6,
          padding: EdgeInsets.all(isCompact ? 14 : 22),
          child: Row(
            children: [
              if (q.imagePath != null && q.imageCropRect != null) ...[
                CroppedIllustrationBox(
                  imagePath: q.imagePath!,
                  cropRect: q.imageCropRect!,
                  width: imgSize,
                  height: imgSize,
                  borderRadius: 20,
                  borderColor: PlayfulPalette.grape.withValues(alpha: 0.3),
                ),
                SizedBox(width: isCompact ? 12 : 20),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: q.imagePath == null
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  children: [
                    Text(
                      q.displayPrompt ?? '',
                      textAlign: q.imagePath == null
                          ? TextAlign.center
                          : TextAlign.start,
                      style: TextStyle(
                        fontFamily: 'NotoNaskhArabic',
                        fontSize: context.scaledFont(19, min: 15, max: 26),
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF4C1D95),
                        height: 1.4,
                      ),
                    ),
                    if (q.secondaryPrompt != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          q.secondaryPrompt!,
                          style: TextStyle(
                            fontFamily: 'NotoNaskhArabic',
                            fontSize: context.scaledFont(16, min: 13, max: 20),
                            fontWeight: FontWeight.w800,
                            color: PlayfulPalette.grapeDeep,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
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
  // 4. اكتشف المختلف (Odd One Out)
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildOddOneOut(
    BuildContext context,
    GeneratedQuestion q,
    double maxW,
    bool isCompact,
    bool isWide,
  ) {
    final hasImages = q.choices.any((c) => c.imagePath != null);
    final gap = isCompact ? 10.0 : 16.0;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: q.choices.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isWide && !hasImages ? 4 : 2,
        crossAxisSpacing: gap,
        mainAxisSpacing: gap,
        childAspectRatio: hasImages
            ? (isCompact ? 0.94 : (isWide ? 1.15 : 1.02))
            : (isCompact ? 1.25 : 1.35),
      ),
      itemBuilder: (context, index) {
        final c = q.choices[index];
        final isCorrectSelected = _solved && c.isCorrect;
        final isWrong = _wrongChoiceIds.contains(c.id);
        final cardAccent = PlayfulPalette.blockColorForIndex(index);

        if (hasImages && c.imagePath != null && c.imageCropRect != null) {
          return GestureDetector(
            onTap: () => _handleSingleChoiceTap(c),
            child: Juicy3DCard(
              color: isCorrectSelected
                  ? const Color(0xFFDCFCE7)
                  : (isWrong ? AppSemanticColors.roseTint : Colors.white),
              borderColor: isCorrectSelected
                  ? PlayfulPalette.emerald
                  : (isWrong ? PlayfulPalette.coral : cardAccent.withValues(alpha: 0.6)),
              lipColor: isCorrectSelected
                  ? PlayfulPalette.emeraldDeep
                  : (isWrong ? PlayfulPalette.coralDeep : cardAccent.withValues(alpha: 0.35)),
              radius: 24,
              lipDepth: 5,
              padding: EdgeInsets.all(isCompact ? 8 : 14),
              child: Column(
                children: [
                  Expanded(
                    child: CroppedIllustrationBox(
                      imagePath: c.imagePath!,
                      cropRect: c.imageCropRect!,
                      width: double.infinity,
                      borderRadius: 16,
                      borderColor: Colors.transparent,
                    ),
                  ),
                  const SizedBox(height: 8),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      c.label,
                      maxLines: 1,
                      style: TextStyle(
                        fontFamily: 'NotoNaskhArabic',
                        fontSize: context.scaledFont(17, min: 14, max: 22),
                        fontWeight: FontWeight.w900,
                        color: PlayfulPalette.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return ToyBlockChoiceTile(
          label: c.label,
          isSelectedCorrect: isCorrectSelected,
          isSelectedWrong: isWrong,
          accent: cardAccent,
          compact: isCompact,
          isWide: isWide,
          onTap: () => _handleSingleChoiceTap(c),
        );
      },
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // 5. الشكل المتصل والمنفصل
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildChooseForm(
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
                  width: isCompact ? 90 : (isWide ? 156 : 118),
                  height: isCompact ? 90 : (isWide ? 156 : 118),
                  borderRadius: 20,
                  borderColor: q.accentColor.withValues(alpha: 0.25),
                ),
                const SizedBox(height: 14),
              ],
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  q.displayPrompt ?? '',
                  style: TextStyle(
                    fontFamily: 'NotoNaskhArabic',
                    fontSize: context.scaledFont(38, min: 26, max: 52),
                    fontWeight: FontWeight.w900,
                    color: PlayfulPalette.ink,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              if (_solved && q.secondaryPrompt != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: PlayfulPalette.emerald.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'الْكَلِمَةُ الصَّحِيحَةُ: ${q.secondaryPrompt}',
                    style: TextStyle(
                      fontFamily: 'NotoNaskhArabic',
                      fontSize: context.scaledFont(16, min: 13.5, max: 21),
                      fontWeight: FontWeight.w900,
                      color: PlayfulPalette.emeraldDeep,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        SizedBox(height: isCompact ? 14 : 22),
        _buildSingleChoiceGrid(context, q, isCompact: isCompact, isWide: isWide),
      ],
    );
  }

}
