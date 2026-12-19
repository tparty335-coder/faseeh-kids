import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:faseeh_kids/core/services/daily_usage_tracker.dart';
import 'package:faseeh_kids/features/assessment/logic/assessment_provider.dart';
import 'package:faseeh_kids/features/home/logic/home_provider.dart';

class BadgeModel {
  final String id;
  final String icon;
  final String name;
  final String description;
  final String category;
  final bool isEarned;
  final DateTime? dateEarned;

  const BadgeModel({
    required this.id,
    required this.icon,
    required this.name,
    required this.description,
    required this.category,
    this.isEarned = false,
    this.dateEarned,
  });
}

class ProgressStats {
  final int lettersMastered;
  final double completionPercentage;

  const ProgressStats({
    required this.lettersMastered,
    required this.completionPercentage,
  });
}

/// Real mastered/completed letters derived from actual lesson completions and
/// assessment accuracy (>= 80%), never from free-access unlock flags.
final masteredLettersProvider = Provider<Set<String>>((ref) {
  final completed = ref.watch(completedLettersProvider);
  final diag = ref.watch(assessmentDiagnosticsProvider);

  final mastered = <String>{...completed};
  diag.letterStats.forEach((letter, stat) {
    if (stat.attempts >= 1 && stat.accuracy >= 0.80) {
      mastered.add(letter);
    }
  });
  return mastered;
});

final progressStatsProvider = Provider<ProgressStats>((ref) {
  final count = ref.watch(masteredLettersProvider).length;
  return ProgressStats(
    lettersMastered: count,
    completionPercentage: (count / 28.0).clamp(0.0, 1.0),
  );
});

final xpProvider = Provider<int>((ref) {
  final masteredCount = ref.watch(masteredLettersProvider).length;
  final diag = ref.watch(assessmentDiagnosticsProvider);
  int quizCorrect = 0;
  for (final stat in diag.letterStats.values) {
    quizCorrect += stat.correct;
  }
  return masteredCount * 50 + quizCorrect * 10;
});

final streakProvider = Provider<int>((ref) {
  final usage = ref.watch(dailyUsageProvider);
  return usage.computeStreakDays();
});

final badgesProvider = Provider<List<BadgeModel>>((ref) {
  final mastered = ref.watch(masteredLettersProvider);
  final masteredCount = mastered.length;
  final streakDays = ref.watch(streakProvider);
  final hasQuiz = ref.watch(assessmentDiagnosticsProvider).unitResults.isNotEmpty;

  return [
    BadgeModel(
      id: 'explorer',
      icon: '🧭',
      name: 'المكتشف',
      description: 'أكملت أول درس أو اختبار بنجاح!',
      category: 'إنجازات',
      isEarned: masteredCount >= 1 || hasQuiz,
      dateEarned: (masteredCount >= 1 || hasQuiz) ? DateTime.now() : null,
    ),
    BadgeModel(
      id: 'alif_star',
      icon: '⭐',
      name: 'نجم الألف',
      description: 'أتقنت الحرف الأول',
      category: 'أحرف',
      isEarned: mastered.contains('أ'),
      dateEarned: mastered.contains('أ') ? DateTime.now() : null,
    ),
    BadgeModel(
      id: 'daily_flame',
      icon: '🔥',
      name: 'مشعل اليوم',
      description: 'تعلمت لـ 3 أيام متتالية',
      category: 'مثابرة',
      isEarned: streakDays >= 3,
      dateEarned: streakDays >= 3 ? DateTime.now() : null,
    ),
    BadgeModel(
      id: 'weekly_champion',
      icon: '🏆',
      name: 'بطل الأسبوع',
      description: 'تعلمت لـ 7 أيام متتالية',
      category: 'مثابرة',
      isEarned: streakDays >= 7,
      dateEarned: streakDays >= 7 ? DateTime.now() : null,
    ),
    BadgeModel(
      id: 'letter_expert',
      icon: '🎯',
      name: 'خبير الحروف',
      description: 'أتقنت 10 حروف',
      category: 'أحرف',
      isEarned: masteredCount >= 10,
      dateEarned: masteredCount >= 10 ? DateTime.now() : null,
    ),
    BadgeModel(
      id: 'diamond',
      icon: '💎',
      name: 'الماسي',
      description: 'أتقنت جميع الحروف الـ 28',
      category: 'أحرف',
      isEarned: masteredCount >= 28,
      dateEarned: masteredCount >= 28 ? DateTime.now() : null,
    ),
  ];
});
