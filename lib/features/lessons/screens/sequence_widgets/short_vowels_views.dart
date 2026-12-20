part of 'short_vowels_sequence_widget.dart';

extension _ShortVowelsViews on _ShortVowelsSequenceWidgetState {
  Widget _buildView(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        children: [
          // ─── 1. Header ────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primaryDay,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      'الْحَرَكَاتُ الْقَصِيرَةُ — ${_harakat[_currentPage]['label']}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'NotoNaskhArabic',
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.volume_up_rounded, color: AppColors.primaryDay, size: 28),
                  onPressed: () => _playRuleAudio(_harakat[_currentPage]),
                ),
              ],
            ),
          ),

          // ─── 2. PageView of harakat ───────────────────────────────────────
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (index) {
                _applyState(() {
                  _currentPage = index;
                  _exampleIndex[index] = 0;
                });
                _playRuleAudio(_harakat[index]);
              },
              itemCount: _harakat.length,
              itemBuilder: (context, pageIdx) {
                final h = _harakat[pageIdx];
                final color = h['color'] as Color;
                final examples = h['examples'] as List<Map<String, dynamic>>;
                final currentEx = _exampleIndex[pageIdx] ?? 0;
                final ex = examples[currentEx];

                final isTablet = MediaQuery.sizeOf(context).width > 600;

                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: isTablet ? 540 : double.infinity),
                      child: Column(
                        children: [
                          // ── 1. بطاقة الحركة والقاعدة ──────────────────────────
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: color.withValues(alpha: 0.3), width: 2),
                            ),
                            child: Row(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    HapticFeedback.lightImpact();
                                    final va = h['vowelAudio'] as String?;
                                    if (va != null) {
                                      _playExampleAudio(va);
                                    } else {
                                      _playRuleAudio(h);
                                    }
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: color.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Text(
                                      h['vowelMark'] as String,
                                      style: TextStyle(
                                        fontFamily: 'NotoNaskhArabic',
                                        fontSize: 42,
                                        fontWeight: FontWeight.w900,
                                        color: color,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      HapticFeedback.lightImpact();
                                      _playRuleAudio(h);
                                    },
                                    child: Text(
                                      h['explanation'] as String,
                                      style: const TextStyle(
                                        fontFamily: 'NotoNaskhArabic',
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textPrimaryDay,
                                        height: 1.3,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 12),

                          // ── 2. أزرار اختيار الأمثلة التفاعلية الكبيرة ────────
                          if (examples.length > 1)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    for (int i = 0; i < examples.length; i++)
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 4),
                                        child: InkWell(
                                          onTap: () {
                                            _applyState(() => _exampleIndex[pageIdx] = i);
                                            _playExampleAudio(examples[i]['audio'] as String);
                                          },
                                          borderRadius: BorderRadius.circular(20),
                                          child: AnimatedContainer(
                                            duration: const Duration(milliseconds: 200),
                                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                            decoration: BoxDecoration(
                                              color: currentEx == i ? color : Colors.white,
                                              borderRadius: BorderRadius.circular(20),
                                              border: Border.all(
                                                color: color.withValues(alpha: currentEx == i ? 1.0 : 0.4),
                                                width: 2,
                                              ),
                                              boxShadow: currentEx == i
                                                  ? [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 3))]
                                                  : const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 1))],
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  examples[i]['word'] as String,
                                                  style: TextStyle(
                                                    fontFamily: 'NotoNaskhArabic',
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.bold,
                                                    color: currentEx == i ? Colors.white : color,
                                                  ),
                                                ),
                                                if ((examples[i]['position'] as String).isNotEmpty) ...[
                                                  const SizedBox(width: 6),
                                                  Text(
                                                    '(${examples[i]['position']})',
                                                    style: TextStyle(
                                                      fontFamily: 'NotoNaskhArabic',
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.w600,
                                                      color: currentEx == i ? Colors.white.withValues(alpha: 0.9) : Colors.grey.shade600,
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),

                          // ── 3. بطاقة المثال مع المشهد الأصلي بالكامل ──────────
                          GestureDetector(
                            onTap: () => _playExampleAudio(ex['audio'] as String),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: color.withValues(alpha: 0.4), width: 2),
                                boxShadow: const [
                                  BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 3))
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // عنوان الكلمة وموضع الحرف
                                  Row(
                                    children: [
                                      Text(
                                        ex['word'] as String,
                                        style: TextStyle(
                                          fontFamily: 'NotoNaskhArabic',
                                          fontSize: 34,
                                          fontWeight: FontWeight.w900,
                                          color: color,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      if ((ex['position'] as String).isNotEmpty)
                                        Flexible(
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: color.withValues(alpha: 0.12),
                                              borderRadius: BorderRadius.circular(20),
                                            ),
                                            child: Text(
                                              ex['position'] as String,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontFamily: 'NotoNaskhArabic',
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                                color: color,
                                              ),
                                            ),
                                          ),
                                        ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: color.withValues(alpha: 0.1),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(Icons.volume_up_rounded, color: color, size: 28),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 8),

                                  // المشهد الأصلي الكامل بدون أي قص (نسبة 4:3 واضحة وكاملة)
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(16),
                                    child: AspectRatio(
                                      aspectRatio: 4 / 3,
                                      child: Container(
                                        color: Colors.grey.shade100,
                                        child: FaseehAssetImage(
                                          ex['image'] as String,
                                          fit: BoxFit.contain,
                                          errorBuilder: (_, __, ___) => Container(
                                            color: Colors.grey.shade100,
                                            child: const Icon(Icons.image, size: 48, color: Colors.grey),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 8),

                                  const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.touch_app_rounded, size: 16, color: Colors.grey),
                                      SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          'اضْغَطْ لِسَمَاعِ نُطْقِ الْكَلِمَةِ',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(fontFamily: 'NotoNaskhArabic', fontSize: 13, fontWeight: FontWeight.bold, color: Colors.grey),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          // ── 4. أزرار التنقل بين الأمثلة بأزرار كبيرة مريحة ────
                          if (examples.length > 1)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      final newIdx = currentEx > 0 ? currentEx - 1 : examples.length - 1;
                                      _applyState(() => _exampleIndex[pageIdx] = newIdx);
                                      _playExampleAudio(examples[newIdx]['audio'] as String);
                                    },
                                    icon: const Icon(Icons.arrow_back_ios_rounded, size: 18),
                                    label: const Text(
                                      'المثال السابق',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(fontFamily: 'NotoNaskhArabic', fontWeight: FontWeight.bold, fontSize: 14),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: color,
                                      foregroundColor: Colors.white,
                                      elevation: 2,
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        for (int i = 0; i < examples.length; i++)
                                          AnimatedContainer(
                                            duration: const Duration(milliseconds: 200),
                                            margin: const EdgeInsets.symmetric(horizontal: 4),
                                            width: currentEx == i ? 24 : 10,
                                            height: 10,
                                            decoration: BoxDecoration(
                                              color: currentEx == i ? color : Colors.grey.shade300,
                                              borderRadius: BorderRadius.circular(5),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      final newIdx = currentEx < examples.length - 1 ? currentEx + 1 : 0;
                                      _applyState(() => _exampleIndex[pageIdx] = newIdx);
                                      _playExampleAudio(examples[newIdx]['audio'] as String);
                                    },
                                    label: const Text(
                                      'المثال التالي',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(fontFamily: 'NotoNaskhArabic', fontWeight: FontWeight.bold, fontSize: 14),
                                    ),
                                    icon: const Icon(Icons.arrow_forward_ios_rounded, size: 18),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: color,
                                      foregroundColor: Colors.white,
                                      elevation: 2,
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // ─── 3. Haraka navigation ─────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton.icon(
                  onPressed: _previousPage,
                  icon: const Icon(Icons.arrow_back_ios_rounded, size: 18),
                  label: const Text('السابق',
                      style: TextStyle(fontFamily: 'NotoNaskhArabic', fontSize: 15, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryDay,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 4,
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(
                        _harakat.length,
                        (i) => AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: _currentPage == i ? 22 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _currentPage == i ? AppColors.primaryDay : Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: ElevatedButton.icon(
                    onPressed: _nextPage,
                    label: Text(
                      _currentPage == _harakat.length - 1 ? 'التالي: الْمُدُود' : 'التالي',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontFamily: 'NotoNaskhArabic', fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    icon: const Icon(Icons.arrow_forward_ios_rounded, size: 18),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryDay,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
