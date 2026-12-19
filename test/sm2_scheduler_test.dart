import 'package:flutter_test/flutter_test.dart';
import 'package:faseeh_kids/core/services/sm2_scheduler.dart';
import 'package:faseeh_kids/shared/models/mastery_record.dart';

void main() {
  group('Sm2Scheduler', () {
    final baseTime = DateTime(2026, 12, 18, 9, 0);

    test('advances intervals gently across successful reviews and caps at 30 days', () {
      var record = MasteryRecord(
        skillId: 'letter_alif',
        lastPracticed: baseTime,
        nextReview: baseTime,
      );

      record = Sm2Scheduler.review(current: record, quality: 5, now: baseTime);
      expect(record.consecutiveCorrect, 1);
      expect(record.intervalDays, 1);
      expect(record.level, MasteryLevel.learning);

      record = Sm2Scheduler.review(current: record, quality: 4, now: baseTime);
      expect(record.consecutiveCorrect, 2);
      expect(record.intervalDays, 3);

      record = Sm2Scheduler.review(current: record, quality: 5, now: baseTime);
      expect(record.consecutiveCorrect, 3);
      expect(record.intervalDays, greaterThan(3));
      expect(record.level, MasteryLevel.practiced);

      for (int i = 0; i < 8; i++) {
        record = Sm2Scheduler.review(current: record, quality: 5, now: baseTime);
      }
      expect(record.intervalDays, lessThanOrEqualTo(Sm2Scheduler.maxIntervalDays));
      expect(record.level, MasteryLevel.reinforced);
    });

    test('resets interval gently on recall failure without losing practiced status for mastered skills', () {
      final mastered = MasteryRecord(
        skillId: 'letter_baa',
        level: MasteryLevel.mastered,
        consecutiveCorrect: 5,
        lastPracticed: baseTime,
        nextReview: baseTime.add(const Duration(days: 10)),
        easeFactor: 2.5,
        intervalDays: 10,
      );

      final updated = Sm2Scheduler.review(current: mastered, quality: 1, now: baseTime);
      expect(updated.consecutiveCorrect, 0);
      expect(updated.intervalDays, 1);
      expect(updated.level, MasteryLevel.practiced);
      expect(updated.easeFactor, greaterThanOrEqualTo(Sm2Scheduler.minEaseFactor));
      expect(updated.easeFactor, lessThan(2.5));
    });

    test('pickDueSkills returns overdue skills ordered oldest first', () {
      final oldest = MasteryRecord(
        skillId: 'letter_alif',
        lastPracticed: baseTime.subtract(const Duration(days: 5)),
        nextReview: baseTime.subtract(const Duration(days: 3)),
      );
      final recentDue = MasteryRecord(
        skillId: 'letter_baa',
        lastPracticed: baseTime.subtract(const Duration(days: 2)),
        nextReview: baseTime.subtract(const Duration(hours: 2)),
      );
      final future = MasteryRecord(
        skillId: 'letter_taa',
        lastPracticed: baseTime,
        nextReview: baseTime.add(const Duration(days: 4)),
      );

      final due = Sm2Scheduler.pickDueSkills([future, recentDue, oldest], now: baseTime, limit: 2);
      expect(due.map((r) => r.skillId).toList(), ['letter_alif', 'letter_baa']);
    });
  });
}
