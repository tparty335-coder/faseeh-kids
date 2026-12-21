import 'package:flutter/foundation.dart';

/// In-memory session authorization proving the adult passed `ParentGateScreen`.
/// Expires automatically after [sessionTtl] so children cannot re-enter parent
/// routes later by deep-link, history, or programmatic `context.go(...)`.
class ParentGateSession {
  ParentGateSession._();

  static const Duration sessionTtl = Duration(minutes: 10);

  static DateTime? _unlockedAt;

  @visibleForTesting
  static DateTime Function() clock = DateTime.now;

  static bool get isUnlocked {
    final ts = _unlockedAt;
    if (ts == null) return false;
    final age = clock().difference(ts);
    if (age.isNegative || age >= sessionTtl) {
      _unlockedAt = null;
      return false;
    }
    return true;
  }

  static void unlock() {
    _unlockedAt = clock();
  }

  static void lock() {
    _unlockedAt = null;
  }

  /// Validates that [candidate] is a safe internal route path (prevents open redirects).
  static String sanitizeTarget(String? candidate, {required String fallback}) {
    if (candidate == null || candidate.isEmpty) return fallback;
    if (!candidate.startsWith('/') || candidate.startsWith('//')) return fallback;
    return candidate;
  }
}
