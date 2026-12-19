import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:faseeh_kids/core/services/child_profiles_service.dart';
import 'package:faseeh_kids/core/services/daily_usage_tracker.dart';
import 'package:faseeh_kids/core/utils/app_error_reporter.dart';
import 'package:faseeh_kids/core/utils/constants.dart';
import 'package:faseeh_kids/features/assessment/logic/assessment_provider.dart';
import 'package:faseeh_kids/features/home/logic/home_provider.dart';
import 'package:faseeh_kids/features/lessons/data/arabic_letters_data.dart';
import 'package:faseeh_kids/services/audio_manager.dart';

class ParentSettings {
  final int dailyTimeLimit;
  final bool soundEnabled;
  final bool musicEnabled;
  final bool nightMode;
  final bool unlockAllLettersForReview;

  const ParentSettings({
    this.dailyTimeLimit = 30,
    this.soundEnabled = true,
    this.musicEnabled = true,
    this.nightMode = false,
    // مراجعة واختبار: جميع الحروف مفتوحة افتراضياً للمختبرين
    this.unlockAllLettersForReview = true,
  });

  ParentSettings copyWith({
    int? dailyTimeLimit,
    bool? soundEnabled,
    bool? musicEnabled,
    bool? nightMode,
    bool? unlockAllLettersForReview,
  }) {
    return ParentSettings(
      dailyTimeLimit: dailyTimeLimit ?? this.dailyTimeLimit,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      musicEnabled: musicEnabled ?? this.musicEnabled,
      nightMode: nightMode ?? this.nightMode,
      unlockAllLettersForReview:
          unlockAllLettersForReview ?? this.unlockAllLettersForReview,
    );
  }
}

class ChildProfile {
  final String id;
  final String name;
  final int age;
  final String avatar;

  const ChildProfile({
    required this.id,
    required this.name,
    required this.age,
    required this.avatar,
  });
}

class ParentSettingsNotifier extends Notifier<ParentSettings> {
  @override
  ParentSettings build() {
    try {
      if (Hive.isBoxOpen(AppConstants.parentSettingsBox)) {
        final box = Hive.box(AppConstants.parentSettingsBox);
        if (box.get('unlockedAllForReviewV3') != true) {
          box.put('unlockAllLettersForReview', true);
          box.put('unlockedAllForReviewV3', true);
        }
        final settings = ParentSettings(
          dailyTimeLimit: (box.get('dailyTimeLimit', defaultValue: 30) as int?) ?? 30,
          soundEnabled: (box.get('soundEnabled', defaultValue: true) as bool?) ?? true,
          musicEnabled: (box.get('musicEnabled', defaultValue: true) as bool?) ?? true,
          nightMode: (box.get('nightMode', defaultValue: false) as bool?) ?? false,
          unlockAllLettersForReview:
              (box.get('unlockAllLettersForReview', defaultValue: true) as bool?) ?? true,
        );
        AudioManager.instance.setSoundEnabled(settings.soundEnabled);
        return settings;
      }
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'parent_settings_load');
    }
    return const ParentSettings();
  }

  void updateSettings(ParentSettings settings) {
    state = settings;
    AudioManager.instance.setSoundEnabled(settings.soundEnabled);
    try {
      if (Hive.isBoxOpen(AppConstants.parentSettingsBox)) {
        final box = Hive.box(AppConstants.parentSettingsBox);
        box.put('dailyTimeLimit', settings.dailyTimeLimit);
        box.put('soundEnabled', settings.soundEnabled);
        box.put('musicEnabled', settings.musicEnabled);
        box.put('nightMode', settings.nightMode);
        box.put('unlockAllLettersForReview', settings.unlockAllLettersForReview);
      }
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'parent_settings_save');
    }
  }
}

final parentSettingsProvider = NotifierProvider<ParentSettingsNotifier, ParentSettings>(
  ParentSettingsNotifier.new,
);

final childProfilesProvider = Provider<List<ChildProfile>>((ref) {
  final state = ref.watch(childProfilesManagerProvider);
  return state.profiles
      .map(
        (p) => ChildProfile(
          id: p.id,
          name: p.name,
          age: p.age,
          avatar: p.avatarFile,
        ),
      )
      .toList();
});

final weeklyStatsProvider = Provider<List<double>>((ref) {
  final usage = ref.watch(dailyUsageProvider);
  return usage.weeklyMinutesSatToFri();
});

final letterMasteryGridProvider = Provider<Map<String, double>>((ref) {
  final completed = ref.watch(completedLettersProvider).toSet();
  final diag = ref.watch(assessmentDiagnosticsProvider);
  final map = <String, double>{};
  for (final l in arabicLetters) {
    final stat = diag.letterStats[l.letter];
    if (completed.contains(l.letter)) {
      map[l.letter] = 1.0;
    } else if (stat != null && stat.attempts > 0) {
      map[l.letter] = stat.accuracy.clamp(0.0, 1.0);
    } else {
      map[l.letter] = 0.0;
    }
  }
  return map;
});
