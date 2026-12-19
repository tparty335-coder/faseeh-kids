import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:faseeh_kids/core/services/analytics_service.dart';
import 'package:faseeh_kids/core/services/child_profiles_service.dart';
import 'package:faseeh_kids/core/services/sync_queue_service.dart';
import 'package:faseeh_kids/core/services/mastery_repository.dart';
import 'package:faseeh_kids/core/utils/app_error_reporter.dart';
import 'package:faseeh_kids/core/utils/constants.dart';
import 'package:faseeh_kids/features/assessment/logic/assessment_provider.dart';
import 'package:faseeh_kids/features/daily_mission/logic/daily_mission_engine.dart';
import 'package:faseeh_kids/features/home/logic/home_provider.dart';
import 'package:faseeh_kids/features/lessons/data/arabic_letters_data.dart';

/// حالة تقدّم «مهمة اليوم» المحفوظة محلياً في Hive مع تصفير تلقائي عند منتصف الليل.
class DailyMissionProgressState {
  final String dateKey;
  final Set<String> completedStepIds;
  final String? lastAllDoneDateKey;
  final int streakDays;

  const DailyMissionProgressState({
    required this.dateKey,
    this.completedStepIds = const {},
    this.lastAllDoneDateKey,
    this.streakDays = 0,
  });

  DailyMissionProgressState copyWith({
    String? dateKey,
    Set<String>? completedStepIds,
    String? lastAllDoneDateKey,
    int? streakDays,
  }) {
    return DailyMissionProgressState(
      dateKey: dateKey ?? this.dateKey,
      completedStepIds: completedStepIds ?? this.completedStepIds,
      lastAllDoneDateKey: lastAllDoneDateKey ?? this.lastAllDoneDateKey,
      streakDays: streakDays ?? this.streakDays,
    );
  }

  Map<String, dynamic> toJson() => {
        'dateKey': dateKey,
        'completedStepIds': completedStepIds.toList(),
        'lastAllDoneDateKey': lastAllDoneDateKey,
        'streakDays': streakDays,
      };

  factory DailyMissionProgressState.fromJson(
    Map<String, dynamic> json, {
    required String todayKey,
    required String yesterdayKey,
  }) {
    final storedDate = json['dateKey']?.toString() ?? '';
    final lastAllDone = json['lastAllDoneDateKey']?.toString();
    final rawStreak = (json['streakDays'] as num?)?.toInt() ?? 0;

    final activeStreak = (lastAllDone == todayKey || lastAllDone == yesterdayKey)
        ? rawStreak
        : 0;

    if (storedDate != todayKey) {
      return DailyMissionProgressState(
        dateKey: todayKey,
        completedStepIds: const {},
        lastAllDoneDateKey: lastAllDone,
        streakDays: activeStreak,
      );
    }

    final rawIds = (json['completedStepIds'] as List?) ?? const [];
    return DailyMissionProgressState(
      dateKey: todayKey,
      completedStepIds: rawIds.map((e) => e.toString()).toSet(),
      lastAllDoneDateKey: lastAllDone,
      streakDays: activeStreak,
    );
  }
}

class DailyMissionProgressNotifier extends Notifier<DailyMissionProgressState> {
  static const String _storageKey = 'daily_mission_state_v1';

  String _scopedKey(String profileId) =>
      ChildProfilesState.scopedKey(_storageKey, profileId);

  @override
  DailyMissionProgressState build() {
    final activeId = ref.watch(activeChildIdProvider);
    final now = DateTime.now();
    final todayKey = DailyMissionEngine.dateKeyFor(now);
    final yesterdayKey = DailyMissionEngine.dateKeyFor(
      now.subtract(const Duration(days: 1)),
    );
    final initial = _load(
      key: _scopedKey(activeId),
      todayKey: todayKey,
      yesterdayKey: yesterdayKey,
    );

    // إجبار مزوّدات الطفل النشط على التحديث المتزامن قبل ربط المستمعين
    // حتى لا يُفسَّر التبديل بين الأشقاء كتقدّم جديد للطفل الآخر.
    ref.read(masteryProvider);
    ref.read(completedLettersProvider);
    ref.read(assessmentDiagnosticsProvider);

    // تحديث تلقائي حقيقي عند إتمام خطوة مراجعة/درس/تحدّي دون أي استيراد دائري
    ref.listen(masteryProvider, (prev, next) {
      if (prev == null || state.completedStepIds.contains('review')) return;
      final today = DailyMissionEngine.dateKeyFor(DateTime.now());
      final prevPlan = DailyMissionEngine.buildPlan(
        allLetters: arabicLetters.map((l) => l.letter).toList(),
        completedLetters: ref.read(completedLettersProvider).toSet(),
        masteryRecords: prev,
        weakLetters: ref.read(assessmentDiagnosticsProvider).weakLetters,
        completedStepIdsToday: state.completedStepIds,
        streakDays: state.streakDays,
      );
      final reviewStep = prevPlan.steps.firstWhere(
        (s) => s.type == DailyMissionStepType.sm2Review,
      );
      final skillId = MasteryNotifier.skillIdForLetter(reviewStep.primaryLetter);
      final prevRec = prev[skillId];
      final nextRec = next[skillId];
      if (nextRec != null &&
          DailyMissionEngine.dateKeyFor(nextRec.lastPracticed) == today &&
          prevRec?.lastPracticed != nextRec.lastPracticed) {
        markStepCompleted('review');
      }
    });

    ref.listen(completedLettersProvider, (prev, next) {
      if (prev == null ||
          next.length <= prev.length ||
          state.completedStepIds.contains('lesson')) {
        return;
      }
      final added = next.where((l) => !prev.contains(l)).toSet();
      if (added.isEmpty) return;
      final prevPlan = DailyMissionEngine.buildPlan(
        allLetters: arabicLetters.map((l) => l.letter).toList(),
        completedLetters: prev.toSet(),
        masteryRecords: ref.read(masteryProvider),
        weakLetters: ref.read(assessmentDiagnosticsProvider).weakLetters,
        completedStepIdsToday: state.completedStepIds,
        streakDays: state.streakDays,
      );
      final lessonStep = prevPlan.steps.firstWhere(
        (s) => s.type == DailyMissionStepType.nextLetter,
      );
      if (added.contains(lessonStep.primaryLetter)) {
        markStepCompleted('lesson');
      }
    });

    ref.listen(assessmentDiagnosticsProvider, (prev, next) {
      if (prev == null) return;
      if (next.totalSessionsCompleted > prev.totalSessionsCompleted) {
        markStepCompleted('challenge');
      }
    });

    return initial;
  }

