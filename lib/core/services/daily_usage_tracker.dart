import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:faseeh_kids/core/services/child_profiles_service.dart';
import 'package:faseeh_kids/core/utils/app_error_reporter.dart';
import 'package:faseeh_kids/core/utils/constants.dart';

/// Immutable daily foreground usage state persisted locally via Hive.
class DailyUsageState {
  final String dateKey;
  final int usedSeconds;
  final int bonusMinutes;

  /// Real foreground usage seconds keyed by local date (`YYYY-MM-DD`).
  /// Retained for up to 35 days for weekly charts and streak tracking.
  final Map<String, int> historySeconds;

  const DailyUsageState({
    required this.dateKey,
    this.usedSeconds = 0,
    this.bonusMinutes = 0,
    this.historySeconds = const {},
  });

  int get usedMinutes => usedSeconds ~/ 60;

  int effectiveLimitMinutes(int baseLimitMinutes) =>
      baseLimitMinutes + bonusMinutes;

  bool isLimitReached(int baseLimitMinutes) {
    if (baseLimitMinutes <= 0) return false;
    return usedSeconds >= effectiveLimitMinutes(baseLimitMinutes) * 60;
  }

  /// Real minutes per day for the current Saturday → Friday week (length 7).
  List<double> weeklyMinutesSatToFri({DateTime? now}) {
    final today = now ?? DateTime.now();
    // Dart weekday: Mon=1 .. Fri=5, Sat=6, Sun=7.
    final daysSinceSaturday = (today.weekday + 1) % 7;
    final saturday = DateTime(today.year, today.month, today.day)
        .subtract(Duration(days: daysSinceSaturday));

    return List<double>.generate(7, (i) {
      final day = saturday.add(Duration(days: i));
      final key = formatLocalDateKey(day);
      final secs = key == dateKey ? usedSeconds : (historySeconds[key] ?? 0);
      return (secs / 60.0).floorToDouble();
    });
  }

  /// Consecutive days with at least [minActiveSeconds] of real foreground use.
  /// Returns 0 on a brand-new install before the child practices for 1 minute.
  int computeStreakDays({DateTime? now, int minActiveSeconds = 60}) {
    final today = now ?? DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final todayKey = formatLocalDateKey(todayDate);

    int secondsFor(DateTime d) {
      final k = formatLocalDateKey(d);
      return k == dateKey ? usedSeconds : (historySeconds[k] ?? 0);
    }

    // If today has not reached the threshold yet, allow streak to continue from yesterday.
    DateTime cursor = secondsFor(todayDate) >= minActiveSeconds
        ? todayDate
        : todayDate.subtract(const Duration(days: 1));

    int streak = 0;
    while (streak < 365 && secondsFor(cursor) >= minActiveSeconds) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    // Safety: ensure brand-new empty history reports 0.
    if (streak == 0 && todayKey == dateKey && usedSeconds >= minActiveSeconds) {
      return 1;
    }
    return streak;
  }

  DailyUsageState copyWith({
    String? dateKey,
    int? usedSeconds,
    int? bonusMinutes,
    Map<String, int>? historySeconds,
  }) {
    return DailyUsageState(
      dateKey: dateKey ?? this.dateKey,
      usedSeconds: usedSeconds ?? this.usedSeconds,
      bonusMinutes: bonusMinutes ?? this.bonusMinutes,
      historySeconds: historySeconds ?? this.historySeconds,
    );
  }
}

