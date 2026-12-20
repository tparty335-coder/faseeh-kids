part of 'assessment_hub_screen.dart';

extension _AssessmentHubUnitsTab on _AssessmentHubScreenState {
  // ═══════════════════════════════════════════════════════════════════════════
  // التبويب ١: اختبارات قياس المستوى بعد كل ٧ حروف (٤ جُزُر مغامرة ملونة)
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildUnitsTab(
    BuildContext context,
    AssessmentDiagnosticsState diag,
  ) {
    final isTablet = context.isTablet;
    final units = AssessmentCurriculumData.units;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // فقاعة صقر الترحيبية بالمنهج العلمي
        const FalconCompanionBubble(
          mood: FalconMood.happy,
          badgeAr: 'بَوَّابَاتُ النُّجُومِ وَالْإِتْقَانِ ⭐',
          messageAr:
              'اخْتَبِرْ مَهَارَاتِكَ بَعْدَ كُلِّ ٧ حُرُوفٍ فِي ١٠ أَسْئِلَةٍ مُمْتِعَةٍ مُتَجَدِّدَةٍ، وَسَأَكْشِفُ لَكَ نِقَاطَ قُوَّتِكَ تِلْقَائِيًّا!',
          accent: PlayfulPalette.ocean,
        ),
        SizedBox(height: context.sectionGap + 4),

        // شبكة الوحدات الأربع: عمودان بارتفاع مرن على التابلت، وعمود واحد مريح على الهواتف
        if (isTablet)
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = 18.0;
              final cardWidth = (constraints.maxWidth - gap) / 2;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: units
                    .map(
                      (u) => SizedBox(
                        width: cardWidth,
                        child: _buildUnitCard(
                          context,
                          u,
                          diag.unitResults[u.unitIndex],
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          )
        else
          Column(
            children: [
              for (int i = 0; i < units.length; i++) ...[
                if (i > 0) SizedBox(height: context.sectionGap + 2),
                _buildUnitCard(
                  context,
                  units[i],
                  diag.unitResults[units[i].unitIndex],
                ),
              ],
            ],
          ),
      ],
    );
  }

  Widget _buildUnitCard(
    BuildContext context,
    AssessmentUnitSpec unit,
    UnitAssessmentResult? result,
  ) {
    final isCompact = context.isUltraCompact || context.isSmallPhone;
    final mastery = result?.masteryLevel;

    return Juicy3DCard(
      color: Colors.white,
      borderColor: unit.primaryColor.withValues(alpha: 0.45),
      lipColor: PlayfulPalette.darken(unit.primaryColor, 0.08)
          .withValues(alpha: 0.45),
      radius: 26,
      lipDepth: 5.5,
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(23.5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // شريط علوي متدرّج زاهٍ لكل وحدة
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: isCompact ? 12 : 16,
                vertical: isCompact ? 12 : 15,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [unit.primaryColor, unit.secondaryColor],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: isCompact ? 46 : 54,
                    height: isCompact ? 46 : 54,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.14),
                          offset: const Offset(0, 3),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      unit.badgeEmoji,
                      style: TextStyle(fontSize: isCompact ? 25 : 30),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          unit.titleAr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'NotoNaskhArabic',
                            fontSize:
                                context.scaledFont(17, min: 14.5, max: 21),
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'اخْتِبَارُ قِيَاسٍ بَعْدَ ٧ حُرُوفٍ',
                          style: TextStyle(
                            fontFamily: 'NotoNaskhArabic',
                            fontSize:
                                context.scaledFont(11.5, min: 10.5, max: 14),
                            fontWeight: FontWeight.w700,
                            color: Colors.white.withValues(alpha: 0.92),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (result != null && mastery != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        '${mastery.badgeEmoji} ${result.percent.round()}%',
                        style: TextStyle(
                          fontFamily: 'NotoNaskhArabic',
                          fontSize: context.scaledFont(13, min: 11.5, max: 15.5),
                          fontWeight: FontWeight.w900,
                          color: mastery.color,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // جسم البطاقة: مكعبات الحروف الـ ٧ في صف واحد متناسق + زر الإطلاق ثلاثي الأبعاد
            Padding(
              padding: EdgeInsets.all(isCompact ? 12 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      for (int idx = 0; idx < unit.letters.length; idx++) ...[
                        if (idx > 0) SizedBox(width: isCompact ? 4 : 6),
                        Expanded(
                          child: Builder(
                            builder: (context) {
                              final l = unit.letters[idx];
                              final spec =
                                  AssessmentCurriculumData.letterSpec(l);
                              final isWeak =
                                  result?.weakLetters.contains(l) ?? false;
                              final tileColor = isWeak
                                  ? PlayfulPalette.coral
                                  : unit.primaryColor;
                              return AspectRatio(
                                aspectRatio: 1.0,
                                child: Container(
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: isWeak
                                        ? const Color(0xFFFFF1F2)
                                        : tileColor.withValues(alpha: 0.11),
                                    borderRadius: BorderRadius.circular(
                                      isCompact ? 10 : 13,
                                    ),
                                    border: Border.all(
                                      color: isWeak
                                          ? PlayfulPalette.coral
                                          : tileColor.withValues(alpha: 0.42),
                                      width: 1.8,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: isWeak
                                            ? const Color(0xFFFCA5A5)
                                            : tileColor.withValues(alpha: 0.26),
                                        offset: const Offset(0, 3),
                                        blurRadius: 0,
                                      ),
                                    ],
                                  ),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Padding(
                                      padding: const EdgeInsets.all(2),
                                      child: Text(
                                        spec.displayChar,
                                        style: TextStyle(
                                          fontFamily: 'NotoNaskhArabic',
                                          fontSize: isCompact ? 16 : 21,
                                          fontWeight: FontWeight.w900,
                                          color: isWeak
                                              ? PlayfulPalette.coralDeep
                                              : PlayfulPalette.darken(
                                                  tileColor,
                                                  0.12,
                                                ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 16),
                  Juicy3DButton(
                    onPressed: () => _launchUnitExam(unit),
                    color: unit.primaryColor,
                    lipColor: PlayfulPalette.darken(unit.primaryColor, 0.18),
                    radius: 18,
                    lipDepth: 4.5,
                    minHeight: isCompact ? 44 : 50,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.play_arrow_rounded, size: 24),
                        const SizedBox(width: 6),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              result == null
                                  ? 'ابْدَأْ اخْتِبَارَ الْوَحْدَةِ (١٠ أَسْئِلَةٍ)'
                                  : 'أَعِدِ الْقِيَاسَ بِأَسْئِلَةٍ جَدِيدَةٍ',
                              style: TextStyle(
                                fontFamily: 'NotoNaskhArabic',
                                fontSize: context.scaledFont(
                                  14.5,
                                  min: 12,
                                  max: 17,
                                ),
                                fontWeight: FontWeight.w900,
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
          ],
        ),
      ),
    );
  }

}
