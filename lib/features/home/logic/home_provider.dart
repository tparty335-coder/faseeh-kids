import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:faseeh_kids/core/services/analytics_service.dart';
import 'package:faseeh_kids/core/services/child_profiles_service.dart';
import 'package:faseeh_kids/core/services/mastery_repository.dart';
import 'package:faseeh_kids/core/utils/app_error_reporter.dart';
import 'package:faseeh_kids/core/utils/constants.dart';
import 'package:faseeh_kids/features/lessons/data/arabic_letters_data.dart';
import 'package:faseeh_kids/features/parent_dashboard/logic/parent_provider.dart';

/// Current active child profile name (reactive to sibling switching)
final currentChildProvider = Provider<String>((ref) {
  return ref.watch(
    childProfilesManagerProvider.select((s) => s.activeProfile.name),
  );
});

/// Progress Notifier — manages which letters are unlocked sequentially
/// Reads from / writes to Hive scoped per active sibling profile
class ProgressNotifier extends Notifier<List<String>> {
  static const String _hiveKey = 'unlocked_units';

  String get _scopedKey =>
      ChildProfilesState.scopedKey(_hiveKey, ref.read(activeChildIdProvider));

  @override
  List<String> build() {
    final activeId = ref.watch(activeChildIdProvider);
    final key = ChildProfilesState.scopedKey(_hiveKey, activeId);
    final allLetterChars = arabicLetters.map((l) => l.letter).toList();

    // Check if the parent explicitly disabled full review mode
    bool explicitlyDisabled = false;
    try {
      if (Hive.isBoxOpen(AppConstants.parentSettingsBox)) {
        final parentBox = Hive.box(AppConstants.parentSettingsBox);
        if (parentBox.get('unlockAllLettersForReview') == false) {
          explicitlyDisabled = true;
        }
      }
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'read_unlock_all_flag');
    }

    final unlockAll = ref.watch(
      parentSettingsProvider.select((s) => s.unlockAllLettersForReview),
    );

    if (!unlockAll || explicitlyDisabled) {
      try {
        if (Hive.isBoxOpen(AppConstants.lessonProgressBox)) {
          final box = Hive.box(AppConstants.lessonProgressBox);
          final stored = box.get(key);
          if (stored != null && stored is List && stored.isNotEmpty) {
            return List<String>.from(stored);
          }
        }
      } catch (e, stack) {
        AppErrorReporter.reportNonFatal(e, stack, reason: 'unlocked_units_load');
      }
      return [arabicLetters.first.letter];
    }

    // Default: all 28 letters unlocked for tester freedom of choice
    _persistAll(allLetterChars, key);
    return allLetterChars;
  }

  void _persistAll(List<String> all, String key) {
    try {
      if (Hive.isBoxOpen(AppConstants.lessonProgressBox)) {
        Hive.box(AppConstants.lessonProgressBox).put(key, all);
      }
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'unlocked_units_persist_all');
    }
  }

  /// Unlock the next letter after completing a lesson and record real completion + SM-2 review.
  void unlockNext(String completedLetter) {
    ref.read(completedLettersProvider.notifier).markCompleted(completedLetter);
    ref.read(masteryProvider.notifier).recordAttempt(
          letter: completedLetter,
          quality: 4,
        );
    final allLetters = arabicLetters.map((l) => l.letter).toList();
    final currentIndex = allLetters.indexOf(completedLetter);

    if (currentIndex >= 0 && currentIndex < allLetters.length - 1) {
      final nextLetter = allLetters[currentIndex + 1];
      if (!state.contains(nextLetter)) {
        state = [...state, nextLetter];
        _persist();
      }
    }
  }

  /// Unlock letters up to a specific index (e.g., from placement test)
  void unlockUpTo(int index) {
    final allLetters = arabicLetters.map((l) => l.letter).toList();
    final unlocked = allLetters.sublist(0, (index + 1).clamp(1, allLetters.length));
    state = unlocked;
    _persist();
  }

  /// Unlock all 28 letters
  void unlockAll() {
    state = arabicLetters.map((l) => l.letter).toList();
    _persist();
  }

  /// Reset all progress back to letter Alif
  void reset() {
    state = [arabicLetters.first.letter];
    _persist();
  }

  /// Persist to Hive
  void _persist() {
    try {
      if (Hive.isBoxOpen(AppConstants.lessonProgressBox)) {
        final box = Hive.box(AppConstants.lessonProgressBox);
        box.put(_scopedKey, state);
      }
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'unlocked_units_persist');
    }
  }
}

/// Provider for unlocked units — persisted in Hive
final unlockedUnitsProvider =
    NotifierProvider<ProgressNotifier, List<String>>(ProgressNotifier.new);

/// Tracks letters the child actually completed (separate from free-access unlock).
class CompletedLettersNotifier extends Notifier<List<String>> {
  static const String _hiveKey = 'completed_letters';

  String get _scopedKey =>
      ChildProfilesState.scopedKey(_hiveKey, ref.read(activeChildIdProvider));

  @override
  List<String> build() {
    final activeId = ref.watch(activeChildIdProvider);
    final key = ChildProfilesState.scopedKey(_hiveKey, activeId);
    try {
      if (Hive.isBoxOpen(AppConstants.lessonProgressBox)) {
        final stored = Hive.box(AppConstants.lessonProgressBox).get(key);
        if (stored is List) {
          return List<String>.unmodifiable(stored.whereType<String>().toSet());
        }
      }
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'completed_letters_load');
    }
    return const [];
  }

  void markCompleted(String letter) {
    if (letter.isEmpty || state.contains(letter)) return;
    final next = List<String>.unmodifiable([...state, letter]);
    state = next;
    _persist(next);
    AnalyticsService.log(
      AnalyticsEvent.letterCompleted,
      params: {'count': '${next.length}'},
    );
  }

  void reset() {
    state = const [];
    _persist(const []);
  }

  void _persist(List<String> letters) {
    try {
      if (Hive.isBoxOpen(AppConstants.lessonProgressBox)) {
        Hive.box(AppConstants.lessonProgressBox).put(_scopedKey, letters);
      }
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'completed_letters_save');
    }
  }
}

final completedLettersProvider =
    NotifierProvider<CompletedLettersNotifier, List<String>>(
  CompletedLettersNotifier.new,
);

/// Current active unit
final currentUnitProvider = Provider<String>((ref) {
  final unlockAll = ref.watch(
    parentSettingsProvider.select((s) => s.unlockAllLettersForReview),
  );
  if (unlockAll) {
    return arabicLetters.first.letter;
  }
  final unlocked = ref.watch(unlockedUnitsProvider);
  return unlocked.isNotEmpty ? unlocked.last : arabicLetters.first.letter;
});

/// Bottom navigation bar index
final homeNavIndexProvider = StateProvider<int>((ref) => 0);
