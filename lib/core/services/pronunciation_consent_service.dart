import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:faseeh_kids/core/utils/app_error_reporter.dart';
import 'package:faseeh_kids/core/utils/constants.dart';

/// Stores explicit parental consent for the optional Arabic Pronunciation Coach.
///
/// Defaults strictly to `false` (off). No microphone capture or audio upload can
/// happen unless a parent passes the Parent Gate and enables this switch.
class PronunciationConsentNotifier extends Notifier<bool> {
  static const String storageKey = 'pronunciation_coach_consent_v1';
  static const MethodChannel _recorderChannel =
      MethodChannel('com.faseeh.kids/pronunciation_recorder');

  @override
  bool build() {
    try {
      if (Hive.isBoxOpen(AppConstants.parentSettingsBox)) {
        final raw = Hive.box(AppConstants.parentSettingsBox).get(storageKey);
        if (raw is bool) return raw;
      }
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'pronunciation_consent_load');
    }
    return false;
  }

  Future<void> setConsent(bool granted) async {
    state = granted;
    try {
      if (Hive.isBoxOpen(AppConstants.parentSettingsBox)) {
        await Hive.box(AppConstants.parentSettingsBox).put(storageKey, granted);
      }
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'pronunciation_consent_save');
    }
    if (!granted) {
      unawaited(
        _recorderChannel.invokeMethod<void>('cancelAndCleanup').catchError((_) {}),
      );
    }
  }
}

final pronunciationConsentProvider =
    NotifierProvider<PronunciationConsentNotifier, bool>(
  PronunciationConsentNotifier.new,
);
