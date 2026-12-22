part of 'universal_letter_hub_screen.dart';

extension _UniversalLetterHubViews on _UniversalLetterHubScreenState {
  Widget _buildHeroCard({
    required ArabicLetter letter,
    required String fullTitle,
    required String definiteName,
    required String mascotEmoji,
    required List<LetterHubVowelPreview> vowels,
    required Color accent,
    required Color accentDark,
    required Color accentSoft,
    required bool isTablet,
  }) {
    final isPlayingMain =
        _activeAudioTag == 'sound' || _activeAudioTag == 'name';
    final medallionSize = isTablet ? 216.0 : 148.0;
    final letterFontSize = isTablet ? 124.0 : 84.0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        isTablet ? 28 : 18,
        isTablet ? 24 : 18,
        isTablet ? 28 : 18,
        isTablet ? 24 : 18,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: accent.withValues(alpha: 0.22), width: 2),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.14),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
          const BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── ترحيب الصقر «فَصِيح» في موضع مستقل أنيق (بلا تصادم مع الحرف) ──
          Row(
            children: [
              Container(
                width: isTablet ? 68 : 54,
                height: isTablet ? 68 : 54,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFFFF8E1),
                  border: Border.all(
                    color: AppSemanticColors.goldWarm,
                    width: 2.5,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1F000000),
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/mascot/falcon_happy.webp',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Center(
                      child: Text(
                        mascotEmoji,
                        style: TextStyle(fontSize: isTablet ? 32 : 26),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isTablet ? 16 : 12,
                    vertical: isTablet ? 10 : 8,
                  ),
                  decoration: BoxDecoration(
                    color: accentSoft,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: accent.withValues(alpha: 0.22),
                      width: 1.2,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fullTitle,
                        style: TextStyle(
                          fontFamily: 'NotoNaskhArabic',
                          fontSize: isTablet ? 24 : 19,
                          fontWeight: FontWeight.w900,
                          color: accentDark,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'مَرْحَبًا يَا بَطَلُ! اضْغَطْ عَلَى الْحَرْفِ لِتَسْمَعَ صَوْتَهُ',
                        style: TextStyle(
                          fontFamily: 'NotoNaskhArabic',
                          fontSize: isTablet ? 14 : 12,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF455A64),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: isTablet ? 24 : 16),

          // ── ميدالية الحرف التفاعلية الموحّدة (نقطة استماع واحدة واضحة) ──
          GestureDetector(
            onTap: () => _playVariant('sound'),
            child: Semantics(
              button: true,
              excludeSemantics: true,
              label: 'اسْتَمِعْ لِصَوْتِ $fullTitle',
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: medallionSize,
                    height: medallionSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: isPlayingMain
                            ? [
                                Color.lerp(Colors.white, accent, 0.14)!,
                                Color.lerp(Colors.white, accent, 0.24)!,
                              ]
                            : [
                                Colors.white,
                                accentSoft,
                              ],
                      ),
                      border: Border.all(
                        color: accent,
                        width: isPlayingMain ? 6 : 4.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: accent.withValues(
                            alpha: isPlayingMain ? 0.34 : 0.20,
                          ),
                          blurRadius: isPlayingMain ? 28 : 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          letter.letter == 'ه' ? 'هـ' : letter.letter,
                          style: TextStyle(
                            fontFamily: 'NotoNaskhArabic',
                            fontSize: letterFontSize * 0.84,
                            fontWeight: FontWeight.w900,
                            color: accentDark,
                            height: 1.15,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // شارة السماعة المدمجة على حافة الميدالية لتوضيح قابلية اللمس
                  Positioned(
                    bottom: 4,
                    left: 4,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: isTablet ? 52 : 44,
                      height: isTablet ? 52 : 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isPlayingMain
                            ? AppSemanticColors.pumpkinOrange
                            : accent,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x33000000),
                            blurRadius: 8,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.volume_up_rounded,
                        color: Colors.white,
                        size: isTablet ? 26 : 22,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ).animate().scale(duration: 420.ms, curve: Curves.easeOutBack),

          SizedBox(height: isTablet ? 14 : 10),

          // ── كلمات نموذجية مع إيموجي الحرف (بصري ومفيد تربوياً) ──
          if (letter.exampleWords.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8E1),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppSemanticColors.goldWarm.withValues(alpha: 0.6),
                    ),
                  ),
                  child: Text(
                    mascotEmoji,
                    style: TextStyle(fontSize: isTablet ? 18 : 16),
                  ),
                ),
                ...letter.exampleWords.take(3).map(
                      (word) => Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: isTablet ? 14 : 11,
                          vertical: isTablet ? 5 : 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F7FA),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFCFD8DC)),
                        ),
                        child: Text(
                          word,
                          style: TextStyle(
                            fontFamily: 'NotoNaskhArabic',
                            fontSize: isTablet ? 16 : 14,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF263238),
                          ),
                        ),
                      ),
                    ),
              ],
            ),

          SizedBox(height: isTablet ? 20 : 14),
          Divider(color: accent.withValues(alpha: 0.14), height: 1),
          SizedBox(height: isTablet ? 16 : 12),

          // ── شريط الحركات القصيرة التفاعلي (تَنطق فور لمسها) ──
          Text(
            'جَرِّبْ أَصْوَاتَ حَرْفِ $definiteName بِالْحَرَكَاتِ:',
            style: TextStyle(
              fontFamily: 'NotoNaskhArabic',
              fontSize: isTablet ? 16 : 13,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF455A64),
            ),
          ),
          SizedBox(height: isTablet ? 14 : 8),
          Row(
            children: List.generate(vowels.length, (i) {
              final v = vowels[i];
              final isActive = _activeAudioTag == v.variant;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: isTablet ? 7 : 4),
                  child: Semantics(
                    button: true,
                    excludeSemantics: true,
                    label: '${v.display} ${v.label}',
                    child: Material(
                      color: isActive
                          ? v.color
                          : v.color.withValues(alpha: 0.09),
                      borderRadius: BorderRadius.circular(18),
                      child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => _playVariant(v.variant),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: EdgeInsets.symmetric(
                          vertical: isTablet ? 16 : 9,
                          horizontal: 6,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isActive
                                ? v.color
                                : v.color.withValues(alpha: 0.35),
                            width: isActive ? 2.5 : 1.5,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              v.display,
                              style: TextStyle(
                                fontFamily: 'NotoNaskhArabic',
                                fontSize: isTablet ? 34 : 26,
                                fontWeight: FontWeight.w900,
                                color: isActive ? Colors.white : v.color,
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.volume_up_rounded,
                                  size: isTablet ? 15 : 13,
                                  color: isActive
                                      ? Colors.white
                                      : v.color.withValues(alpha: 0.85),
                                ),
                                const SizedBox(width: 3),
                                Flexible(
                                  child: Text(
                                    v.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: 'NotoNaskhArabic',
                                      fontSize: isTablet ? 13 : 11,
                                      fontWeight: FontWeight.w800,
                                      color: isActive
                                          ? Colors.white
                                          : const Color(0xFF37474F),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                ),
              );
            }),
          ),
          SizedBox(height: isTablet ? 14 : 10),
          SizedBox(
            width: double.infinity,
            child: Semantics(
              button: true,
              excludeSemantics: true,
              label: 'جَرِّبْ نُطْقَ حَرْفِ $definiteName مَعَ مُدَرِّبِ النُّطْقِ',
              child: OutlinedButton.icon(
                onPressed: () => _openPronunciationCoach(letter, accentDark),
                icon: Icon(
                  Icons.mic_rounded,
                  size: isTablet ? 22 : 19,
                  color: accentDark,
                ),
                label: Text(
                  'جَرِّبْ نُطْقَ الْحَرْفِ بِنَفْسِكَ',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'NotoNaskhArabic',
                    fontSize: isTablet ? 16 : 13.5,
                    fontWeight: FontWeight.w800,
                    color: accentDark,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: accentDark, width: 1.8),
                  backgroundColor: accentSoft,
                  padding: EdgeInsets.symmetric(
                    vertical: isTablet ? 12 : 9,
                    horizontal: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 320.ms).slideY(begin: 0.04);
  }

  Widget _buildStationsSection({
    required String letterChar,
    required Color accent,
    required bool isTablet,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isTablet ? 18 : 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: accent.withValues(alpha: 0.18), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.route_rounded,
                color: accent,
                size: isTablet ? 22 : 19,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'مَحَطَّاتُ الدَّرْسِ — اخْتَرْ أَيَّ مَحَطَّةٍ لِلْبَدْءِ',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'NotoNaskhArabic',
                    fontSize: isTablet ? 15 : 13,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF263238),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: isTablet ? 12 : 10),
          Wrap(
            spacing: isTablet ? 10 : 7,
            runSpacing: isTablet ? 10 : 7,
            alignment: WrapAlignment.center,
            children: _UniversalLetterHubScreenState._stations.map((st) {
              return Semantics(
                button: true,
                excludeSemantics: true,
                label: 'محطة ${st.title}',
                child: Material(
                color: st.color.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _openLessonAt(letterChar, st.index),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: isTablet ? 18 : 10,
                      vertical: isTablet ? 11 : 7,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: st.color.withValues(alpha: 0.30),
                        width: 1.3,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          st.icon,
                          color: st.color,
                          size: isTablet ? 21 : 16,
                        ),
                        const SizedBox(width: 7),
                        Text(
                          st.title,
                          style: TextStyle(
                            fontFamily: 'NotoNaskhArabic',
                            fontSize: isTablet ? 15 : 12,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF263238),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              );
            }).toList(),
          ),
        ],
      ),
    ).animate(delay: 90.ms).fadeIn(duration: 320.ms);
  }

  Widget _buildActionButtons({
    required ArabicLetter letter,
    required String definiteName,
    required Color accent,
    required Color accentDark,
    required bool isTablet,
    required bool isWide,
  }) {
    const gamesColor = Color(0xFF1B8A5A); // تباين عالٍ WCAG AA+ > 4.6:1
    const gamesLip = Color(0xFF11613E);

    final startButton = LetterHubTactileActionButton(
      label: 'ابْدَأْ دَرْسَ حَرْفِ $definiteName',
      icon: Icons.play_arrow_rounded,
      backgroundColor: accent,
      lipColor: accentDark,
      height: isTablet ? 64 : 56,
      fontSize: isTablet ? 20 : 17,
      onTap: () => _openLessonAt(letter.letter, 0),
    );

    final gamesButton = LetterHubTactileActionButton(
      label: 'أَلْعَابُ وَأَسْئِلَةُ الْحَرْفِ',
      icon: Icons.sports_esports_rounded,
      backgroundColor: gamesColor,
      lipColor: gamesLip,
      height: isTablet ? 64 : 54,
      fontSize: isTablet ? 19 : 16,
      onTap: () => _openLessonAt(letter.letter, 6),
    );

    // عرض متوازن على التابلت بدلاً من التمدد القبيح من الحافة للحافة
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: isTablet ? 640 : 440),
      child: isWide
          ? Row(
              children: [
                Expanded(flex: 6, child: startButton),
                const SizedBox(width: 14),
                Expanded(flex: 5, child: gamesButton),
              ],
            )
          : Column(
              children: [
                startButton,
                const SizedBox(height: 12),
                gamesButton,
              ],
            ),
    ).animate(delay: 140.ms).fadeIn(duration: 320.ms);
  }
}
