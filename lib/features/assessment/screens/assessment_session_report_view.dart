part of 'assessment_session_screen.dart';

extension _AssessmentSessionReportView on _AssessmentSessionScreenState {
  // ═══════════════════════════════════════════════════════════════════════════
  // بطاقة النتيجة والاحتفال والتشخيص العلمي بعد إنهاء الجلسة
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildResultReport(BuildContext context, UnitAssessmentResult res) {
    final mastery = res.masteryLevel;
    final percentInt = res.percent.round();
    final isCompact = context.isUltraCompact || context.isSmallPhone;
    final isTablet = context.isTablet;
    final falconMood = mastery.needsRemedial
        ? FalconMood.encouraging
        : FalconMood.celebrating;

    return LayoutBuilder(
      builder: (context, viewportConstraints) {
        final vPad = isCompact ? 14.0 : 24.0;
        final minH = (viewportConstraints.maxHeight - vPad * 2)
            .clamp(0.0, double.infinity);

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(vertical: vPad),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minH),
            child: ResponsiveContentFrame(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FaseehTopNavBar(
                    titleAr: widget.args.titleAr,
                    emoji: '🏆',
                    accentColor: mastery.color,
                    onColoredBackground: false,
                    padding: EdgeInsets.only(bottom: isCompact ? 10 : 14),
                  ),
                  // ── بطاقة صقر فصيح الاحتفالية + التصنيف الخماسي ──
                  Juicy3DCard(
                    color: Colors.white,
                    borderColor: mastery.color.withValues(alpha: 0.55),
                    lipColor: PlayfulPalette.darken(mastery.color, 0.10),
                    radius: 30,
                    lipDepth: 6,
                    padding: EdgeInsets.all(isCompact ? 16 : (isTablet ? 28 : 22)),
                    child: Column(
                      children: [
                        // ميدالية صقر فصيح الذهبية
                        Container(
                          width: isCompact ? 96 : (isTablet ? 132 : 112),
                          height: isCompact ? 96 : (isTablet ? 132 : 112),
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [AppSemanticColors.marigold, AppSemanticColors.apricot],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppSemanticColors.goldenAmber
                                    .withValues(alpha: 0.35),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: ClipOval(
                            child: Container(
                              color: Colors.white,
                              child: Image.asset(
                                falconMood.assetPath,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${mastery.badgeEmoji} ${mastery.titleAr}',
                            style: TextStyle(
                              fontFamily: 'NotoNaskhArabic',
                              fontSize: context.scaledFont(24, min: 19, max: 32),
                              fontWeight: FontWeight.w900,
                              color: mastery.color,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),

                        // شارات النتيجة والنجوم
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: mastery.color.withValues(alpha: 0.13),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: mastery.color.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Text(
                                '$percentInt%  (${res.correctCount} مِنْ ${res.totalQuestions} مِنْ أَوَّلِ مُحَاوَلَةٍ)',
                                style: TextStyle(
                                  fontFamily: 'NotoNaskhArabic',
                                  fontSize: context.scaledFont(
                                    14.5,
                                    min: 12,
                                    max: 18,
                                  ),
                                  fontWeight: FontWeight.w900,
                                  color: mastery.color,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppSemanticColors.creamAmber,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: AppSemanticColors.goldenAmber,
                                ),
                              ),
                              child: Text(
                                '⭐ $_starsEarned نَجْمَةً',
                                style: TextStyle(
                                  fontFamily: 'NotoNaskhArabic',
                                  fontSize: context.scaledFont(
                                    14.5,
                                    min: 12,
                                    max: 18,
                                  ),
                                  fontWeight: FontWeight.w900,
                                  color: AppSemanticColors.amberDeep,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        Text(
                          mastery.recommendationAr,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'NotoNaskhArabic',
                            fontSize: context.scaledFont(14.5, min: 12, max: 18),
                            fontWeight: FontWeight.w700,
                            color: AppSemanticColors.slateBody,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: context.sectionGap + 2),

                  // ── تحليل الأداء حسب المهارات الست بأشرطة Candy اللامعة ──
                  Juicy3DCard(
                    color: Colors.white,
                    borderColor: AppSemanticColors.slateBorder,
                    lipColor: AppSemanticColors.slateBorder,
                    radius: 26,
                    lipDepth: 5,
                    padding: EdgeInsets.all(isCompact ? 14 : 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: PlayfulPalette.ocean
                                    .withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.insights_rounded,
                                color: PlayfulPalette.oceanDeep,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'التَّحْلِيلُ الْعِلْمِيُّ لِلْمَهَارَاتِ',
                                style: TextStyle(
                                  fontFamily: 'NotoNaskhArabic',
                                  fontSize: context.scaledFont(
                                    16.5,
                                    min: 14,
                                    max: 21,
                                  ),
                                  fontWeight: FontWeight.w900,
                                  color: PlayfulPalette.ink,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        for (final entry in res.skillAccuracy.entries)
                          Builder(
                            builder: (context) {
                              final domain = SkillDomainMeta.fromId(entry.key);
                              if (domain == null) {
                                return const SizedBox.shrink();
                              }
                              final pct = (entry.value * 100).round();
                              final barColor = pct >= 80
                                  ? PlayfulPalette.emerald
                                  : (pct >= 60
                                      ? PlayfulPalette.sunny
                                      : PlayfulPalette.coral);
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          domain.icon,
                                          size: 18,
                                          color: domain.color,
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            domain.titleAr,
                                            style: TextStyle(
                                              fontFamily: 'NotoNaskhArabic',
                                              fontSize: context.scaledFont(
                                                14,
                                                min: 12,
                                                max: 16.5,
                                              ),
                                              fontWeight: FontWeight.w800,
                                              color: PlayfulPalette.ink,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          '$pct%',
                                          style: TextStyle(
                                            fontFamily: 'NotoNaskhArabic',
                                            fontSize: context.scaledFont(
                                              14,
                                              min: 12,
                                              max: 16.5,
                                            ),
                                            fontWeight: FontWeight.w900,
                                            color: PlayfulPalette.darken(
                                              barColor,
                                              0.12,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 5),
                                    CandyProgressBar(
                                      progress: entry.value,
                                      color: barColor,
                                      height: 12,
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        if (res.weakLetters.isNotEmpty) ...[
                          const Divider(height: 24),
                          Text(
                            '🎯 حُرُوفٌ تَحْتَاجُ تَقْوِيَةً إِضَافِيَّةً:',
                            style: TextStyle(
                              fontFamily: 'NotoNaskhArabic',
                              fontSize: context.scaledFont(
                                14.5,
                                min: 12.5,
                                max: 17.5,
                              ),
                              fontWeight: FontWeight.w900,
                              color: PlayfulPalette.coralDeep,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: res.weakLetters.map((l) {
                              final spec =
                                  AssessmentCurriculumData.letterSpec(l);
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF1F2),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: PlayfulPalette.coral,
                                    width: 1.8,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0xFFFCA5A5),
                                      offset: Offset(0, 3),
                                      blurRadius: 0,
                                    ),
                                  ],
                                ),
                                child: Text(
                                  '${spec.displayChar}  (${spec.nameAr})',
                                  style: TextStyle(
                                    fontFamily: 'NotoNaskhArabic',
                                    fontSize: context.scaledFont(
                                      14,
                                      min: 12,
                                      max: 17,
                                    ),
                                    fontWeight: FontWeight.w900,
                                    color: PlayfulPalette.coralDeep,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ],
                    ),
                  ),

                  SizedBox(height: context.sectionGap + 6),

                  // ── أزرار الإجراء التالي ثلاثية الأبعاد ──
                  if (res.weakLetters.isNotEmpty || mastery.needsRemedial) ...[
                    Juicy3DButton(
                      onPressed: () => _launchAutoRemedial(res),
                      color: AppSemanticColors.orangeVivid,
                      lipColor: AppSemanticColors.orangeDeep,
                      radius: 20,
                      lipDepth: 5,
                      minHeight: context.minTouchTarget + 4,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.healing_rounded, size: 24),
                          const SizedBox(width: 8),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'ابْدَأِ التَّمَارِينَ الْعِلَاجِيَّةَ لِنِقَاطِ الضَّعْفِ الْآنَ',
                                style: TextStyle(
                                  fontFamily: 'NotoNaskhArabic',
                                  fontSize: context.scaledFont(
                                    15.5,
                                    min: 13,
                                    max: 19,
                                  ),
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  Juicy3DButton(
                    onPressed: _startAnotherInfiniteRound,
                    color: PlayfulPalette.ocean,
                    lipColor: PlayfulPalette.oceanDeep,
                    radius: 20,
                    lipDepth: 5,
                    minHeight: context.minTouchTarget,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.autorenew_rounded, size: 24),
                        const SizedBox(width: 8),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'جَوْلَةٌ جَدِيدَةٌ بِأَسْئِلَةٍ جَدِيدَةٍ (تَوْلِيدٌ لَانِهَائِيٌّ)',
                              style: TextStyle(
                                fontFamily: 'NotoNaskhArabic',
                                fontSize: context.scaledFont(
                                  15,
                                  min: 13,
                                  max: 18.5,
                                ),
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  Juicy3DButton(
                    onPressed: () => context.canPop()
                        ? context.pop()
                        : context.go(AppRouter.assessmentHub),
                    color: Colors.white,
                    lipColor: AppSemanticColors.slateBorder,
                    foregroundColor: PlayfulPalette.ink,
                    radius: 20,
                    lipDepth: 4,
                    minHeight: context.minTouchTarget,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.dashboard_rounded,
                          size: 22,
                          color: PlayfulPalette.ink,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'الْعَوْدَةُ لِمَرْكَزِ الْقِيَاسِ وَالتَّقْوِيَةِ',
                              style: TextStyle(
                                fontFamily: 'NotoNaskhArabic',
                                fontSize: context.scaledFont(
                                  14.5,
                                  min: 12.5,
                                  max: 18,
                                ),
                                fontWeight: FontWeight.w900,
                                color: PlayfulPalette.ink,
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
          ),
        );
      },
    );
  }
}
