import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Centralized non-fatal error reporting helper.
/// Safe in unit tests and offline/debug environments where Firebase is absent.
class AppErrorReporter {
  AppErrorReporter._();

  static void reportNonFatal(
    Object error,
    StackTrace stackTrace, {
    String? reason,
  }) {
    if (kDebugMode) {
      debugPrint(
        'AppErrorReporter${reason != null ? " [$reason]" : ""}: $error',
      );
      return;
    }

    try {
      if (Firebase.apps.isNotEmpty) {
        FirebaseCrashlytics.instance.recordError(
          error,
          stackTrace,
          reason: reason,
          fatal: false,
        );
      }
    } catch (_) {
      // Never allow telemetry failure to interrupt the user flow.
    }
  }
}
