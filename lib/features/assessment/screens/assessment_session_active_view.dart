part of 'assessment_session_screen.dart';

extension _AssessmentSessionActiveView on _AssessmentSessionScreenState {
  // ═══════════════════════════════════════════════════════════════════════════
  // واجهة السؤال النشط: متوازنة رأسياً بلا فراغ ميت على التابلت + صفر Overflow على 320dp
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildActiveQuestionView(
    BuildContext context,
    bool isRemedial,
    bool isInfinite,
  ) {
    final q = _questions[_currentIndex];
    final progress =
        (_currentIndex + (_currentSolved ? 1 : 0)) / _questions.length;
    final isCompact = context.isUltraCompact || context.isSmallPhone;
    final isTablet = context.isTablet;

    return Column(
      children: [
        // ── الشريط العلوي الموحّد (رُجُوعٌ + شريط التقدم + النجوم + الرَّئِيسِيَّةُ) ──
        ResponsiveContentFrame(
          padding: EdgeInsets.fromLTRB(
            context.pagePaddingH,
            isCompact ? 8 : (isTablet ? 16 : 12),
            context.pagePaddingH,
            isCompact ? 6 : 10,
          ),
          child: Row(
            children: [
              // زر الرجوع اللمسي الواضح
              FaseehNavPillButton(
                label: 'رُجُوعٌ',
                icon: Icons.arrow_back_rounded,
                showLabel: !isCompact,
                compact: isCompact,
                isTablet: isTablet,
                fillColor: Colors.white,
                borderColor: q.accentColor.withValues(alpha: 0.35),
                lipColor: AppSemanticColors.slateBorder,
                foregroundColor: PlayfulPalette.ink,
                tooltip: 'رُجُوعٌ',
                onPressed: () => FaseehNavigation.goBack(
                  context,
                  fallbackRoute: AppRouter.assessmentHub,
                ),
              ),
              SizedBox(width: isCompact ? 6 : 10),

              // العنوان + شريط التقدم اللامع (Candy Gloss)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            isInfinite
                                ? '${widget.args.titleAr} • جَوْلَةٌ $_roundNumber'
                                : widget.args.titleAr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'NotoNaskhArabic',
                              fontSize:
                                  context.scaledFont(13.5, min: 11, max: 17),
                              fontWeight: FontWeight.w900,
                              color: PlayfulPalette.ink,
                            ),
                          ),
                        ),
                        SizedBox(width: isCompact ? 3 : 6),
                        Flexible(
                          flex: 0,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: isCompact ? 6 : 10,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.92),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: q.accentColor.withValues(alpha: 0.40),
                                width: 1.5,
                              ),
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                '${_currentIndex + 1}/${_questions.length}',
                                style: TextStyle(
                                  fontFamily: 'NotoNaskhArabic',
                                  fontSize:
                                      context.scaledFont(11.5, min: 10, max: 15),
                                  fontWeight: FontWeight.w900,
                                  color: PlayfulPalette.darken(q.accentColor, 0.10),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    CandyProgressBar(
                      progress: progress,
                      color: isRemedial
                          ? const Color(0xFF14B8A6)
                          : PlayfulPalette.emerald,
                      height: isCompact ? 12 : (isTablet ? 16 : 14),
                    ),
                  ],
                ),
              ),

              SizedBox(width: isCompact ? 6 : 10),

