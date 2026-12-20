part of 'unified_kiwii_writing_station.dart';

extension _UnifiedKiwiiWritingViews on _UnifiedKiwiiWritingStationState {
  Widget _buildPositionTabs(Color accent) {
    return Row(
      children: List.generate(_profile.positions.length, (i) {
        final item = _profile.positions[i];
        final isSelected = i == _selectedPosIndex;
        final isDone = _completedPositions.contains(item.position) ||
            (item.altPosition != null && _completedPositions.contains(item.altPosition));
        final tabGlyph = item.position == 'end' && item.altDisplayForm != null
            ? '${item.displayForm} / ${item.altDisplayForm}'
            : item.displayForm;

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              left: i == _profile.positions.length - 1 ? 0 : 6,
            ),
            child: Material(
              color: isSelected
                  ? accent
                  : (isDone ? AppSemanticColors.emeraldTint : Colors.white),
              borderRadius: BorderRadius.circular(18),
              elevation: isSelected ? 3 : 0,
              shadowColor: accent.withValues(alpha: 0.35),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => _onSelectPosition(i),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isSelected
                          ? accent
                          : (isDone
                              ? AppSemanticColors.emeraldAccent
                              : AppSemanticColors.slateDivider),
                      width: isSelected ? 2.0 : 1.4,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              tabGlyph,
                              maxLines: 1,
                              style: TextStyle(
                                fontFamily: 'NotoNaskhArabic',
                                fontSize: 21,
                                fontWeight: FontWeight.w900,
                                color: isSelected ? Colors.white : _UnifiedKiwiiWritingStationState._navyTitle,
                                height: 1.05,
                              ),
                            ),
                            if (isDone) ...[
                              const SizedBox(width: 3),
                              Icon(
                                Icons.check_circle_rounded,
                                size: 14,
                                color: isSelected ? Colors.white : AppSemanticColors.emeraldAccent,
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          item.shortLabel,
                          maxLines: 1,
                          style: TextStyle(
                            fontFamily: 'NotoNaskhArabic',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? Colors.white.withValues(alpha: 0.95)
                                : AppSemanticColors.slateMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  /// تخطيط التابلت والشاشات العريضة (مطابق لتكوين ا.jpg و م.jpg: كلمتان يمين + الحرف بالمنتصف + كلمتان يسار)
  Widget _buildWideWorksheetBody(TracingPositionItem pos, Color accent) {
    final words = _profile.words;
    final activePos = _activePositionCode(pos);
    final activeWord = _activeExampleWord(pos);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // العمود الأيمن: كلمتان مصوّرتان ناطقتان
        Expanded(
          flex: 25,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (words.isNotEmpty) _buildWordSticker(0, words[0], accent, imageHeight: 112),
              const SizedBox(height: 16),
              if (words.length > 1) _buildWordSticker(1, words[1], accent, imageHeight: 112),
            ],
          ),
        ),
        const SizedBox(width: 12),

        // المنتصف: لوحة التتبع الفيكتورية البيضاء بحجم كبير ومريح للطفل
        Expanded(
          flex: 50,
          child: ArabicLetterTracingCanvas(
            key: ValueKey('kiwii_${_profile.letterChar}_$activePos'),
            letterChar: _profile.letterChar,
            position: activePos,
            exampleWord: activeWord,
            primaryColor: accent,
            compactChrome: true,
            onComplete: () => _onPositionCompleted(activePos),
          ),
        ),
        const SizedBox(width: 12),

        // العمود الأيسر: الكلمتان المصوّرتان الأخريان
        Expanded(
          flex: 25,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (words.length > 2) _buildWordSticker(2, words[2], accent, imageHeight: 112),
              const SizedBox(height: 16),
              if (words.length > 3) _buildWordSticker(3, words[3], accent, imageHeight: 112),
            ],
          ),
        ),
      ],
    );
  }

  /// تخطيط الهاتف (لوحة تتبع واسعة بالمنتصف + الكلمات الـ 4 أسفلها داخل نفس البطاقة البيضاء)
  Widget _buildCompactWorksheetBody(TracingPositionItem pos, Color accent) {
    final words = _profile.words;
    final activePos = _activePositionCode(pos);
    final activeWord = _activeExampleWord(pos);
    return Column(
      children: [
        ArabicLetterTracingCanvas(
          key: ValueKey('kiwii_${_profile.letterChar}_$activePos'),
          letterChar: _profile.letterChar,
          position: activePos,
          exampleWord: activeWord,
          primaryColor: accent,
          compactChrome: true,
          onComplete: () => _onPositionCompleted(activePos),
        ),
        const SizedBox(height: 14),
        const Divider(height: 1, color: AppSemanticColors.slateChipBg),
        const SizedBox(height: 12),
        Row(
          children: List.generate(words.length, (i) {
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(left: i == words.length - 1 ? 0 : 6),
                child: _buildWordSticker(i, words[i], accent, imageHeight: 68, compact: true),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildWordSticker(
    int idx,
    TracingWordIllustration item,
    Color accent, {
    required double imageHeight,
    bool compact = false,
  }) {
    final isPlaying = _activeWordIndex == idx;
    return AnimatedScale(
      scale: isPlaying ? 1.06 : 1.0,
      duration: const Duration(milliseconds: 180),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => _onTapWord(idx, item),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 4 : 8,
              vertical: compact ? 6 : 8,
            ),
            decoration: BoxDecoration(
              color: isPlaying ? accent.withValues(alpha: 0.06) : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isPlaying ? accent : Colors.transparent,
                width: 1.8,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: imageHeight,
                  width: double.infinity,
                  child: CroppedWhiteIllustration(
                    imagePath: item.imagePath,
                    cropRect: item.cropRect,
                  ),
                ),
                SizedBox(height: compact ? 4 : 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        item.word,
                        maxLines: 1,
                        style: TextStyle(
                          fontFamily: 'NotoNaskhArabic',
                          fontSize: compact ? 13.5 : 19,
                          fontWeight: FontWeight.w900,
                          color: accent,
                          height: 1.15,
                        ),
                      ),
                      if (!compact) ...[
                        const SizedBox(width: 4),
                        Icon(
                          Icons.volume_up_rounded,
                          size: 15,
                          color: accent.withValues(alpha: isPlaying ? 1.0 : 0.55),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar(Color accent) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppSemanticColors.slateDivider)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: ElevatedButton(
                onPressed: () {
                  AudioService.instance.stop();
                  widget.onPrevious();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppSemanticColors.slateChipBg,
                  foregroundColor: AppColors.textPrimaryDay,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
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
            // مؤشر التقدم في المواضع الـ 4
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${_completedPositions.length} / 4',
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
                onPressed: () {
                  AudioService.instance.stop();
                  widget.onNext();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                child: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'كَلِمَاتُ الْحَرْفِ',
                        maxLines: 1,
                        style: TextStyle(fontFamily: 'NotoNaskhArabic', fontWeight: FontWeight.bold),
                      ),
                      SizedBox(width: 5),
                      Icon(Icons.arrow_forward_ios_rounded, size: 15),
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