/// Formats a local calendar day as `YYYY-MM-DD`.
String formatLocalDateKey(DateTime dt) {
  final y = dt.year.toString().padLeft(4, '0');
  final m = dt.month.toString().padLeft(2, '0');
  final d = dt.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Tracks active foreground learning time for the current day and enforces
/// the parent-configured [dailyTimeLimit].
class DailyUsageNotifier extends Notifier<DailyUsageState> {
  static const String _dateKey = 'daily_usage_date';
  static const String _secondsKey = 'daily_usage_seconds';
  static const String _bonusDateKey = 'daily_bonus_date';
  static const String _bonusMinutesKey = 'daily_bonus_minutes';
  static const String _historyKey = 'daily_usage_history';
  static const int _flushIntervalSeconds = 15;
  static const int _maxHistoryDays = 35;

  int _pendingSinceFlush = 0;

  /// Overridable clock hook for deterministic unit testing.
  DateTime Function() nowProvider = DateTime.now;

  String _k(String base, String profileId) =>
      ChildProfilesState.scopedKey(base, profileId);

  @override
  DailyUsageState build() {
    final activeId = ref.watch(activeChildIdProvider);
    final now = nowProvider();
    final today = formatLocalDateKey(now);
    try {
      if (Hive.isBoxOpen(AppConstants.parentSettingsBox)) {
        final box = Hive.box(AppConstants.parentSettingsBox);
        final savedDate = box.get(_k(_dateKey, activeId)) as String?;
        final savedSeconds = (box.get(_k(_secondsKey, activeId)) as int?) ?? 0;
        final savedBonusDate = box.get(_k(_bonusDateKey, activeId)) as String?;
        final savedBonus = (box.get(_k(_bonusMinutesKey, activeId)) as int?) ?? 0;
        final rawHistory = box.get(_k(_historyKey, activeId));
        final history = <String, int>{};
        if (rawHistory is Map) {
          rawHistory.forEach((k, v) {
            if (k is String && v is int && v > 0) {
              history[k] = v;
            }
          });
        }
        if (savedDate != null && savedSeconds > 0) {
          history[savedDate] = savedSeconds;
        }
        final pruned = _pruneHistory(history, now);
        final todaySecs = savedDate == today && savedSeconds > 0 ? savedSeconds : 0;
        if (todaySecs > 0) {
          pruned[today] = todaySecs;
        }

        return DailyUsageState(
          dateKey: today,
          usedSeconds: todaySecs,
          bonusMinutes: savedBonusDate == today && savedBonus > 0 ? savedBonus : 0,
          historySeconds: Map<String, int>.unmodifiable(pruned),
        );
      }
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'daily_usage_load');
    }
    return DailyUsageState(dateKey: today);
  }

  Map<String, int> _pruneHistory(Map<String, int> input, DateTime now) {
    final cutoff = DateTime(now.year, now.month, now.day)
        .subtract(const Duration(days: _maxHistoryDays));
    final cutoffKey = formatLocalDateKey(cutoff);
    return Map<String, int>.fromEntries(
      input.entries.where((e) => e.key.compareTo(cutoffKey) >= 0),
    );
  }

  /// Advances today's foreground usage counter and rolls over cleanly at midnight.
  void tick({int deltaSeconds = 1}) {
    if (deltaSeconds <= 0) return;
    final now = nowProvider();
    final today = formatLocalDateKey(now);
    if (state.dateKey != today) {
      final updatedHistory = Map<String, int>.from(state.historySeconds);
      if (state.usedSeconds > 0) {
        updatedHistory[state.dateKey] = state.usedSeconds;
      }
      updatedHistory[today] = deltaSeconds;
      state = DailyUsageState(
        dateKey: today,
        usedSeconds: deltaSeconds,
        historySeconds: Map<String, int>.unmodifiable(_pruneHistory(updatedHistory, now)),
      );
      _pendingSinceFlush = 0;
      flush();
      return;
    }

    final nextSeconds = state.usedSeconds + deltaSeconds;
    final updatedHistory = Map<String, int>.from(state.historySeconds)
      ..[today] = nextSeconds;
    state = state.copyWith(
      usedSeconds: nextSeconds,
      historySeconds: Map<String, int>.unmodifiable(updatedHistory),
    );
    _pendingSinceFlush += deltaSeconds;
    if (_pendingSinceFlush >= _flushIntervalSeconds) {
      flush();
    }
  }

  /// Grants temporary extra minutes for today (e.g. from Parent Dashboard).
  void grantBonusMinutes(int minutes) {
    if (minutes <= 0) return;
    final today = formatLocalDateKey(nowProvider());
    if (state.dateKey != today) {
      final updatedHistory = Map<String, int>.from(state.historySeconds);
      if (state.usedSeconds > 0) {
        updatedHistory[state.dateKey] = state.usedSeconds;
      }
      state = DailyUsageState(
        dateKey: today,
        bonusMinutes: minutes,
        historySeconds: Map<String, int>.unmodifiable(updatedHistory),
      );
    } else {
      state = state.copyWith(bonusMinutes: state.bonusMinutes + minutes);
    }
    flush();
  }

  /// Resets today's accumulated usage and bonus minutes (preserving prior days).
  void resetToday() {
    final today = formatLocalDateKey(nowProvider());
    final updatedHistory = Map<String, int>.from(state.historySeconds)
      ..remove(today);
    state = DailyUsageState(
      dateKey: today,
      usedSeconds: 0,
      bonusMinutes: 0,
      historySeconds: Map<String, int>.unmodifiable(updatedHistory),
    );
    _pendingSinceFlush = 0;
    flush();
  }

  /// Persists the current counters and weekly history immediately to Hive.
  void flush() {
    _pendingSinceFlush = 0;
    try {
      if (Hive.isBoxOpen(AppConstants.parentSettingsBox)) {
        final box = Hive.box(AppConstants.parentSettingsBox);
        final historyToSave = Map<String, int>.from(state.historySeconds);
        if (state.usedSeconds > 0) {
          historyToSave[state.dateKey] = state.usedSeconds;
        }
        final activeId = ref.read(activeChildIdProvider);
        box.put(_k(_dateKey, activeId), state.dateKey);
        box.put(_k(_secondsKey, activeId), state.usedSeconds);
        box.put(_k(_bonusDateKey, activeId), state.dateKey);
        box.put(_k(_bonusMinutesKey, activeId), state.bonusMinutes);
        box.put(_k(_historyKey, activeId), historyToSave);
      }
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'daily_usage_flush');
    }
  }
}

final dailyUsageProvider =
    NotifierProvider<DailyUsageNotifier, DailyUsageState>(
  DailyUsageNotifier.new,
);