              // عدّاد النجوم الذهبية المتوهج
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isCompact ? 8 : 12,
                  vertical: isCompact ? 6 : 8,
                ),
                decoration: BoxDecoration(
                  color: AppSemanticColors.creamAmber,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppSemanticColors.goldenAmber,
                    width: 2,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: AppSemanticColors.amberMedium,
                      offset: Offset(0, 3),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.star_rounded,
                      color: AppSemanticColors.goldenAmber,
                      size: isCompact ? 17 : 21,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '$_starsEarned',
                      style: TextStyle(
                        fontFamily: 'NotoNaskhArabic',
                        fontSize: context.scaledFont(14, min: 12, max: 18),
                        fontWeight: FontWeight.w900,
                        color: AppSemanticColors.amberDeep,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(width: isCompact ? 6 : 10),

              // زر القائمة الرئيسية السريع
              FaseehNavPillButton(
                label: 'الرَّئِيسِيَّةُ',
                icon: Icons.home_rounded,
                showLabel: isTablet,
                compact: isCompact,
                isTablet: isTablet,
                fillColor: const Color(0xFFFFF8DC),
                borderColor: AppSemanticColors.goldenAmber,
                lipColor: AppSemanticColors.amberMedium,
                foregroundColor: const Color(0xFF78350F),
                tooltip: 'الرَّئِيسِيَّةُ',
                onPressed: () => FaseehNavigation.goHome(context),
              ),
            ],
          ),
        ),

        // ── المسرح التفاعلي الموسط رأسياً على التابلت + قابل للتمرير السلس على أصغر هاتف ──
        Expanded(
          child: LayoutBuilder(
            builder: (context, viewportConstraints) {
              final vPad = isCompact ? 8.0 : (isTablet ? 18.0 : 12.0);
              final minStageHeight =
                  (viewportConstraints.maxHeight - vPad * 2)
                      .clamp(0.0, double.infinity);

              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(vertical: vPad),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: minStageHeight),
                  child: ResponsiveContentFrame(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // شريط المهارة العلمية + زر التلميح المضيء
                        Row(
                          children: [
                            Expanded(
                              child: Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: isCompact ? 10 : 14,
                                    vertical: isCompact ? 5 : 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.92),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: q.domain.color.withValues(alpha: 0.35),
                                      width: 1.6,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: q.domain.color.withValues(alpha: 0.10),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        q.domain.icon,
                                        size: isCompact ? 16 : 19,
                                        color: q.domain.color,
                                      ),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          q.domain.titleAr,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontFamily: 'NotoNaskhArabic',
                                            fontSize: context.scaledFont(
                                              12.5,
                                              min: 10.5,
                                              max: 15,
                                            ),
                                            fontWeight: FontWeight.w900,
                                            color: PlayfulPalette.darken(
                                              q.domain.color,
                                              0.10,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            if (q.scaffoldHintAr != null) ...[
                              const SizedBox(width: 8),
                              Juicy3DButton(
                                onPressed: () {
                                  HapticFeedback.selectionClick();
                                  _applyState(
                                    () => _showScaffoldHint = !_showScaffoldHint,
                                  );
                                },
                                color: _showScaffoldHint
                                    ? PlayfulPalette.sunny
                                    : AppSemanticColors.creamAmber,
                                lipColor: AppSemanticColors.amberMedium,
                                foregroundColor: _showScaffoldHint
                                    ? Colors.white
                                    : AppSemanticColors.amberDeep,
                                radius: 14,
                                lipDepth: 3,
                                padding: EdgeInsets.symmetric(
                                  horizontal: isCompact ? 10 : 14,
                                  vertical: isCompact ? 6 : 8,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.lightbulb_rounded,
                                      size: isCompact ? 16 : 19,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      _showScaffoldHint
                                          ? 'إِخْفَاءُ التَّلْمِيحِ'
                                          : 'تَلْمِيحٌ',
                                      style: TextStyle(
                                        fontFamily: 'NotoNaskhArabic',
                                        fontSize: context.scaledFont(
                                          12,
                                          min: 10.5,
                                          max: 14.5,
                                        ),
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),

                        // صندوق التلميح التربوي الذهبي (ثلاثي الأبعاد)
                        if (_showScaffoldHint && q.scaffoldHintAr != null) ...[
                          const SizedBox(height: 10),
                          Juicy3DCard(
                            color: AppSemanticColors.creamAmber,
                            borderColor: AppSemanticColors.goldenAmber,
                            lipColor: AppSemanticColors.amberMedium,
                            radius: 18,
                            lipDepth: 3.5,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.tips_and_updates_rounded,
                                  color: AppSemanticColors.amberMedium,
                                  size: 22,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    q.scaffoldHintAr!,
                                    style: TextStyle(
                                      fontFamily: 'NotoNaskhArabic',
                                      fontSize: context.scaledFont(
                                        13.5,
                                        min: 11.5,
                                        max: 16.5,
                                      ),
                                      fontWeight: FontWeight.w800,
                                      color: AppSemanticColors.amberDark,
                                      height: 1.38,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        SizedBox(height: isCompact ? 12 : (isTablet ? 20 : 16)),

                        // عارض التمرين التفاعلي (١٣ نوعاً مع صقر فصيح والمكعبات ثلاثية الأبعاد)
                        InteractiveQuestionBody(
                          key: ValueKey(q.id),
                          question: q,
                          allowRetry: true,
                          onPlayAudio: _playAudio,
                          onAttempt: _onAttempt,
                          onQuestionSolved: _onQuestionSolved,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        // ── شريط الاحتفال والانتقال للسؤال التالي بأسلوب Duolingo ──
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          transitionBuilder: (child, anim) => SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.35),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutBack)),
            child: FadeTransition(opacity: anim, child: child),
          ),
          child: _currentSolved
              ? Container(
                  key: const ValueKey('solved-cta-bar'),
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(
                    0,
                    isCompact ? 10 : 14,
                    0,
                    isCompact ? 12 : 16,
                  ),
                  decoration: BoxDecoration(
                    color: AppSemanticColors.emeraldTint,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                    border: const Border(
                      top: BorderSide(color: PlayfulPalette.emerald, width: 2.5),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: PlayfulPalette.emerald.withValues(alpha: 0.18),
                        blurRadius: 18,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: ResponsiveContentFrame(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.celebration_rounded,
                              color: PlayfulPalette.emeraldDeep,
                              size: 22,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                !_currentHadWrong
                                    ? 'أَحْسَنْتَ يَا بَطَلُ! إِجَابَةٌ صَحِيحَةٌ مِنْ أَوَّلِ مُحَاوَلَةٍ (+٢ ⭐)'
                                    : 'عَمَلٌ رَائِعٌ! تَعَلَّمْتَهَا بِبَرَاعَةٍ (+١ ⭐)',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'NotoNaskhArabic',
                                  fontSize: context.scaledFont(
                                    14.5,
                                    min: 12,
                                    max: 18,
                                  ),
                                  fontWeight: FontWeight.w900,
                                  color: PlayfulPalette.emeraldDeep,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: isCompact ? 8 : 10),
                        Juicy3DButton(
                          onPressed: _goToNextQuestion,
                          color: PlayfulPalette.emerald,
                          lipColor: PlayfulPalette.emeraldDeep,
                          radius: 20,
                          lipDepth: 5,
                          minHeight: context.minTouchTarget,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _currentIndex < _questions.length - 1
                                    ? 'السُّؤَالُ التَّالِي'
                                    : 'عَرْضُ النَّتِيجَةِ وَالتَّشْخِيصِ',
                                style: TextStyle(
                                  fontFamily: 'NotoNaskhArabic',
                                  fontSize: context.scaledFont(
                                    17,
                                    min: 14,
                                    max: 21,
                                  ),
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                _currentIndex < _questions.length - 1
                                    ? Icons.arrow_forward_rounded
                                    : Icons.emoji_events_rounded,
                                size: 24,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

}
