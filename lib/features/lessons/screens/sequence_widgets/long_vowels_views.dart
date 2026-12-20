part of 'long_vowels_sequence_widget.dart';

extension _LongVowelsViews on _LongVowelsSequenceWidgetState {
  Widget _buildIntroPage(Map<String, dynamic> page, Color color) {
    // استخرج صفحات الأمثلة للعرض داخل المقدمة
    final examplePages = _pages.where((p) => p['type'] == 'example').toList();

    return Column(
      children: [
        // بطاقة التعريف
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: color.withValues(alpha: 0.35), width: 2),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.menu_book_rounded, color: color, size: 30),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      'مَا هُوَ الْمَدُّ؟',
                      style: TextStyle(
                        fontFamily: 'NotoNaskhArabic',
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                page['explanation'] as String,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'NotoNaskhArabic',
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimaryDay,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              // زر تشغيل الشرح الكامل
              GestureDetector(
                onTap: () => _playPageAudio(page),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.play_circle_rounded, color: color, size: 28),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'اضْغَطْ لِسَمَاعِ شَرْحِ الْمَدِّ كَامِلاً',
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
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // أنواع المد الثلاثة مع صورها — تظهر مرافقةً للشرح الصوتي
        Text(
          'وَالْمَدُّ ثَلاثَةُ أَنْوَاعٍ:',
          style: TextStyle(
            fontFamily: 'NotoNaskhArabic',
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
        const SizedBox(height: 10),

        ...examplePages.map((ex) {
          final exColor = ex['color'] as Color;
          final hasImage = ex.containsKey('imageFile');
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GestureDetector(
              onTap: () => _playPageAudio(ex),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: exColor.withValues(alpha: 0.4), width: 2),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 3)),
                  ],
                ),
                child: Row(
                  children: [
                    // صورة المثال
                    if (hasImage)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: SizedBox(
                          width: 88,
                          height: 72,
                          child: FaseehAssetImage(
                            ex['imageFile'] as String,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: exColor.withValues(alpha: 0.1),
                              child: Icon(Icons.image, color: exColor, size: 32),
                            ),
                          ),
                        ),
                      ),
                    if (hasImage) const SizedBox(width: 12),
                    // النص
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ex['label'] as String,
                            style: TextStyle(
                              fontFamily: 'NotoNaskhArabic',
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: exColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            ex['explanation'] as String,
                            style: const TextStyle(
                              fontFamily: 'NotoNaskhArabic',
                              fontSize: 13,
                              color: AppColors.textPrimaryDay,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            ex['exampleWord'] as String,
                            style: TextStyle(
                              fontFamily: 'NotoNaskhArabic',
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: exColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.volume_up_rounded, color: exColor.withValues(alpha: 0.8), size: 22),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  // ── بناء صفحة المثال الفردي للمد ──
  Widget _buildExamplePage(Map<String, dynamic> m, Color color) {
    return Column(
      children: [
        // بطاقة القاعدة وشكل المد
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: color.withValues(alpha: 0.35), width: 2),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  m['maddChar'] as String,
                  style: TextStyle(
                    fontFamily: 'NotoNaskhArabic',
                    fontSize: 48,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      m['label'] as String,
                      style: TextStyle(
                        fontFamily: 'NotoNaskhArabic',
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      m['explanation'] as String,
                      style: const TextStyle(
                        fontFamily: 'NotoNaskhArabic',
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimaryDay,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // بطاقة المثال المركزية الكبيرة
        GestureDetector(
          onTap: () => _playPageAudio(m),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: color.withValues(alpha: 0.4), width: 2),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 4)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'مِثَالٌ: ',
                      style: TextStyle(
                        fontFamily: 'NotoNaskhArabic',
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                    Flexible(
                      child: Text(
                        m['exampleWord'] as String,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'NotoNaskhArabic',
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                          color: color,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                if (m.containsKey('imageFile'))
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: AspectRatio(
                      aspectRatio: 4 / 3,
                      child: Container(
                        color: Colors.grey.shade100,
                        child: FaseehAssetImage(
                          m['imageFile'] as String,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => Container(
                            color: Colors.grey.shade100,
                            child: const Icon(Icons.image, size: 64, color: Colors.grey),
                          ),
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 12),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.volume_up_rounded, color: color, size: 24),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'اضْغَطْ لِسَمَاعِ نُطْقِ الْكَلِمَةِ',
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
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
