import 'dart:convert';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:faseeh_kids/core/utils/app_error_reporter.dart';
import 'package:faseeh_kids/core/utils/constants.dart';

/// Families-safe anonymized funnel event names.
/// Zero PII, zero advertising IDs, zero child names/voices.
enum AnalyticsEvent {
  onboardingAge('onboarding_age'),
  placementDone('placement_done'),
  letterCompleted('letter_completed'),
  dailyMissionCompleted('daily_mission_completed'),
  paywallViewed('paywall_viewed'),
  trialStarted('trial_started'),
  purchaseCompleted('purchase_completed'),
  purchaseRestored('purchase_restored');

  final String key;
  const AnalyticsEvent(this.key);
}

/// Optional external sink (e.g. Firebase Analytics) to be connected ONLY after
/// Play Console Data Safety & Privacy Policy disclosures are updated.
typedef AnalyticsExternalSink = void Function(
  String eventName,
  Map<String, String> params,
);

/// Offline-first, Play Families–compliant local funnel telemetry.
/// In release mode, also emits non-PII breadcrumbs via Firebase Crashlytics
/// (already disclosed in our live Privacy Policy) without adding ad SDKs.
class AnalyticsService {
  AnalyticsService._();

  static const String _storageKey = 'analytics_funnel_v1';
  static const int _maxRecentEvents = 60;

  static AnalyticsExternalSink? externalSink;

  /// Records one anonymized funnel event locally and emits safe release breadcrumbs.
  static void log(
    AnalyticsEvent event, {
    Map<String, String> params = const {},
  }) {
    final safeParams = Map<String, String>.unmodifiable(
      params.map((k, v) => MapEntry(k, v.length > 32 ? v.substring(0, 32) : v)),
    );

    if (kDebugMode) {
      debugPrint('[Analytics] ${event.key} $safeParams');
    } else if (kReleaseMode) {
      try {
        final suffix = safeParams.isEmpty ? '' : ' ${jsonEncode(safeParams)}';
        FirebaseCrashlytics.instance.log('funnel:${event.key}$suffix');
      } catch (e, stack) {
        AppErrorReporter.reportNonFatal(e, stack, reason: 'analytics_breadcrumb');
      }
    }

    try {
      externalSink?.call(event.key, safeParams);
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'analytics_sink');
    }

    try {
      if (!Hive.isBoxOpen(AppConstants.parentSettingsBox)) return;
      final box = Hive.box(AppConstants.parentSettingsBox);
      final data = _readRaw(box);

      final counts = Map<String, int>.from(
        (data['counts'] as Map?)?.map(
              (k, v) => MapEntry(k.toString(), (v as num?)?.toInt() ?? 0),
            ) ??
            const <String, int>{},
      );
      counts[event.key] = (counts[event.key] ?? 0) + 1;

      final recent = List<Map<String, dynamic>>.from(
        ((data['recent'] as List?) ?? const [])
            .whereType<Map>()
            .map((m) => Map<String, dynamic>.from(m)),
      );
      recent.add({
        'e': event.key,
        't': DateTime.now().toIso8601String(),
        if (safeParams.isNotEmpty) 'p': safeParams,
      });
      if (recent.length > _maxRecentEvents) {
        recent.removeRange(0, recent.length - _maxRecentEvents);
      }

      box.put(
        _storageKey,
        jsonEncode({
          'counts': counts,
          'recent': recent,
        }),
      );
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'analytics_persist');
    }
  }

  /// Returns anonymized aggregate event counts (e.g. `{'letter_completed': 4}`).
  static Map<String, int> snapshotCounts() {
    try {
      if (!Hive.isBoxOpen(AppConstants.parentSettingsBox)) return const {};
      final data = _readRaw(Hive.box(AppConstants.parentSettingsBox));
      final rawCounts = data['counts'];
      if (rawCounts is Map) {
        return Map<String, int>.unmodifiable(
          rawCounts.map(
            (k, v) => MapEntry(k.toString(), (v as num?)?.toInt() ?? 0),
          ),
        );
      }
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'analytics_read');
    }
    return const {};
  }

  /// Returns anonymized aggregate JSON suitable for diagnostics export (zero PII).
  static String exportSummaryJson() => jsonEncode({
        'schema': 1,
        'counts': snapshotCounts(),
      });

  static Map<String, dynamic> _readRaw(Box<dynamic> box) {
    final raw = box.get(_storageKey);
    if (raw is String && raw.isNotEmpty) {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    }
    return const {};
  }
}
