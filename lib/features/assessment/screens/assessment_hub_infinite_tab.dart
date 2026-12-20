part of 'assessment_hub_screen.dart';

extension _AssessmentHubInfiniteTab on _AssessmentHubScreenState {
  // ═══════════════════════════════════════════════════════════════════════════
  // التبويب ٣: مصنع التمارين اللانهائي الحر (٢٨ حرفاً × ١٣ نوع تمرين)
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildInfiniteGeneratorTab(BuildContext context) {
    final isCompact = context.isUltraCompact || context.isSmallPhone;
    final visibleLetters = _selectedUnitFilter != null
        ? AssessmentCurriculumData.unitByIndex(_selectedUnitFilter!).letters
        : AssessmentCurriculumData.allLetterChars;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. اختيار الوحدة أو كل الحروف
        _buildFilterSection(
          context,
          stepNum: '١',
          accent: PlayfulPalette.ocean,
          title: 'اخْتَرِ الْوَحْدَةَ أَوْ جَمِيعَ الْحُرُوفِ:',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildFilterChip(
                context,
                label: 'كُلُّ الْحُرُوفِ (٢٨)',
                selected: _selectedUnitFilter == null,
                color: PlayfulPalette.ocean,
                onTap: () => _applyState(() {
                  _selectedUnitFilter = null;
                  _selectedLetterFilter = null;
                }),
              ),
              for (final u in AssessmentCurriculumData.units)
                _buildFilterChip(
                  context,
                  label: '${u.badgeEmoji} ${u.titleAr}',
                  selected: _selectedUnitFilter == u.unitIndex,
                  color: u.primaryColor,
                  onTap: () => _applyState(() {
                    _selectedUnitFilter = u.unitIndex;
                    _selectedLetterFilter = null;
                  }),
                ),
            ],
          ),
        ),

        SizedBox(height: context.sectionGap + 2),

        // 2. اختيار حرف معين (أو كل الحروف)
        _buildFilterSection(
          context,
          stepNum: '٢',
          accent: AppSemanticColors.orangeVivid,
          title: 'اخْتَرْ حَرْفًا مُحَدَّدًا (اخْتِيَارِيٌّ):',
          child: Wrap(
            spacing: isCompact ? 6 : 8,
            runSpacing: isCompact ? 6 : 8,
            children: [
              _buildFilterChip(
                context,
                label: 'الْكُلُّ',
                selected: _selectedLetterFilter == null,
                color: PlayfulPalette.ink,
                onTap: () => _applyState(() => _selectedLetterFilter = null),
              ),
              ...visibleLetters.map((l) {
                final spec = AssessmentCurriculumData.letterSpec(l);
                final selected = _selectedLetterFilter == l;
                return Semantics(
                  button: true,
                  selected: selected,
                  excludeSemantics: true,
                  label: 'حرف ${spec.displayChar}',
                  child: GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    _applyState(() => _selectedLetterFilter = selected ? null : l);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    width: isCompact ? 40 : 46,
                    height: isCompact ? 40 : 46,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected
                          ? PlayfulPalette.ocean
                          : AppSemanticColors.slateSurface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected
                            ? PlayfulPalette.oceanDeep
                            : AppSemanticColors.slateBorder,
                        width: selected ? 2.2 : 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: selected
                              ? PlayfulPalette.oceanDeep
                              : AppSemanticColors.slateBorder,
                          offset: const Offset(0, 3),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        spec.displayChar,
                        style: TextStyle(
                          fontFamily: 'NotoNaskhArabic',
                          fontSize: isCompact ? 18 : 22,
                          fontWeight: FontWeight.w900,
                          color: selected ? Colors.white : PlayfulPalette.ink,
                        ),
                      ),
                    ),
                  ),
                ),
                );
              }),
            ],
          ),
        ),

        SizedBox(height: context.sectionGap + 2),

        // 3. اختيار نوع التمرين (١٣ نوعاً أو مزيج ذكي شامل)
        _buildFilterSection(
          context,
          stepNum: '٣',
          accent: PlayfulPalette.grape,
          title: 'اخْتَرْ نَوْعَ التَّمْرِينِ (١٣ نَوْعًا عِلْمِيًّا):',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildFilterChip(
                context,
                label: '✨ مَزِيجٌ شَامِلٌ (جَمِيعُ الْأَنْوَاعِ)',
                selected: _selectedExerciseType == null,
                color: PlayfulPalette.grape,
                onTap: () => _applyState(() => _selectedExerciseType = null),
              ),
              ...ExerciseType.values.map(
                (t) => _buildFilterChip(
                  context,
                  label: t.titleAr,
                  icon: t.icon,
                  selected: _selectedExerciseType == t,
                  color: t.domain.color,
                  onTap: () => _applyState(() => _selectedExerciseType = t),
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: context.sectionGap + 8),

        // زر الانطلاق اللانهائي الكبير ثلاثي الأبعاد
        Juicy3DButton(
          onPressed: _launchInfinitePractice,
          color: PlayfulPalette.emerald,
          lipColor: PlayfulPalette.emeraldDeep,
          radius: 22,
          lipDepth: 5.5,
          minHeight: context.minTouchTarget + 8,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.auto_awesome_rounded, size: 26),
              const SizedBox(width: 8),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'تَوْلِيدُ جَوْلَةٍ جَدِيدَةٍ الْآنَ (لَانِهَائِيٌّ)',
                    style: TextStyle(
                      fontFamily: 'NotoNaskhArabic',
                      fontSize: context.scaledFont(17, min: 14, max: 21),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilterSection(
    BuildContext context, {
    required String stepNum,
    required Color accent,
    required String title,
    required Widget child,
  }) {
    return Juicy3DCard(
      color: Colors.white,
      borderColor: accent.withValues(alpha: 0.35),
      lipColor: accent.withValues(alpha: 0.24),
      radius: 24,
      lipDepth: 4.5,
      padding: EdgeInsets.all(context.isSmallPhone ? 12 : 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: PlayfulPalette.darken(accent, 0.18),
                      offset: const Offset(0, 2.5),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: Text(
                  stepNum,
                  style: const TextStyle(
                    fontFamily: 'NotoNaskhArabic',
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'NotoNaskhArabic',
                    fontSize: context.scaledFont(14.5, min: 12.5, max: 18),
                    fontWeight: FontWeight.w900,
                    color: PlayfulPalette.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context, {
    required String label,
    IconData? icon,
    required bool selected,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Semantics(
      button: true,
      selected: selected,
      excludeSemantics: true,
      label: label,
      child: GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? color : AppSemanticColors.slateSurface,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: selected
                ? PlayfulPalette.darken(color, 0.12)
                : AppSemanticColors.slateBorder,
            width: selected ? 2 : 1.4,
          ),
          boxShadow: [
            BoxShadow(
              color: selected
                  ? PlayfulPalette.darken(color, 0.20)
                  : AppSemanticColors.slateBorder,
              offset: const Offset(0, 3),
              blurRadius: 0,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 17, color: selected ? Colors.white : color),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'NotoNaskhArabic',
                  fontSize: context.scaledFont(13, min: 11, max: 15.5),
                  fontWeight: FontWeight.w900,
                  color: selected ? Colors.white : PlayfulPalette.ink,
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
