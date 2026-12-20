part of 'placement_test_screen.dart';

extension _PlacementTestViews on _PlacementTestScreenState {
  Widget _buildAudioFirstBody(_PlacementQuestion question, bool isCompact) {
    return Column(
      key: ValueKey('audio_q_$_currentQuestion'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // بطاقة السماع الرئيسية الكبيرة (تعمل بالضغط لإعادة نطق السؤال فوراً)
        Material(
          color: _isPlayingAudio
              ? AppColors.primaryDay.withValues(alpha: 0.14)
              : Colors.white,
          borderRadius: BorderRadius.circular(24),
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: _playCurrentQuestionAudio,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: 20,
                vertical: isCompact ? 18 : 24,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: AppColors.primaryDay.withValues(alpha: _isPlayingAudio ? 0.9 : 0.35),
                  width: _isPlayingAudio ? 2.6 : 1.8,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryDay.withValues(alpha: 0.10),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: isCompact ? 68 : 80,
                    height: isCompact ? 68 : 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primaryDay,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryDay.withValues(alpha: 0.35),
                          blurRadius: 16,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Icon(
                      _isPlayingAudio
                          ? Icons.graphic_eq_rounded
                          : Icons.volume_up_rounded,
                      color: Colors.white,
                      size: isCompact ? 34 : 40,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    question.prompt,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'NotoNaskhArabic',
                      fontSize: context.scaledFont(22, min: 18, max: 26),
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimaryDay,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'اضْغَطْ هُنَا لِإِعَادَةِ السَّمَاعِ',
                    style: TextStyle(
                      fontFamily: 'NotoNaskhArabic',
                      fontSize: context.scaledFont(13, min: 11, max: 15),
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryDay,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ).animate().fadeIn(duration: 280.ms).scale(begin: const Offset(0.96, 0.96)),

        SizedBox(height: isCompact ? 18 : 26),

        // شبكة 2×2 كبيرة وواضحة للحروف والصور بدون أي نصوص معقدة
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: question.options.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: isCompact ? 12 : 16,
            crossAxisSpacing: isCompact ? 12 : 16,
            childAspectRatio: isCompact ? 1.25 : 1.35,
          ),
          itemBuilder: (context, index) {
            return Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              elevation: 2,
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: () => _answer(index),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: AppColors.primaryDay.withValues(alpha: 0.28),
                      width: 2,
                    ),
                  ),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(10),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      question.options[index],
                      textDirection: TextDirection.rtl,
                      style: question.isEmojiOptions
                          ? TextStyle(fontSize: isCompact ? 46 : 56)
                          : TextStyle(
                              fontFamily: 'NotoNaskhArabic',
                              fontSize: isCompact ? 40 : 48,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textPrimaryDay,
                              height: 1.25,
                            ),
                    ),
                  ),
                ),
              ),
            ).animate(delay: Duration(milliseconds: index * 60)).fadeIn(duration: 240.ms);
          },
        ),
      ],
    );
  }

  Widget _buildReadingBody(_PlacementQuestion question, bool isCompact) {
    return Column(
      key: ValueKey('read_q_$_currentQuestion'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: isCompact ? 8 : 20),
        Text(
          question.prompt,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'NotoNaskhArabic',
            fontSize: context.scaledFont(28, min: 22, max: 32),
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimaryDay,
          ),
        )
            .animate()
            .fadeIn(duration: 350.ms)
            .slideY(begin: -0.08, end: 0),

        SizedBox(height: isCompact ? 24 : 36),

        ...List.generate(question.options.length, (index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: SizedBox(
              width: double.infinity,
              height: isCompact ? 56 : 62,
              child: ElevatedButton(
                onPressed: () => _answer(index),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.textPrimaryDay,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: AppColors.borderDay),
                  ),
                ),
                child: Text(
                  question.options[index],
                  style: const TextStyle(
                    fontFamily: 'NotoNaskhArabic',
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          )
              .animate(delay: Duration(milliseconds: index * 80))
              .fadeIn(duration: 280.ms)
              .slideX(begin: 0.08, end: 0);
        }),
      ],
    );
  }

  Widget _buildResultScreen() {
    final result = _result!;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final scoreCircleSize = (screenWidth * 0.4).clamp(120.0, 200.0);
    final scoreFontSize = (scoreCircleSize * 0.3).clamp(32.0, 60.0);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.backgroundDay,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: scoreCircleSize,
                    height: scoreCircleSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primaryDay.withValues(alpha: 0.15),
                      border: Border.all(color: AppColors.primaryDay, width: 4),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${result.correctCount}',
                            style: TextStyle(
                              fontSize: scoreFontSize,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryDay,
                            ),
                          ),
                          Text(
                            'من ${result.totalQuestions}',
                            style: const TextStyle(
                              fontFamily: 'NotoNaskhArabic',
                              fontSize: 16,
                              color: AppColors.textSecondaryDay,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ).animate().scale(
                    begin: const Offset(0.5, 0.5),
                    duration: 600.ms,
                    curve: Curves.elasticOut,
                  ),

                  const SizedBox(height: 32),

                  Text(
                    'مستواك: ${result.levelLabelAr}',
                    style: const TextStyle(
                      fontFamily: 'NotoNaskhArabic',
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimaryDay,
                    ),
                  ).animate().fadeIn(delay: 400.ms),

                  const SizedBox(height: 16),

                  const Text(
                    'رائع! سنبدأ من المكان المناسب لك',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'NotoNaskhArabic',
                      fontSize: 16,
                      color: AppColors.textSecondaryDay,
                    ),
                  ).animate().fadeIn(delay: 600.ms),

                  const SizedBox(height: 40),

                  SizedBox(
                    width: 200,
                    height: 64,
                    child: ElevatedButton(
                      onPressed: _finishTest,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryDay,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      child: const Text(
                        'هيا نبدأ!',
                        style: TextStyle(
                          fontFamily: 'NotoNaskhArabic',
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ).animate().fadeIn(delay: 800.ms).scale(begin: const Offset(0.9, 0.9)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
