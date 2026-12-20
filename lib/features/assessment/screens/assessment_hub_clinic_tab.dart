part of 'assessment_hub_screen.dart';

extension _AssessmentHubClinicTab on _AssessmentHubScreenState {
  // ═══════════════════════════════════════════════════════════════════════════
  // التبويب ٢: عيادة صقر للتقوية المخصوصة للتلاميذ الضعفاء
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildRemedialClinicTab(
    BuildContext context,
    AssessmentDiagnosticsState diag,
  ) {
    final prescription = diag.buildPrescription();
    final isCompact = context.isUltraCompact || context.isSmallPhone;
    final isTablet = context.isTablet;
    final accent = prescription.hasDiagnosedWeaknesses
        ? AppSemanticColors.orangeVivid
        : PlayfulPalette.emerald;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. بطاقة الوصفة العلاجية التشخيصية مع شخصية صقر فصيح المشجّعة
        Juicy3DCard(
          color: prescription.hasDiagnosedWeaknesses
              ? const Color(0xFFFFF7ED)
              : AppSemanticColors.emeraldTint,
          borderColor: accent,
          lipColor: PlayfulPalette.darken(accent, 0.16),
          radius: 26,
          lipDepth: 5.5,
          padding: EdgeInsets.all(isCompact ? 14 : 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: isCompact ? 60 : (isTablet ? 82 : 70),
                    height: isCompact ? 60 : (isTablet ? 82 : 70),
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [AppSemanticColors.marigold, AppSemanticColors.apricot],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: accent.withValues(alpha: 0.25),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Container(
                        color: Colors.white,
                        child: Image.asset(
                          prescription.hasDiagnosedWeaknesses
                              ? FalconMood.encouraging.assetPath
                              : FalconMood.celebrating.assetPath,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: isCompact ? 10 : 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'عِيَادَةُ صَقْرٍ لِلتَّقْوِيَةِ الذَّكِيَّةِ 🩺',
                            style: TextStyle(
                              fontFamily: 'NotoNaskhArabic',
                              fontSize: context.scaledFont(
                                11.5,
                                min: 10,
                                max: 14,
                              ),
                              fontWeight: FontWeight.w900,
                              color: PlayfulPalette.darken(accent, 0.15),
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          prescription.headlineAr,
                          style: TextStyle(
                            fontFamily: 'NotoNaskhArabic',
                            fontSize:
                                context.scaledFont(16.5, min: 14, max: 21),
                            fontWeight: FontWeight.w900,
                            color: PlayfulPalette.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                prescription.summaryAr,
                style: TextStyle(
                  fontFamily: 'NotoNaskhArabic',
                  fontSize: context.scaledFont(14, min: 12, max: 16.5),
                  fontWeight: FontWeight.w700,
                  color: AppSemanticColors.slateBody,
                  height: 1.5,
                ),
              ),
              if (prescription.weakLetters.isNotEmpty) ...[
                const SizedBox(height: 14),
                Juicy3DButton(
                  onPressed: () => _launchRemedial(
                    letters: prescription.weakLetters,
                    domains: prescription.weakDomains,
                    titleAr: 'جَلْسَتُكَ الْعِلَاجِيَّةُ الْمُخَصَّصَةُ',
                  ),
                  color: AppSemanticColors.orangeVivid,
                  lipColor: AppSemanticColors.orangeDeep,
                  radius: 18,
                  lipDepth: 5,
                  minHeight: context.minTouchTarget,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.rocket_launch_rounded, size: 22),
                      const SizedBox(width: 8),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            prescription.hasDiagnosedWeaknesses
                                ? 'ابْدَأْ خُطَّتَكَ الْعِلَاجِيَّةَ الْمُخَصَّصَةَ الْآنَ'
                                : 'ابْدَأْ جَلْسَةَ التَّأْسِيسِ وَالتَّقْوِيَةِ',
                            style: TextStyle(
                              fontFamily: 'NotoNaskhArabic',
                              fontSize: context.scaledFont(
                                15,
                                min: 12.5,
                                max: 18,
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
            ],
          ),
        ),

        SizedBox(height: context.sectionGap + 6),

        // 2. المسارات العلاجية العلمية الستة (حسب نوع الضعف المرصود)
        Text(
          '🩺 اخْتَرْ مَسَارَ التَّقْوِيَةِ حَسَبَ نَوْعِ الضَّعْفِ:',
          style: TextStyle(
            fontFamily: 'NotoNaskhArabic',
            fontSize: context.scaledFont(16.5, min: 13.5, max: 20),
            fontWeight: FontWeight.w900,
            color: PlayfulPalette.ink,
          ),
        ),
        const SizedBox(height: 12),

        if (isTablet)
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = 16.0;
              final cardWidth = (constraints.maxWidth - gap) / 2;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: SkillDomain.values
                    .map(
                      (domain) => SizedBox(
                        width: cardWidth,
                        child: _buildDomainClinicCard(
                          context,
                          domain,
                          diag,
                          isCompact,
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          )
        else
          Column(
            children: SkillDomain.values
                .map(
                  (domain) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildDomainClinicCard(
                      context,
                      domain,
                      diag,
                      isCompact,
                    ),
                  ),
                )
                .toList(),
          ),
      ],
    );
  }

  Widget _buildDomainClinicCard(
    BuildContext context,
    SkillDomain domain,
    AssessmentDiagnosticsState diag,
    bool isCompact,
  ) {
    final stat = diag.skillStats[domain];
    final hasStat = stat != null && stat.hasData;
    final pct = hasStat ? (stat.accuracy * 100).round() : null;
    final isWeak = stat?.isWeak ?? false;

    return Juicy3DCard(
      color: Colors.white,
      borderColor: isWeak
          ? PlayfulPalette.coral
          : domain.color.withValues(alpha: 0.42),
      lipColor: isWeak
          ? PlayfulPalette.coralDeep.withValues(alpha: 0.5)
          : domain.color.withValues(alpha: 0.30),
      radius: 22,
      lipDepth: 4.5,
      padding: EdgeInsets.all(isCompact ? 12 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      domain.color,
                      PlayfulPalette.darken(domain.color, 0.14),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: domain.color.withValues(alpha: 0.28),
                      offset: const Offset(0, 3),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: Icon(domain.icon, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      domain.titleAr,
                      style: TextStyle(
                        fontFamily: 'NotoNaskhArabic',
                        fontSize: context.scaledFont(15.5, min: 13, max: 18.5),
                        fontWeight: FontWeight.w900,
                        color: PlayfulPalette.ink,
                      ),
                    ),
                    Text(
                      domain.subtitleAr,
                      style: TextStyle(
                        fontFamily: 'NotoNaskhArabic',
                        fontSize: context.scaledFont(12, min: 10.5, max: 14.5),
                        fontWeight: FontWeight.w600,
                        color: AppSemanticColors.slateTextMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (pct != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: (isWeak
                            ? PlayfulPalette.coral
                            : PlayfulPalette.emerald)
                        .withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$pct%',
                    style: TextStyle(
                      fontFamily: 'NotoNaskhArabic',
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: isWeak
                          ? PlayfulPalette.coralDeep
                          : PlayfulPalette.emeraldDeep,
                    ),
                  ),
                ),
            ],
          ),
          if (hasStat) ...[
            const SizedBox(height: 10),
            CandyProgressBar(
              progress: stat.accuracy,
              color: isWeak ? PlayfulPalette.coral : PlayfulPalette.emerald,
              height: 10,
            ),
          ],
          const SizedBox(height: 8),
          Text(
            domain.remedialAdviceAr,
            style: TextStyle(
              fontFamily: 'NotoNaskhArabic',
              fontSize: context.scaledFont(12.5, min: 11, max: 15),
              fontWeight: FontWeight.w600,
              color: AppSemanticColors.slateMuted,
              height: 1.42,
            ),
          ),
          const SizedBox(height: 12),
          Juicy3DButton(
            onPressed: () => _launchRemedial(
              letters: diag.weakLetters.isNotEmpty
                  ? diag.weakLetters
                  : AssessmentCurriculumData.allLetterChars,
              domains: [domain],
              titleAr: 'تَقْوِيَةٌ: ${domain.titleAr}',
            ),
            color: domain.color,
            lipColor: PlayfulPalette.darken(domain.color, 0.18),
            radius: 15,
            lipDepth: 4,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.fitness_center_rounded, size: 19),
                const SizedBox(width: 6),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'ابْدَأْ تَمَارِينَ التَّقْوِيَةِ',
                      style: TextStyle(
                        fontFamily: 'NotoNaskhArabic',
                        fontSize: context.scaledFont(13.5, min: 11.5, max: 15.5),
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
    );
  }

}
