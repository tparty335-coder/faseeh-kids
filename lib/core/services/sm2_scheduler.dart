import 'dart:math';
import 'package:faseeh_kids/shared/models/mastery_record.dart';

/// Child-adapted SM-2 spaced repetition scheduler built directly on [MasteryRecord].
/// Keeps intervals gentle (1 day → 3 days → 6+ days, capped at 30 days) so children
/// retain Arabic letters and words without discouraging resets.
class Sm2Scheduler {
  Sm2Scheduler._();

  static const double minEaseFactor = 1.3;
  static const int maxIntervalDays = 30;

  /// Returns an updated [MasteryRecord] after a recall attempt.
  /// [quality]: 0–5 (0–2 = failed/needs review, 3 = hard, 4 = good, 5 = fluent).
  static MasteryRecord review({
    required MasteryRecord current,
    required int quality,
    DateTime? now,
  }) {
    final timestamp = now ?? DateTime.now();
    final q = quality.clamp(0, 5);

    double ease = current.easeFactor + (0.1 - (5 - q) * (0.08 + (5 - q) * 0.02));
    ease = max(minEaseFactor, double.parse(ease.toStringAsFixed(2)));

    if (q < 3) {
      final level = current.level == MasteryLevel.mastered ||
              current.level == MasteryLevel.reinforced
          ? MasteryLevel.practiced
          : MasteryLevel.learning;
      return current.copyWith(
        level: level,
        consecutiveCorrect: 0,
        lastPracticed: timestamp,
        nextReview: timestamp.add(const Duration(days: 1)),
        easeFactor: ease,
        intervalDays: 1,
      );
    }

    final nextConsecutive = current.consecutiveCorrect + 1;
    final int nextInterval;
    if (nextConsecutive == 1) {
      nextInterval = 1;
    } else if (nextConsecutive == 2) {
      nextInterval = 3;
    } else {
      nextInterval = min(
        maxIntervalDays,
        max(current.intervalDays + 1, (current.intervalDays * ease).round()),
      );
    }

    final MasteryLevel nextLevel;
    if ((current.level == MasteryLevel.mastered ||
            current.level == MasteryLevel.reinforced) &&
        nextConsecutive >= 6) {
      nextLevel = MasteryLevel.reinforced;
    } else if (nextConsecutive >= 5) {
      nextLevel = MasteryLevel.mastered;
    } else if (nextConsecutive >= 3) {
      nextLevel = MasteryLevel.practiced;
    } else {
      nextLevel = MasteryLevel.learning;
    }

    return current.copyWith(
      level: nextLevel,
      consecutiveCorrect: nextConsecutive,
      lastPracticed: timestamp,
      nextReview: timestamp.add(Duration(days: nextInterval)),
      easeFactor: ease,
      intervalDays: nextInterval,
    );
  }

  /// Returns skills that are due for review right now, ordered most-overdue first.
  static List<MasteryRecord> pickDueSkills(
    Iterable<MasteryRecord> records, {
    DateTime? now,
    int limit = 5,
  }) {
    final timestamp = now ?? DateTime.now();
    final due = records
        .where((r) => !r.nextReview.isAfter(timestamp))
        .toList()
      ..sort((a, b) => a.nextReview.compareTo(b.nextReview));
    if (due.length <= limit) return due;
    return due.sublist(0, limit);
  }
}