  DailyMissionProgressState _load({
    required String key,
    required String todayKey,
    required String yesterdayKey,
  }) {
    try {
      if (Hive.isBoxOpen(AppConstants.lessonProgressBox)) {
        final raw = Hive.box(AppConstants.lessonProgressBox).get(key);
        if (raw is String && raw.isNotEmpty) {
          final decoded = jsonDecode(raw);
          if (decoded is Map<String, dynamic>) {
            return DailyMissionProgressState.fromJson(
              decoded,
              todayKey: todayKey,
              yesterdayKey: yesterdayKey,
            );
          }
        }
      }
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'daily_mission_load');
    }
    return DailyMissionProgressState(dateKey: todayKey);
  }

  void _save(DailyMissionProgressState next) {
    try {
      if (Hive.isBoxOpen(AppConstants.lessonProgressBox)) {
        final key = _scopedKey(ref.read(activeChildIdProvider));
        Hive.box(AppConstants.lessonProgressBox)
            .put(key, jsonEncode(next.toJson()));
      }
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'daily_mission_save');
    }
  }

  void _ensureToday() {
    final now = DateTime.now();
    final todayKey = DailyMissionEngine.dateKeyFor(now);
    if (state.dateKey != todayKey) {
      final yesterdayKey = DailyMissionEngine.dateKeyFor(
        now.subtract(const Duration(days: 1)),
      );
      final activeStreak = (state.lastAllDoneDateKey == yesterdayKey)
          ? state.streakDays
          : 0;
      state = DailyMissionProgressState(
        dateKey: todayKey,
        completedStepIds: const {},
        lastAllDoneDateKey: state.lastAllDoneDateKey,
        streakDays: activeStreak,
      );
    }
  }

  void markStepCompleted(String stepId) {
    _ensureToday();
    if (state.completedStepIds.contains(stepId)) return;

    final updatedIds = {...state.completedStepIds, stepId};
    String? nextLastAllDone = state.lastAllDoneDateKey;
    int nextStreak = state.streakDays;

    const allStepIds = {'review', 'lesson', 'challenge'};
    if (allStepIds.every(updatedIds.contains) &&
        state.lastAllDoneDateKey != state.dateKey) {
      final yesterdayKey = DailyMissionEngine.dateKeyFor(
        DateTime.now().subtract(const Duration(days: 1)),
      );
      nextStreak = (state.lastAllDoneDateKey == yesterdayKey)
          ? state.streakDays + 1
          : 1;
      nextLastAllDone = state.dateKey;
      AnalyticsService.log(
        AnalyticsEvent.dailyMissionCompleted,
        params: {'streak': '$nextStreak'},
      );
    }

    final next = state.copyWith(
      completedStepIds: updatedIds,
      lastAllDoneDateKey: nextLastAllDone,
      streakDays: nextStreak,
    );
    state = next;
    _save(next);
    SyncQueueService.markDirty('mission');
  }
}

final dailyMissionProgressProvider =
    NotifierProvider<DailyMissionProgressNotifier, DailyMissionProgressState>(
  DailyMissionProgressNotifier.new,
);

/// الخطة الحية لـ «مهمة اليوم» مشتقة من SM-2 والتقدّم والتشخيص الحقيقي
final dailyMissionProvider = Provider<DailyMissionPlan>((ref) {
  final completedLetters = ref.watch(completedLettersProvider).toSet();
  final masteryRecords = ref.watch(masteryProvider);
  final diagnostics = ref.watch(assessmentDiagnosticsProvider);
  final progress = ref.watch(dailyMissionProgressProvider);

  return DailyMissionEngine.buildPlan(
    allLetters: arabicLetters.map((l) => l.letter).toList(),
    completedLetters: completedLetters,
    masteryRecords: masteryRecords,
    weakLetters: diagnostics.weakLetters,
    completedStepIdsToday: progress.completedStepIds,
    streakDays: progress.streakDays,
  );
});
