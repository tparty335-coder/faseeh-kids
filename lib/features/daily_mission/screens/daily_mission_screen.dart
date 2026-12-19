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

/// واجهة «مهمة اليوم» التكيّفية (5 دقائق يومياً)
/// مبنية بالكامل على جدولة SM-2 الحقيقية والتشخيص المحفوظ في Hive.
class DailyMissionScreen extends ConsumerWidget {
  const DailyMissionScreen({super.key});

  static const Color _headerTeal = Color(0xFF0F766E); // WCAG AA 5.47:1 vs white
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
                        _HeroProgressCard(
                          plan: plan,
                          isCompact: isCompact,
                          isTablet: isTablet,
                        ).animate().fadeIn(duration: 320.ms).slideY(begin: 0.08, end: 0),
                        SizedBox(height: isTablet ? 22 : 16),
                        if (plan.isAllDone) ...[
                          _AllDoneBanner(streakDays: plan.streakDays)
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
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 10),
                        for (int i = 0; i < plan.steps.length; i++) ...[
                          _MissionStepCard(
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
                        _Sm2InfoFooter(dueCount: plan.dueCount),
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

class _HeroProgressCard extends StatelessWidget {
  final DailyMissionPlan plan;
  final bool isCompact;
  final bool isTablet;

  const _HeroProgressCard({
    required this.plan,
    required this.isCompact,
    required this.isTablet,
  });

  @override
  Widget build(BuildContext context) {
    final pct = (plan.progress * 100).round();
    final isShortLandscape = MediaQuery.sizeOf(context).height < 460;

    return Container(
      padding: EdgeInsets.all(
        isShortLandscape ? 12 : (isCompact ? 16 : (isTablet ? 26 : 20)),
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF115E59), Color(0xFF0F766E)], // WCAG AA+ vs white
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(isShortLandscape ? 18 : 24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F766E).withValues(alpha: 0.28),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              // دائرة التقدم اليومي
              Semantics(
                label: 'تم إنجاز ${plan.completedCount} من ${plan.steps.length} خطوات',
                excludeSemantics: true,
                child: SizedBox(
                  width: isShortLandscape ? 54 : (isCompact ? 68 : (isTablet ? 88 : 78)),
                  height: isShortLandscape ? 54 : (isCompact ? 68 : (isTablet ? 88 : 78)),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox.expand(
                        child: CircularProgressIndicator(
                          value: plan.progress,
                          strokeWidth: isShortLandscape ? 5.5 : (isTablet ? 8 : 7),
                          backgroundColor: Colors.white.withValues(alpha: 0.22),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFFFDE047),
                          ),
                        ),
                      ),
                      Text(
                        '${plan.completedCount}/${plan.steps.length}',
                        style: TextStyle(
                          color: Colors.white,
                          fontFamily: 'NotoNaskhArabic',
                          fontWeight: FontWeight.w900,
                          fontSize: isShortLandscape ? 14 : (isCompact ? 16 : (isTablet ? 22 : 18)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: isCompact ? 12 : 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plan.isAllDone
                          ? 'أَنْجَزْتَ مَهَمَّةَ الْيَوْمِ!'
                          : 'جَاهِزٌ لِمُغَامَرَةِ الْيَوْمِ؟',
                      style: TextStyle(
                        color: Colors.white,
                        fontFamily: 'NotoNaskhArabic',
                        fontWeight: FontWeight.w900,
                        fontSize: context.scaledFont(
                          isShortLandscape ? 16 : (isTablet ? 22 : 18),
                          min: 14,
                          max: 24,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'إنجاز $pct% • حوالي ${plan.totalMinutes} دقائق فقط',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.94),
                        fontFamily: 'NotoNaskhArabic',
                        fontWeight: FontWeight.w600,
                        fontSize: context.scaledFont(isShortLandscape ? 12 : 13.5, min: 11.5, max: 16),
                      ),
                    ),
                    if (isShortLandscape) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          _MetaChip(
                            icon: Icons.local_fire_department_rounded,
                            label: plan.streakDays == 1
                                ? 'يوم واحد متواصل'
                                : (plan.streakDays > 1
                                    ? '${plan.streakDays} أيام متواصلة'
                                    : 'ابدأ سلسلتك اليوم'),
                            iconColor: const Color(0xFFFDE047),
                          ),
                          _MetaChip(
                            icon: Icons.schedule_rounded,
                            label: plan.dueCount > 0
                                ? '${plan.dueCount} للمراجعة (SM-2)'
                                : 'لا متأخرات اليوم',
                            iconColor: const Color(0xFF99F6E4),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (!isShortLandscape) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _MetaChip(
                  icon: Icons.local_fire_department_rounded,
                  label: plan.streakDays == 1
                      ? 'يوم واحد متواصل'
                      : (plan.streakDays > 1
                          ? '${plan.streakDays} أيام متواصلة'
                          : 'ابدأ سلسلتك اليوم'),
                  iconColor: const Color(0xFFFDE047),
                ),
                _MetaChip(
                  icon: Icons.schedule_rounded,
                  label: plan.dueCount > 0
                      ? '${plan.dueCount} مستحق للمراجعة (SM-2)'
                      : 'لا متأخرات اليوم',
                  iconColor: const Color(0xFF99F6E4),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconColor;

  const _MetaChip({
    required this.icon,
    required this.label,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 17),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontFamily: 'NotoNaskhArabic',
              fontWeight: FontWeight.w700,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _MissionStepCard extends StatelessWidget {
  final int stepIndex;
  final DailyMissionStep step;
  final bool isCompact;
  final bool isTablet;
  final VoidCallback onStart;

  const _MissionStepCard({
    required this.stepIndex,
    required this.step,
    required this.isCompact,
    required this.isTablet,
    required this.onStart,
  });

  (Color, IconData, String) get _style {
    switch (step.type) {
      case DailyMissionStepType.sm2Review:
        return (const Color(0xFF0F766E), Icons.replay_rounded, 'مراجعة ذكية');
      case DailyMissionStepType.nextLetter:
        return (const Color(0xFF1565C0), Icons.auto_stories_rounded, 'درس جديد');
      case DailyMissionStepType.quickChallenge:
        return (const Color(0xFF92400E), Icons.quiz_rounded, 'تحدٍّ سريع');
    }
  }

  @override
  Widget build(BuildContext context) {
    final (accent, icon, tag) = _style;
    final done = step.isCompleted;

    return Semantics(
      button: true,
      excludeSemantics: true,
      label: '${step.titleAr}. ${step.rationaleAr}. ${done ? "مكتملة" : "ابدأ الآن"}',
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        elevation: done ? 1 : 3,
        shadowColor: Colors.black.withValues(alpha: 0.08),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onStart,
          child: Container(
            padding: EdgeInsets.all(isCompact ? 14 : (isTablet ? 20 : 16)),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: done ? const Color(0xFF15803D) : accent.withValues(alpha: 0.25),
                width: done ? 2 : 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: isCompact ? 46 : 54,
                      height: isCompact ? 46 : 54,
                      decoration: BoxDecoration(
                        color: done ? const Color(0xFF15803D) : accent,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        done ? Icons.check_rounded : icon,
                        color: Colors.white,
                        size: isCompact ? 24 : 28,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: (done ? const Color(0xFF15803D) : accent)
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '$stepIndex. $tag',
                                  style: TextStyle(
                                    color: done ? const Color(0xFF15803D) : accent,
                                    fontFamily: 'NotoNaskhArabic',
                                    fontWeight: FontWeight.w800,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ),
                              Text(
                                '${step.estimatedMinutes} د',
                                style: const TextStyle(
                                  color: Color(0xFF475569),
                                  fontFamily: 'NotoNaskhArabic',
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text(
                            step.titleAr,
                            style: TextStyle(
                              fontFamily: 'NotoNaskhArabic',
                              fontWeight: FontWeight.w900,
                              fontSize: context.scaledFont(isTablet ? 19 : 16.5, min: 14, max: 21),
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            step.subtitleAr,
                            style: const TextStyle(
                              fontFamily: 'NotoNaskhArabic',
                              fontSize: 13.5,
                              color: Color(0xFF334155),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            step.rationaleAr,
                            style: const TextStyle(
                              fontFamily: 'NotoNaskhArabic',
                              fontSize: 12,
                              color: Color(0xFF475569),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: ElevatedButton(
                    onPressed: onStart,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: done ? const Color(0xFF15803D) : accent,
                      foregroundColor: Colors.white,
                      elevation: 1,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          done ? 'أَعِدِ التَّدْرِيبَ' : 'ابْدَأِ الْآنَ',
                          style: const TextStyle(
                            fontFamily: 'NotoNaskhArabic',
                            fontWeight: FontWeight.w800,
                            fontSize: 13.5,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          done ? Icons.refresh_rounded : Icons.arrow_forward_rounded,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AllDoneBanner extends StatelessWidget {
  final int streakDays;

  const _AllDoneBanner({required this.streakDays});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFECFDF5),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF15803D), width: 2),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.emoji_events_rounded,
            color: Color(0xFFB45309),
            size: 36,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              streakDays > 1
                  ? 'عمل رائع! أتممت خطوات اليوم ووصلت إلى $streakDays أيام متواصلة.'
                  : 'عمل رائع! أتممت جميع خطوات مهمة اليوم بنجاح.',
              style: const TextStyle(
                fontFamily: 'NotoNaskhArabic',
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: Color(0xFF064E3B),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Sm2InfoFooter extends StatelessWidget {
  final int dueCount;

  const _Sm2InfoFooter({required this.dueCount});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFCBD5E1)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.psychology_rounded,
            color: Color(0xFF0F766E),
            size: 24,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              dueCount > 0
                  ? 'تعمل مهمة اليوم بخوارزمية التكرار المتباعد (SM-2): لدينا حالياً $dueCount حرف مستحق للمراجعة لإبقائها راسخة في الذاكرة.'
                  : 'تتكيّف مهمة اليوم تلقائياً بعد كل درس أو اختبار باستخدام خوارزمية التكرار المتباعد (SM-2) المحفوظة محلياً على جهازك.',
              style: const TextStyle(
                fontFamily: 'NotoNaskhArabic',
                fontSize: 12.5,
                color: Color(0xFF334155),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
