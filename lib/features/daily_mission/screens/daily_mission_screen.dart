import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:faseeh_kids/core/router/app_router.dart';
import 'package:faseeh_kids/core/utils/responsive.dart';
import 'package:faseeh_kids/features/assessment/models/assessment_models.dart';
import 'package:faseeh_kids/features/daily_mission/logic/daily_mission_engine.dart';
import 'package:faseeh_kids/features/daily_mission/logic/daily_mission_provider.dart';
import 'package:faseeh_kids/features/lessons/data/arabic_letters_data.dart';
import 'package:faseeh_kids/features/lessons/logic/lesson_provider.dart';
import 'package:faseeh_kids/shared/widgets/faseeh_top_nav_bar.dart';
import 'package:faseeh_kids/features/daily_mission/widgets/daily_mission_cards.dart';
import 'package:faseeh_kids/core/theme/app_semantic_colors.dart';

/// واجهة «مهمة اليوم» التكيّفية (5 دقائق يومياً)
/// مبنية بالكامل على جدولة SM-2 الحقيقية والتشخيص المحفوظ في Hive.
class DailyMissionScreen extends ConsumerWidget {
  const DailyMissionScreen({super.key});

  static const Color _headerTeal = AppSemanticColors.tealDeep; // WCAG AA 5.47:1 vs white
  static const Color _bgCream = Color(0xFFFFFBF0);

  void _launchStep(BuildContext context, WidgetRef ref, DailyMissionStep step) {
    HapticFeedback.mediumImpact();
    if (step.type == DailyMissionStepType.quickChallenge) {
      context.push(
        AppRouter.assessmentSession,
        extra: AssessmentSessionArgs(
          mode: AssessmentSessionMode.remedialClinic,
          targetLetters: step.targetLetters,
          questionCount: 5,
          titleAr: 'تَحَدِّي مَهَمَّةِ الْيَوْمِ',
        ),
      );
      return;
    }

    final letterChar = step.primaryLetter;
    final letterData = arabicLetters.firstWhere(
      (l) => l.letter == letterChar,
      orElse: () => arabicLetters.first,
    );
    ref.read(currentLessonProvider.notifier).setLetter(letterData);
    context.push('/lesson/${letterData.letter}');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(dailyMissionProvider);
    final isCompact = context.isUltraCompact || context.isSmallPhone;
    final isTablet = context.isTablet;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _bgCream,
        body: SafeArea(
          child: Column(
            children: [
              const FaseehTopNavBar(
                titleAr: 'مَهَمَّةُ الْيَوْمِ',
                subtitleAr: 'خُطَّةٌ تَكَيُّفِيَّةٌ — 5 دَقَائِقَ يَوْمِيًّا',
                accentColor: _headerTeal,
                backgroundColor: _headerTeal,
                onColoredBackground: true,
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(
                    horizontal: isCompact ? 12 : (isTablet ? 28 : 16),
                    vertical: isCompact ? 12 : 20,
                  ),
                  child: ResponsiveContentFrame(
                    maxWidth: 760,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DailyMissionHeroProgressCard(
                          plan: plan,
                          isCompact: isCompact,
                          isTablet: isTablet,
                        ).animate().fadeIn(duration: 320.ms).slideY(begin: 0.08, end: 0),
                        SizedBox(height: isTablet ? 22 : 16),
                        if (plan.isAllDone) ...[
                          DailyMissionAllDoneBanner(streakDays: plan.streakDays)
                              .animate()
                              .scale(begin: const Offset(0.95, 0.95), duration: 350.ms),
                          SizedBox(height: isTablet ? 20 : 14),
                        ],
                        Text(
                          'خُطُوَاتُ الْيَوْمِ',
                          style: TextStyle(
                            fontFamily: 'NotoNaskhArabic',
                            fontSize: context.scaledFont(18, min: 15, max: 22),
                            fontWeight: FontWeight.w900,
                            color: AppSemanticColors.slateTitle,
                          ),
                        ),
                        const SizedBox(height: 10),
                        for (int i = 0; i < plan.steps.length; i++) ...[
                          DailyMissionStepCard(
                            stepIndex: i + 1,
                            step: plan.steps[i],
                            isCompact: isCompact,
                            isTablet: isTablet,
                            onStart: () => _launchStep(context, ref, plan.steps[i]),
                          )
                              .animate()
                              .fadeIn(delay: (80 * i).ms, duration: 300.ms)
                              .slideX(begin: 0.05, end: 0),
                          if (i < plan.steps.length - 1)
                            SizedBox(height: isTablet ? 14 : 10),
                        ],
                        SizedBox(height: isTablet ? 22 : 16),
                        DailyMissionSm2InfoFooter(dueCount: plan.dueCount),
                      ],
                    ),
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
