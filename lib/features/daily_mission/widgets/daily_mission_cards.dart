import 'package:flutter/material.dart';
import 'package:faseeh_kids/core/utils/responsive.dart';
import 'package:faseeh_kids/features/daily_mission/logic/daily_mission_engine.dart';
import 'package:faseeh_kids/core/theme/app_semantic_colors.dart';

class DailyMissionHeroProgressCard extends StatelessWidget {
  final DailyMissionPlan plan;
  final bool isCompact;
  final bool isTablet;

  const DailyMissionHeroProgressCard({
    super.key,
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
          colors: [Color(0xFF115E59), AppSemanticColors.tealDeep], // WCAG AA+ vs white
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(isShortLandscape ? 18 : 24),
        boxShadow: [
          BoxShadow(
            color: AppSemanticColors.tealDeep.withValues(alpha: 0.28),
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
                            AppSemanticColors.brightYellow,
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
                          DailyMissionMetaChip(
                            icon: Icons.local_fire_department_rounded,
                            label: plan.streakDays == 1
                                ? 'يوم واحد متواصل'
                                : (plan.streakDays > 1
                                    ? '${plan.streakDays} أيام متواصلة'
                                    : 'ابدأ سلسلتك اليوم'),
                            iconColor: AppSemanticColors.brightYellow,
                          ),
                          DailyMissionMetaChip(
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
                DailyMissionMetaChip(
                  icon: Icons.local_fire_department_rounded,
                  label: plan.streakDays == 1
                      ? 'يوم واحد متواصل'
                      : (plan.streakDays > 1
                          ? '${plan.streakDays} أيام متواصلة'
                          : 'ابدأ سلسلتك اليوم'),
                  iconColor: AppSemanticColors.brightYellow,
                ),
                DailyMissionMetaChip(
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

class DailyMissionMetaChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconColor;

  const DailyMissionMetaChip({
    super.key,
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

class DailyMissionStepCard extends StatelessWidget {
  final int stepIndex;
  final DailyMissionStep step;
  final bool isCompact;
  final bool isTablet;
  final VoidCallback onStart;

  const DailyMissionStepCard({
    super.key,
    required this.stepIndex,
    required this.step,
    required this.isCompact,
    required this.isTablet,
    required this.onStart,
  });

  (Color, IconData, String) get _style {
    switch (step.type) {
      case DailyMissionStepType.sm2Review:
        return (AppSemanticColors.tealDeep, Icons.replay_rounded, 'مراجعة ذكية');
      case DailyMissionStepType.nextLetter:
        return (AppSemanticColors.blueDeep, Icons.auto_stories_rounded, 'درس جديد');
      case DailyMissionStepType.quickChallenge:
        return (AppSemanticColors.amberDark, Icons.quiz_rounded, 'تحدٍّ سريع');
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
                color: done ? AppSemanticColors.greenDeep : accent.withValues(alpha: 0.25),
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
                        color: done ? AppSemanticColors.greenDeep : accent,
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
                                  color: (done ? AppSemanticColors.greenDeep : accent)
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '$stepIndex. $tag',
                                  style: TextStyle(
                                    color: done ? AppSemanticColors.greenDeep : accent,
                                    fontFamily: 'NotoNaskhArabic',
                                    fontWeight: FontWeight.w800,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ),
                              Text(
                                '${step.estimatedMinutes} د',
                                style: const TextStyle(
                                  color: AppSemanticColors.slateMuted,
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
                              color: AppSemanticColors.slateTitle,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            step.subtitleAr,
                            style: const TextStyle(
                              fontFamily: 'NotoNaskhArabic',
                              fontSize: 13.5,
                              color: AppSemanticColors.slateBody,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            step.rationaleAr,
                            style: const TextStyle(
                              fontFamily: 'NotoNaskhArabic',
                              fontSize: 12,
                              color: AppSemanticColors.slateMuted,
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
                      backgroundColor: done ? AppSemanticColors.greenDeep : accent,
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

class DailyMissionAllDoneBanner extends StatelessWidget {
  final int streakDays;

  const DailyMissionAllDoneBanner({super.key, required this.streakDays});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppSemanticColors.emeraldTint,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppSemanticColors.greenDeep, width: 2),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.emoji_events_rounded,
            color: AppSemanticColors.amberDeep,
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

class DailyMissionSm2InfoFooter extends StatelessWidget {
  final int dueCount;

  const DailyMissionSm2InfoFooter({super.key, required this.dueCount});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppSemanticColors.slateBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.psychology_rounded,
            color: AppSemanticColors.tealDeep,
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
                color: AppSemanticColors.slateBody,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
