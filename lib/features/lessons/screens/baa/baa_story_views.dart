part of 'baa_story_station.dart';

extension _BaaStoryViews on _BaaStoryStationState {
  Widget _buildView(BuildContext context) {
    final currentScene = _BaaStoryStationState._scenes[_currentSceneIndex];
    final size = MediaQuery.sizeOf(context);
    final isTablet = size.width > 600;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Stack(
        children: [
          // خلفية دافئة لطيفة متناسقة مع طبيعة الريف المصري
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFFFFDE7), // أصفر شمس هادئ
                  Color(0xFFF1F8E9), // أخضر مروج ناعم
                  AppSemanticColors.mintTint,
                ],
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // ── 1. الشريط العلوي لمشاهد القصة ────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // شارة رقم وعنوان المشهد
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF6D4C41),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: const [
                              BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.auto_stories_rounded, color: Colors.amber, size: 20),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  currentScene['title'] as String,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: 'NotoNaskhArabic',
                                    fontSize: isTablet ? 18 : 13,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // مؤشرات التقدم بين المشاهد (6 نقاط تفاعلية)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(_BaaStoryStationState._scenes.length, (idx) {
                          final isActive = idx == _currentSceneIndex;
                          return GestureDetector(
                            onTap: () => _goToScene(idx),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: isActive ? (isTablet ? 32 : 24) : (isTablet ? 12 : 9),
                              height: isTablet ? 12 : 9,
                              decoration: BoxDecoration(
                                color: isActive ? AppSemanticColors.forestGreen : Colors.brown.shade200,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: isActive ? Colors.white : Colors.transparent,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),

                      // زر إعادة الاستماع الصوتي
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppSemanticColors.meadowGreen, width: 2.5),
                          boxShadow: const [
                            BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
                          ],
                        ),
                        child: IconButton(
                          icon: Icon(
                            _isPlayingAudio ? Icons.volume_up_rounded : Icons.volume_up_outlined,
                            color: AppSemanticColors.forestGreen,
                            size: isTablet ? 28 : 24,
                          ),
                          tooltip: 'استمع للصوت',
                          onPressed: () => _playSceneAudio(_currentSceneIndex),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── 2. إطار لوحة المشهد البصري الأصلي المستخلص ───────────
                Expanded(
                  flex: isTablet ? 7 : 6,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: isTablet ? 28 : 16, vertical: 6),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppSemanticColors.cocoaBrown, width: 4),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 16,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: PageView.builder(
                          controller: _pageController,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _BaaStoryStationState._scenes.length,
                          itemBuilder: (context, index) {
                            final imgAsset = _BaaStoryStationState._scenes[index]['image'] as String;
                            return Center(
                              child: FittedBox(
                                fit: BoxFit.contain,
                                child: SizedBox(
                                  width: 1024,
                                  height: 398,
                                  child: Stack(
                                    children: [
                                      // الصورة الأصلية للمشهد بأبعادها الكاملة 1024x398
                                      Positioned.fill(
                                        child: Image.asset(
                                          imgAsset,
                                          width: 1024,
                                          height: 398,
                                          fit: BoxFit.fill,
                                        ),
                                      ),

                                      // تفاعلية المشهد الرابع: مناطق اللمس المطبقة بالمليمتر فوق الدوائر
                                      if (index == 3) ...[
                                        // 1. لبن (صحيح) - الإحداثيات الدقيقة بالبكسل: x:15, y:30, w:160, h:105
                                        Positioned(
                                          left: 15,
                                          top: 30,
                                          width: 160,
                                          height: 105,
                                          child: GestureDetector(
                                            behavior: HitTestBehavior.opaque,
                                            onTap: () => _handleOptionSelected('milk'),
                                            child: Container(
                                              decoration: BoxDecoration(
                                                borderRadius: const BorderRadius.all(Radius.elliptical(80, 52.5)),
                                                border: Border.all(
                                                  color: _scene4Answered
                                                      ? Colors.greenAccent
                                                      : Colors.amber.withValues(alpha: 0.85),
                                                  width: _scene4Answered ? 5 : 3.5,
                                                ),
                                                color: _scene4Answered
                                                    ? Colors.green.withValues(alpha: 0.25)
                                                    : Colors.transparent,
                                              ),
                                            ).animate(onPlay: (c) => c.repeat(reverse: true))
                                             .scale(begin: const Offset(0.97, 0.97), end: const Offset(1.03, 1.03), duration: 750.ms),
                                          ),
                                        ),

                                        // 2. برسيم - الإحداثيات الدقيقة بالبكسل: x:170, y:155, w:160, h:105
                                        Positioned(
                                          left: 170,
                                          top: 155,
                                          width: 160,
                                          height: 105,
                                          child: GestureDetector(
                                            behavior: HitTestBehavior.opaque,
                                            onTap: () => _handleOptionSelected('clover'),
                                            child: Container(
                                              decoration: BoxDecoration(
                                                borderRadius: const BorderRadius.all(Radius.elliptical(80, 52.5)),
                                                border: Border.all(
                                                  color: _selectedOption == 'clover'
                                                      ? Colors.red
                                                      : Colors.transparent,
                                                  width: 3.5,
                                                ),
                                                color: _selectedOption == 'clover'
                                                    ? Colors.red.withValues(alpha: 0.2)
                                                    : Colors.transparent,
                                              ),
                                            ),
                                          ),
                                        ),

                                        // 3. بيض - الإحداثيات الدقيقة بالبكسل: x:15, y:255, w:160, h:105
                                        Positioned(
                                          left: 15,
                                          top: 255,
                                          width: 160,
                                          height: 105,
                                          child: GestureDetector(
                                            behavior: HitTestBehavior.opaque,
                                            onTap: () => _handleOptionSelected('egg'),
                                            child: Container(
                                              decoration: BoxDecoration(
                                                borderRadius: const BorderRadius.all(Radius.elliptical(80, 52.5)),
                                                border: Border.all(
                                                  color: _selectedOption == 'egg'
                                                      ? Colors.red
                                                      : Colors.transparent,
                                                  width: 3.5,
                                                ),
                                                color: _selectedOption == 'egg'
                                                    ? Colors.red.withValues(alpha: 0.2)
                                                    : Colors.transparent,
                                              ),
                                            ),
                                          ),
                                        ),

                                        // شارة التهنئة المبهجة عند الإجابة الصحيحة
                                        if (_scene4Answered)
                                          Center(
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius: BorderRadius.circular(24),
                                                border: Border.all(color: AppSemanticColors.meadowGreen, width: 3.5),
                                                boxShadow: const [
                                                  BoxShadow(color: Colors.black26, blurRadius: 14, offset: Offset(0, 4)),
                                                ],
                                              ),
                                              child: const Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Text('🥛', style: TextStyle(fontSize: 34)),
                                                  SizedBox(width: 12),
                                                  Text(
                                                    'مُمْتَازٌ! نَأْخُذُ مِنَ الْبَقَرَةِ اللَّبَنَ!',
                                                    style: TextStyle(
                                                      fontFamily: 'NotoNaskhArabic',
                                                      fontSize: 22,
                                                      fontWeight: FontWeight.w900,
                                                      color: AppSemanticColors.forestGreen,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ).animate().scale(duration: 400.ms, curve: Curves.elasticOut),
                                          ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),

                // ── 3. المنطقة التفاعلية (أزرار السؤال في المشهد 4 أو بطاقة النص) ──
                if (_currentSceneIndex == 3)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: isTablet ? 32 : 16, vertical: 8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: const Color(0xFF81C784), width: 2.5),
                        boxShadow: const [
                          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 3)),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'مَاذَا نَأْخُذُ مِنَ الْبَقَرَةِ؟',
                            style: TextStyle(
                              fontFamily: 'NotoNaskhArabic',
                              fontSize: isTablet ? 22 : 18,
                              fontWeight: FontWeight.w900,
                              color: AppSemanticColors.pineGreen,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildLargeChoiceButton(
                                label: 'لَبَنٌ',
                                emoji: '🥛',
                                isCorrect: true,
                                isSelected: _selectedOption == 'milk',
                                isAnswered: _scene4Answered,
                                isTablet: isTablet,
                                onTap: () => _handleOptionSelected('milk'),
                              ),
                              _buildLargeChoiceButton(
                                label: 'بِرْسِيمٌ',
                                emoji: '🌿',
                                isCorrect: false,
                                isSelected: _selectedOption == 'clover',
                                isAnswered: _scene4Answered,
                                isTablet: isTablet,
                                onTap: () => _handleOptionSelected('clover'),
                              ),
                              _buildLargeChoiceButton(
                                label: 'بَيْضٌ',
                                emoji: '🥚',
                                isCorrect: false,
                                isSelected: _selectedOption == 'egg',
                                isAnswered: _scene4Answered,
                                isTablet: isTablet,
                                onTap: () => _handleOptionSelected('egg'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  // بطاقة النص المشكول بخط Cairo كبير وواضح
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: isTablet ? 32 : 16, vertical: 8),
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: isTablet ? 16 : 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: AppSemanticColors.cocoaBrown, width: 2.5),
                        boxShadow: const [
                          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 3)),
                        ],
                      ),
                      child: Text(
                        currentScene['caption'] as String,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'NotoNaskhArabic',
                          fontSize: isTablet ? 24 : 19,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF3E2723),
                          height: 1.5,
                        ),
                      ),
                    ),
                  ),

                // ── 4. أزرار التنقل السفلية ───────────────────────────────
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: isTablet ? 36 : 20, vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // زر السابق
                      Flexible(
                        child: OutlinedButton.icon(
                          onPressed: _previousScene,
                          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                          label: Text(
                            _currentSceneIndex == 0 ? 'المحطة السابقة' : 'المشهد السابق',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'NotoNaskhArabic',
                              fontSize: isTablet ? 18 : 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppSemanticColors.warmBrown,
                            side: const BorderSide(color: AppSemanticColors.cocoaBrown, width: 2),
                            padding: EdgeInsets.symmetric(
                              horizontal: isTablet ? 24 : 14,
                              vertical: isTablet ? 14 : 10,
                            ),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // زر التالي
                      Flexible(
                        child: ElevatedButton.icon(
                          onPressed: _nextScene,
                          iconAlignment: IconAlignment.end,
                          icon: const Icon(Icons.arrow_forward_ios_rounded, size: 18),
                          label: Text(
                            _currentSceneIndex == _BaaStoryStationState._scenes.length - 1 ? 'المحطة التالية' : 'المشهد التالي',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'NotoNaskhArabic',
                              fontSize: isTablet ? 18 : 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF9800),
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(
                              horizontal: isTablet ? 28 : 14,
                              vertical: isTablet ? 14 : 10,
                            ),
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
          ),

          // كونفيتي الاحتفال في أعلى الشاشة
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              numberOfParticles: 40,
              colors: const [
                Colors.green,
                Colors.amber,
                Colors.orange,
                Colors.blue,
                Colors.pink,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLargeChoiceButton({
    required String label,
    required String emoji,
    required bool isCorrect,
    required bool isSelected,
    required bool isAnswered,
    required bool isTablet,
    required VoidCallback onTap,
  }) {
    Color bg = Colors.white;
    Color border = const Color(0xFFBDBDBD);

    if (isSelected) {
      if (isCorrect) {
        bg = AppSemanticColors.mintTint;
        border = AppSemanticColors.meadowGreen;
      } else {
        bg = const Color(0xFFFFEBEE);
        border = AppSemanticColors.redAccent;
      }
    } else if (isAnswered && isCorrect) {
      bg = AppSemanticColors.mintTint;
      border = AppSemanticColors.meadowGreen;
    }

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: isTablet ? 28 : 18,
          vertical: isTablet ? 12 : 8,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: border, width: 2.5),
          boxShadow: [
            BoxShadow(
              color: border.withValues(alpha: 0.25),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: TextStyle(fontSize: isTablet ? 28 : 22)),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'NotoNaskhArabic',
                fontSize: isTablet ? 20 : 16,
                fontWeight: FontWeight.bold,
                color: isSelected && !isCorrect ? Colors.red.shade800 : AppSemanticColors.forestGreen,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
