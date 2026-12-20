part of 'universal_madd_station.dart';

extension _UniversalMaddShowcaseView on _ManifestMaddViewState {
  /// شاشة التفصيل التفاعلي لكل نوع مد (مع مقارنة الحركة القصيرة مقابل المد الطويل)
  Widget _buildItemShowcase(MaddItem item, int idx, bool isWide) {
    final accent = item.accentColor ?? _ManifestMaddViewState._maddColors[idx % _ManifestMaddViewState._maddColors.length];
    final shortGlyph = _shortVowelDisplay(idx);
    final maddLetter = _ManifestMaddViewState._maddLetters[idx % 3];
    final maddTitle = _ManifestMaddViewState._maddFullNames[idx % 3];
    final isShortPlaying = _playingTag == 'short_$idx';
    final isMaddPlaying = _playingTag == 'madd_$idx';
    final isWordPlaying = _playingTag == 'word_$idx';

    return Column(
      key: ValueKey('madd_item_$idx'),
      children: [
        // ── 1. شريط المقارنة الصوتية البصرية: حركة قصيرة + حرف المد = مد طويل ──
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 22 : 12,
            vertical: isWide ? 16 : 12,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: accent.withValues(alpha: 0.26), width: 1.8),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.08),
                blurRadius: 16,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            children: [
              const Text(
                'اضْغَطْ لِتُقَارِنَ بَيْنَ الصَّوْتِ الْقَصِيرِ وَالطَّوِيلِ:',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'NotoNaskhArabic',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: AppSemanticColors.slateMuted,
                ),
              ),
              const SizedBox(height: 10),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // الحركة القصيرة (قابلة للمس والنطق!)
                    _buildSoundTile(
                      glyph: shortGlyph,
                      caption: 'حَرَكَةٌ قَصِيرَةٌ',
                      color: AppSemanticColors.slateMuted,
                      highlighted: isShortPlaying,
                      onTap: () => _play(_shortVowelAudioPath(idx), tag: 'short_$idx'),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        '+',
                        style: TextStyle(
                          fontFamily: 'NotoNaskhArabic',
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: AppSemanticColors.slateHint,
                        ),
                      ),
                    ),
                    // حرف المد
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppSemanticColors.slateChipBg,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppSemanticColors.slateBorder, width: 1.5),
                      ),
                      child: Column(
                        children: [
                          Text(
                            maddLetter,
                            style: TextStyle(
                              fontFamily: 'NotoNaskhArabic',
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              color: accent,
                              height: 1.1,
                            ),
                          ),
                          const Text(
                            'حَرْفُ الْمَدِّ',
                            style: TextStyle(
                              fontFamily: 'NotoNaskhArabic',
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppSemanticColors.slateTextMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        '=',
                        style: TextStyle(
                          fontFamily: 'NotoNaskhArabic',
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: AppSemanticColors.slateHint,
                        ),
                      ),
                    ),
                    // المد الطويل (قابل للمس والنطق!)
                    _buildSoundTile(
                      glyph: item.displayChar,
                      caption: 'مَدٌّ طَوِيلٌ',
                      color: accent,
                      highlighted: isMaddPlaying,
                      emphasized: true,
                      onTap: () => _play(item.audioPath, tag: 'madd_$idx'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // ── 2. بطاقة المثال المصوّر الكبيرة ──
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(isWide ? 22 : 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: accent.withValues(alpha: 0.28), width: 2),
            boxShadow: [
              BoxShadow(
                color: AppSemanticColors.slateTitle.withValues(alpha: 0.06),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (item.imagePath.isNotEmpty) ...[
                      Expanded(
                        flex: 46,
                        child: _buildHeroIllustration(item, accent, height: 248),
                      ),
                      const SizedBox(width: 22),
                    ],
                    Expanded(
                      flex: 54,
                      child: _buildHeroDetails(
                        item: item,
                        idx: idx,
                        accent: accent,
                        maddTitle: maddTitle,
                        isMaddPlaying: isMaddPlaying,
                        isWordPlaying: isWordPlaying,
                      ),
                    ),
                  ],
                )
              : Column(
                  children: [
                    if (item.imagePath.isNotEmpty) ...[
                      _buildHeroIllustration(item, accent, height: 196),
                      const SizedBox(height: 16),
                    ],
                    _buildHeroDetails(
                      item: item,
                      idx: idx,
                      accent: accent,
                      maddTitle: maddTitle,
                      isMaddPlaying: isMaddPlaying,
                      isWordPlaying: isWordPlaying,
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildSoundTile({
    required String glyph,
    required String caption,
    required Color color,
    required bool highlighted,
    bool emphasized = false,
    required VoidCallback onTap,
  }) {
    return Material(
      color: emphasized
          ? (highlighted ? color : color.withValues(alpha: 0.14))
          : (highlighted ? color.withValues(alpha: 0.18) : AppSemanticColors.slateSurface),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: emphasized ? 22 : 16,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: emphasized ? color : color.withValues(alpha: 0.35),
              width: emphasized ? 2.2 : 1.5,
            ),
          ),
          child: Column(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    glyph,
                    style: TextStyle(
                      fontFamily: 'NotoNaskhArabic',
                      fontSize: emphasized ? 36 : 32,
                      fontWeight: FontWeight.w900,
                      color: emphasized && highlighted ? Colors.white : color,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Icon(
                    highlighted ? Icons.graphic_eq_rounded : Icons.volume_up_rounded,
                    size: 18,
                    color: emphasized && highlighted ? Colors.white : color,
                  ),
                ],
              ),
              Text(
                caption,
                style: TextStyle(
                  fontFamily: 'NotoNaskhArabic',
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: emphasized && highlighted
                      ? Colors.white.withValues(alpha: 0.92)
                      : AppSemanticColors.slateTextMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroIllustration(MaddItem item, Color accent, {required double height}) {
    return GestureDetector(
      onTap: () => _play(
        (item.wordAudioPath != null && item.wordAudioPath!.isNotEmpty)
            ? item.wordAudioPath!
            : item.audioPath,
        tag: 'word_${_selected - 1}',
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Container(
          height: height,
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFFFFF7E8),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: accent.withValues(alpha: 0.25), width: 2),
          ),
          child: MaddIllustration(
            imagePath: item.imagePath,
            cropRect: item.imageCropRect,
          ),
        ),
      ),
    );
  }

  Widget _buildHeroDetails({
    required MaddItem item,
    required int idx,
    required Color accent,
    required String maddTitle,
    required bool isMaddPlaying,
    required bool isWordPlaying,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(
            maddTitle,
            style: TextStyle(
              fontFamily: 'NotoNaskhArabic',
              fontSize: 14.5,
              fontWeight: FontWeight.w900,
              color: accent,
            ),
          ),
        ),
        const SizedBox(height: 12),

        if (item.exampleWord != null && item.exampleWord!.isNotEmpty)
          FittedBox(
            fit: BoxFit.scaleDown,
            child: HighlightedMaddWord(
              word: item.exampleWord!,
              maddSegment: item.displayChar,
              highlightColor: accent,
              fontSize: 46,
            ),
          ),
        const SizedBox(height: 10),

        if (item.explanation != null && item.explanation!.isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppSemanticColors.slateSurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppSemanticColors.slateDivider),
            ),
            child: Text(
              item.explanation!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'NotoNaskhArabic',
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppSemanticColors.slateBody,
                height: 1.5,
              ),
            ),
          ),
        const SizedBox(height: 16),

        Wrap(
          spacing: 10,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () => _play(item.audioPath, tag: 'madd_$idx'),
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.white,
                elevation: 1,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isMaddPlaying ? Icons.graphic_eq_rounded : Icons.volume_up_rounded,
                      size: 20,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'اسْتَمِعْ لِلْمَدِّ (${item.displayChar})',
                      style: const TextStyle(
                        fontFamily: 'NotoNaskhArabic',
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (item.wordAudioPath != null && item.wordAudioPath!.isNotEmpty)
              OutlinedButton(
                onPressed: () => _play(item.wordAudioPath!, tag: 'word_$idx'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: accent,
                  side: BorderSide(color: accent, width: 1.8),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isWordPlaying
                            ? Icons.graphic_eq_rounded
                            : Icons.record_voice_over_rounded,
                        size: 19,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        item.exampleWord ?? 'الْكَلِمَةُ',
                        style: const TextStyle(
                          fontFamily: 'NotoNaskhArabic',
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildBottomBar(int totalTabs, Color accent) {
    final isLastTab = _selected >= totalTabs - 1;
    final nextLabel = isLastTab
        ? 'الْكِتَابَةُ'
        : (_selected == 0 ? 'أَمْثِلَةُ الْمَدِّ' : 'الْمَدُّ التَّالِي');

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppSemanticColors.slateDivider)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: ElevatedButton(
                onPressed: _goPreviousStep,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppSemanticColors.slateChipBg,
                  foregroundColor: AppColors.textPrimaryDay,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                ),
                child: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.arrow_back_ios_rounded, size: 15),
                      SizedBox(width: 5),
                      Text(
                        'السَّابِقُ',
                        maxLines: 1,
                        style: TextStyle(fontFamily: 'NotoNaskhArabic', fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${_selected + 1} / $totalTabs',
                style: TextStyle(
                  fontFamily: 'NotoNaskhArabic',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w900,
                  color: accent,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: ElevatedButton(
                onPressed: _goNextStep,
                style: ElevatedButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        nextLabel,
                        maxLines: 1,
                        style: const TextStyle(fontFamily: 'NotoNaskhArabic', fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 5),
                      const Icon(Icons.arrow_forward_ios_rounded, size: 15),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
