import 'package:faseeh_kids/core/services/mastery_repository.dart';
import 'package:faseeh_kids/core/services/sm2_scheduler.dart';
import 'package:faseeh_kids/shared/models/mastery_record.dart';

/// نوع الخطوة داخل «مهمة اليوم» التكيّفية (5 دقائق يومياً)
enum DailyMissionStepType {
  sm2Review,
  nextLetter,
  quickChallenge,
}

/// خطوة واحدة واضحة وقابلة للتنفيذ الفوري داخل «مهمة اليوم»
class DailyMissionStep {
  final String id;
  final DailyMissionStepType type;
  final String titleAr;
  final String subtitleAr;
  final String rationaleAr;
  final int estimatedMinutes;
  final List<String> targetLetters;
  final bool isCompleted;

  const DailyMissionStep({
    required this.id,
    required this.type,
    required this.titleAr,
    required this.subtitleAr,
    required this.rationaleAr,
    required this.estimatedMinutes,
    required this.targetLetters,
    required this.isCompleted,
  });

  String get primaryLetter => targetLetters.isNotEmpty ? targetLetters.first : 'أ';
}

/// خطة «مهمة اليوم» الكاملة المبنية من بيانات SM-2 والتقدّم الحقيقي في Hive
class DailyMissionPlan {
  final String dateKey;
  final List<DailyMissionStep> steps;
  final int dueCount;
  final int streakDays;

  const DailyMissionPlan({
    required this.dateKey,
    required this.steps,
    required this.dueCount,
    required this.streakDays,
  });

  int get completedCount => steps.where((s) => s.isCompleted).length;
  int get totalMinutes => steps.fold<int>(0, (sum, s) => sum + s.estimatedMinutes);
  double get progress => steps.isEmpty ? 0.0 : completedCount / steps.length;
  bool get isAllDone => steps.isNotEmpty && completedCount == steps.length;
}

/// محرك نقي لتوليد «مهمة اليوم» التكيّفية بدون أي اعتماد على الواجهة (سهل الاختبار)
class DailyMissionEngine {
  DailyMissionEngine._();

  static String dateKeyFor(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DailyMissionPlan buildPlan({
    required List<String> allLetters,
    required Set<String> completedLetters,
    required Map<String, MasteryRecord> masteryRecords,
    required List<String> weakLetters,
    required Set<String> completedStepIdsToday,
    required int streakDays,
    DateTime? now,
  }) {
    final today = now ?? DateTime.now();
    final dateKey = dateKeyFor(today);
    final safeLetters = allLetters.isNotEmpty ? allLetters : const ['أ'];

    // 1. الحروف المستحقة اليوم وفق جدولة SM-2
    final dueRecords = Sm2Scheduler.pickDueSkills(
      masteryRecords.values,
      now: today,
      limit: 28,
    );
    final dueLetters = dueRecords
        .map((r) => MasteryNotifier.letterFromSkillId(r.skillId))
        .whereType<String>()
        .where(safeLetters.contains)
        .toList();

    final String reviewLetter;
    final String reviewRationale;
    if (dueLetters.isNotEmpty) {
      reviewLetter = dueLetters.first;
      reviewRationale = 'حان موعد مراجعته وفق التكرار المتباعد (SM-2)';
    } else if (weakLetters.isNotEmpty) {
      reviewLetter = weakLetters.first;
      reviewRationale = 'يحتاج تقوية إضافية بناءً على نتائجك الأخيرة';
    } else if (completedLetters.isNotEmpty) {
      reviewLetter = completedLetters.last;
      reviewRationale = 'تثبيت سريع لآخر حرف أنجزته';
    } else {
      reviewLetter = safeLetters.first;
      reviewRationale = 'انطلاقة دافئة لحرف البداية';
    }

    // 2. الحرف التالي غير المكتمل في المنهج (أو أضعف حرف سهولةً بعد إكمال 28/28)
    String nextLetter = safeLetters.firstWhere(
      (l) => !completedLetters.contains(l),
      orElse: () => '',
    );
    String nextRationale;
    if (nextLetter.isNotEmpty) {
      nextRationale = 'خطوتك الجديدة في رحلة الـ 28 حرفاً';
    } else {
      // جميع الحروف مكتملة: نختار الحرف الأقل easeFactor لتقويته
      final sorted = masteryRecords.values.toList()
        ..sort((a, b) => a.easeFactor.compareTo(b.easeFactor));
      final fallback = sorted.isNotEmpty
          ? MasteryNotifier.letterFromSkillId(sorted.first.skillId)
          : null;
      nextLetter = (fallback != null && safeLetters.contains(fallback))
          ? fallback
          : safeLetters.first;
      nextRationale = 'أكملت كل الحروف! وقت تعزيز الطلاقة والإتقان';
    }

    // 3. تحدّي التثبيت السريع (5 أسئلة متكيّفة)
    final challengeTargets = <String>{
      reviewLetter,
      nextLetter,
      ...weakLetters.take(2),
    }.toList();

    String disp(String ch) => ch == 'ه' ? 'هـ' : ch;

    final steps = [
      DailyMissionStep(
        id: 'review',
        type: DailyMissionStepType.sm2Review,
        titleAr: 'مراجعة سريعة لحرف (${disp(reviewLetter)})',
        subtitleAr: 'تذكّر الصوت والكلمة بأقل جهد',
        rationaleAr: reviewRationale,
        estimatedMinutes: 1,
        targetLetters: [reviewLetter],
        isCompleted: completedStepIdsToday.contains('review'),
      ),
      DailyMissionStep(
        id: 'lesson',
        type: DailyMissionStepType.nextLetter,
        titleAr: 'تعلّم حرف (${disp(nextLetter)})',
        subtitleAr: 'قصة، أصوات، كتابة وألعاب تفاعلية',
        rationaleAr: nextRationale,
        estimatedMinutes: 2,
        targetLetters: [nextLetter],
        isCompleted: completedStepIdsToday.contains('lesson'),
      ),
      DailyMissionStep(
        id: 'challenge',
        type: DailyMissionStepType.quickChallenge,
        titleAr: 'تحدّي الـ 5 أسئلة السريع',
        subtitleAr:
            'تمارين ذكية على: ${challengeTargets.map((l) => "(${disp(l)})").join(" • ")}',
        rationaleAr: 'يثبّت الذاكرة طويلة المدى ويحدّث جدول SM-2',
        estimatedMinutes: 2,
        targetLetters: challengeTargets,
        isCompleted: completedStepIdsToday.contains('challenge'),
      ),
    ];

    return DailyMissionPlan(
      dateKey: dateKey,
      steps: steps,
      dueCount: dueLetters.length,
      streakDays: streakDays,
    );
  }
}
