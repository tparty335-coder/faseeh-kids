part of 'universal_madd_station.dart';

extension _UniversalMaddIntroView on _ManifestMaddViewState {
  /// شاشة الشرح التفاعلي لمفهوم المد + حروفه الثلاثة + بطاقات الأمثلة المصوّرة
  Widget _buildIntroView(List<MaddItem> items, bool isWide) {
    final isIntroPlaying = _playingTag == 'intro';
    final letterDisplay = widget.spec.letterChar == 'ه' ? 'هـ' : widget.spec.letterChar;

    return Column(
      key: const ValueKey('madd_intro_view'),
      children: [
        // ── بطاقة تعريف المد وحروفه الثلاثة ──
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(isWide ? 22 : 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: _ManifestMaddViewState._introColor.withValues(alpha: 0.22), width: 2),
            boxShadow: [
              BoxShadow(
                color: _ManifestMaddViewState._introColor.withValues(alpha: 0.08),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _ManifestMaddViewState._introColor.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.auto_stories_rounded, color: _ManifestMaddViewState._introColor, size: 26),
                  ),
                  const SizedBox(width: 10),
                  const Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'مَا هُوَ الْمَدُّ؟',
                        style: TextStyle(
                          fontFamily: 'NotoNaskhArabic',
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: _ManifestMaddViewState._navy,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text(
                'الْمَدُّ هُوَ إِطَالَةُ زَمَنِ صَوْتِ الْحَرَكَةِ (الْفَتْحَةِ أَوِ الضَّمَّةِ أَوِ الْكَسْرَةِ) إِلَى الضِّعْفِ أَوْ أَكْثَرَ.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'NotoNaskhArabic',
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                  color: AppSemanticColors.slateBody,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 14),

              // حروف المد الثلاثة (ا، و، ي) بوضوح بصري جذاب
              Row(
                children: List.generate(3, (i) {
                  final col = _ManifestMaddViewState._maddColors[i];
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(left: i == 2 ? 0 : 8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () {
                          if (i < items.length) _selectTab(i + 1);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                          decoration: BoxDecoration(
                            color: col.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: col.withValues(alpha: 0.30), width: 1.5),
                          ),
                          child: Column(
                            children: [
                              Text(
                                _ManifestMaddViewState._maddLetters[i],
                                style: TextStyle(
                                  fontFamily: 'NotoNaskhArabic',
                                  fontSize: isWide ? 32 : 26,
                                  fontWeight: FontWeight.w900,
                                  color: col,
                                  height: 1.05,
                                ),
                              ),
                              const SizedBox(height: 2),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  _ManifestMaddViewState._maddShortLabels[i],
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontFamily: 'NotoNaskhArabic',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: col,
                                  ),
                                ),
                              ),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'قَبْلَهُ ${_ManifestMaddViewState._maddShortVowelNames[i]}',
                                  maxLines: 1,
                                  style: const TextStyle(
                                    fontFamily: 'NotoNaskhArabic',
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppSemanticColors.slateMuted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 16),

              ElevatedButton(
                onPressed: _playIntro,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isIntroPlaying ? const Color(0xFF5B21B6) : _ManifestMaddViewState._introColor,
                  foregroundColor: Colors.white,
                  elevation: 2,
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isIntroPlaying ? Icons.graphic_eq_rounded : Icons.play_circle_rounded,
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'اسْتَمِعْ لِشَرْحِ الْمَدِّ كَامِلاً',
                        style: TextStyle(
                          fontFamily: 'NotoNaskhArabic',
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        if (items.isNotEmpty) ...[
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.auto_awesome_rounded, color: AppSemanticColors.goldenAmber, size: 22),
              const SizedBox(width: 6),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'أَمْثِلَةُ الْمَدِّ مَعَ حَرْفِ ($letterDisplay)',
                    style: const TextStyle(
                      fontFamily: 'NotoNaskhArabic',
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: _ManifestMaddViewState._navy,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(items.length, (i) {
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(left: i == items.length - 1 ? 0 : 12),
                    child: _buildIntroExampleTile(items[i], i, compact: false),
                  ),
                );
              }),
            )
          else
            Column(
              children: List.generate(items.length, (i) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _buildIntroExampleTile(items[i], i, compact: true),
                );
              }),
            ),
        ],
      ],
    );
  }

  Widget _buildIntroExampleTile(MaddItem item, int idx, {required bool compact}) {
    final col = item.accentColor ?? _ManifestMaddViewState._maddColors[idx % _ManifestMaddViewState._maddColors.length];
    final shortGlyph = _shortVowelDisplay(idx);
    final maddLetter = _ManifestMaddViewState._maddLetters[idx % 3];
    final isPlaying = _playingTag == 'preview_$idx';

    if (compact) {
      return Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        elevation: 1,
        shadowColor: col.withValues(alpha: 0.16),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => _selectTab(idx + 1),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: col.withValues(alpha: 0.28), width: 1.8),
            ),
            child: Row(
              children: [
                if (item.imagePath.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: 82,
                      height: 82,
                      color: const Color(0xFFFFF7E8),
                      child: MaddIllustration(
                        imagePath: item.imagePath,
                        cropRect: item.imageCropRect,
                      ),
                    ),
                  ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: col.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '$shortGlyph  +  $maddLetter  =  ${item.displayChar}',
                            style: TextStyle(
                              fontFamily: 'NotoNaskhArabic',
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: col,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (item.exampleWord != null && item.exampleWord!.isNotEmpty)
                        HighlightedMaddWord(
                          word: item.exampleWord!,
                          maddSegment: item.displayChar,
                          highlightColor: col,
                          fontSize: 24,
                        ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _play(item.audioPath, tag: 'preview_$idx'),
                  icon: Icon(
                    isPlaying ? Icons.graphic_eq_rounded : Icons.volume_up_rounded,
                    color: col,
                    size: 26,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      elevation: 2,
      shadowColor: col.withValues(alpha: 0.14),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => _selectTab(idx + 1),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: col.withValues(alpha: 0.28), width: 1.8),
          ),
          child: Column(
            children: [
              // معادلة المد المختصرة (سَ + ا = سَا)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: col.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$shortGlyph  +  $maddLetter  =  ${item.displayChar}',
                    style: TextStyle(
                      fontFamily: 'NotoNaskhArabic',
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: col,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // الصورة النقية
              if (item.imagePath.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    height: 138,
                    width: double.infinity,
                    color: const Color(0xFFFFF7E8),
                    child: MaddIllustration(
                      imagePath: item.imagePath,
                      cropRect: item.imageCropRect,
                    ),
                  ),
                ),
              const SizedBox(height: 10),

              if (item.exampleWord != null && item.exampleWord!.isNotEmpty)
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: HighlightedMaddWord(
                    word: item.exampleWord!,
                    maddSegment: item.displayChar,
                    highlightColor: col,
                    fontSize: 28,
                  ),
                ),
              const SizedBox(height: 4),
              Text(
                _ManifestMaddViewState._maddFullNames[idx % 3],
                style: const TextStyle(
                  fontFamily: 'NotoNaskhArabic',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppSemanticColors.slateTextMuted,
                ),
              ),
              const SizedBox(height: 10),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => _play(item.audioPath, tag: 'preview_$idx'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: col,
                    side: BorderSide(color: col.withValues(alpha: 0.5), width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isPlaying ? Icons.graphic_eq_rounded : Icons.volume_up_rounded,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'اسْتَمِعْ (${item.displayChar})',
                          style: const TextStyle(
                            fontFamily: 'NotoNaskhArabic',
                            fontWeight: FontWeight.w800,
                            fontSize: 13.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

}
