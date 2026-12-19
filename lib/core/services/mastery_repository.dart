import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:faseeh_kids/core/services/child_profiles_service.dart';
import 'package:faseeh_kids/core/services/sm2_scheduler.dart';
import 'package:faseeh_kids/core/services/sync_queue_service.dart';
import 'package:faseeh_kids/core/utils/app_error_reporter.dart';
import 'package:faseeh_kids/core/utils/constants.dart';
import 'package:faseeh_kids/shared/models/mastery_record.dart';

/// مستودع إتقان الحروف المعتمد على خوارزمية SM-2 للتكرار المتباعد.
/// يحفظ بيانات `easeFactor`, `intervalDays`, `nextReview` محلياً في Hive
/// حتى تستفيد منها واجهة «مهمة اليوم» وتقارير أولياء الأمور بشكل حقيقي 100%.
class MasteryNotifier extends Notifier<Map<String, MasteryRecord>> {
  static const String _storageKey = 'sm2_mastery_v1';

  static String skillIdForLetter(String letter) => 'letter_$letter';

  static String? letterFromSkillId(String skillId) {
    if (!skillId.startsWith('letter_')) return null;
    final letter = skillId.substring('letter_'.length);
    return letter.isEmpty ? null : letter;
  }

  String _scopedKey(String profileId) =>
      ChildProfilesState.scopedKey(_storageKey, profileId);

  @override
  Map<String, MasteryRecord> build() {
    final activeId = ref.watch(activeChildIdProvider);
    return _loadFromHive(_scopedKey(activeId));
  }

  Map<String, MasteryRecord> _loadFromHive(String key) {
    try {
      if (Hive.isBoxOpen(AppConstants.masteryRecordBox)) {
        final raw = Hive.box(AppConstants.masteryRecordBox).get(key);
        if (raw is String && raw.isNotEmpty) {
          final decoded = jsonDecode(raw);
          if (decoded is Map<String, dynamic>) {
            final result = <String, MasteryRecord>{};
            for (final entry in decoded.entries) {
              if (entry.value is Map) {
                result[entry.key] = MasteryRecord.fromJson(
                  Map<String, dynamic>.from(entry.value as Map),
                );
              }
            }
            return result;
          }
        }
      }
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'sm2_mastery_load');
    }
    return const {};
  }

  void _saveToHive(Map<String, MasteryRecord> next) {
    try {
      if (Hive.isBoxOpen(AppConstants.masteryRecordBox)) {
        final key = _scopedKey(ref.read(activeChildIdProvider));
        final encoded = {
          for (final entry in next.entries) entry.key: entry.value.toJson(),
        };
        Hive.box(AppConstants.masteryRecordBox).put(key, jsonEncode(encoded));
      }
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'sm2_mastery_save');
    }
  }

  /// يسجّل محاولة تعلّم أو مراجعة لحرف معيّن باستخدام جدول SM-2 المعدّل للأطفال.
  MasteryRecord recordAttempt({
    required String letter,
    required int quality,
    DateTime? now,
  }) {
    final timestamp = now ?? DateTime.now();
    final skillId = skillIdForLetter(letter);
    final current = state[skillId] ??
        MasteryRecord(
          skillId: skillId,
          lastPracticed: timestamp,
          nextReview: timestamp,
        );
    final updated = Sm2Scheduler.review(
      current: current,
      quality: quality,
      now: timestamp,
    );
    final next = Map<String, MasteryRecord>.from(state)..[skillId] = updated;
    state = next;
    _saveToHive(next);
    SyncQueueService.markDirty('mastery');
    return updated;
  }

  /// يعيد الحروف المستحقة للمراجعة اليوم مرتّبة من الأكثر تأخّراً.
  List<String> pickDueLetters({DateTime? now, int limit = 5}) {
    final dueRecords = Sm2Scheduler.pickDueSkills(
      state.values,
      now: now,
      limit: limit,
    );
    return dueRecords
        .map((r) => letterFromSkillId(r.skillId))
        .whereType<String>()
        .toList();
  }
}

final masteryProvider =
    NotifierProvider<MasteryNotifier, Map<String, MasteryRecord>>(
  MasteryNotifier.new,
);
