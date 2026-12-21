import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:faseeh_kids/core/utils/app_error_reporter.dart';
import 'package:faseeh_kids/core/utils/constants.dart';

/// Optional remote sync contract for plugging in Firebase Auth / Firestore
/// once Play Data Safety disclosures and parental-consent flows are enabled.
abstract class CloudSyncAdapter {
  Future<void> pushSnapshot(String jsonPayload);
  Future<String?> pullSnapshot();
}

/// Result returned after attempting to restore a family JSON backup.
enum BackupRestoreStatus {
  success,
  invalidFormat,
  checksumMismatch,
  ioError,
}

/// Local-first, zero-server, Play Families–compliant backup & restore service.
/// Covers all sibling profiles (up to 5), letter progress, SM-2 mastery,
/// assessment diagnostics, daily missions, daily usage, and parent settings.
class BackupSyncService {
  BackupSyncService._();

  static const int schemaVersion = 1;
  static const List<String> _boxNames = [
    AppConstants.childProfileBox,
    AppConstants.lessonProgressBox,
    AppConstants.masteryRecordBox,
    AppConstants.parentSettingsBox,
    AppConstants.storyProgressBox,
  ];

  /// Optional future cloud adapter (null in offline-only mode).
  static CloudSyncAdapter? cloudAdapter;

  /// Pre-restore safety snapshot captured immediately before clearing local boxes.
  /// Allows instant one-tap Undo after a cloud restore and automatic rollback on failure.
  static String? lastPreRestoreSnapshot;

  /// Validates format and FNV-1a checksum without mutating local Hive boxes.
  static bool isBackupValid(String raw) {
    try {
      final wrapper = jsonDecode(raw.trim());
      if (wrapper is! Map<String, dynamic>) return false;
      final payloadStr = wrapper['payload'];
      final expectedSum = wrapper['checksum'];
      if (payloadStr is! String || expectedSum is! String) return false;
      if (checksumHex(payloadStr) != expectedSum) return false;
      final payload = jsonDecode(payloadStr);
      return payload is Map<String, dynamic> &&
          payload['app'] == 'com.faseeh.kids' &&
          payload['boxes'] is Map;
    } on FormatException {
      return false;
    }
  }

  /// Deterministic FNV-1a 32-bit hex digest for corruption detection.
  static String checksumHex(String input) {
    int hash = 0x811c9dc5;
    for (final unit in utf8.encode(input)) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }

  /// Exports every family Hive box as a compact checksum-protected JSON string.
  static String exportBackupJson() {
    final boxes = <String, Map<String, dynamic>>{};
    for (final name in _boxNames) {
      if (!Hive.isBoxOpen(name)) continue;
      final box = Hive.box(name);
      final entries = <String, dynamic>{};
      for (final key in box.keys) {
        final v = box.get(key);
        if (v == null || v is bool || v is num || v is String) {
          entries[key.toString()] = v;
        } else if (v is List) {
          entries[key.toString()] = v.toList();
        } else if (v is Map) {
          entries[key.toString()] = v.map((k, val) => MapEntry(k.toString(), val));
        }
      }
      boxes[name] = entries;
    }

    final payloadStr = jsonEncode({
      'app': 'com.faseeh.kids',
      'v': schemaVersion,
      'ts': DateTime.now().toIso8601String(),
      'boxes': boxes,
    });
    return jsonEncode({
      'payload': payloadStr,
      'checksum': checksumHex(payloadStr),
    });
  }

  /// Validates checksum & schema, captures a safety snapshot, then restores all
  /// family Hive boxes with automatic rollback if any write fails midway.
  static Future<BackupRestoreStatus> restoreFromBackupJson(
    String raw, {
    bool captureSafetySnapshot = true,
  }) async {
    try {
      final wrapper = jsonDecode(raw.trim());
      if (wrapper is! Map<String, dynamic>) {
        return BackupRestoreStatus.invalidFormat;
      }
      final payloadStr = wrapper['payload'];
      final expectedSum = wrapper['checksum'];
      if (payloadStr is! String || expectedSum is! String) {
        return BackupRestoreStatus.invalidFormat;
      }
      if (checksumHex(payloadStr) != expectedSum) {
        return BackupRestoreStatus.checksumMismatch;
      }

      final payload = jsonDecode(payloadStr);
      if (payload is! Map<String, dynamic> ||
          payload['app'] != 'com.faseeh.kids' ||
          payload['boxes'] is! Map) {
        return BackupRestoreStatus.invalidFormat;
      }

      String? rollbackJson;
      if (captureSafetySnapshot) {
        rollbackJson = exportBackupJson();
      }

      final boxes = payload['boxes'] as Map;
      try {
        for (final name in _boxNames) {
          final rawEntries = boxes[name];
          if (rawEntries is! Map || !Hive.isBoxOpen(name)) continue;
          final box = Hive.box(name);
          await box.clear();
          for (final entry in rawEntries.entries) {
            await box.put(entry.key.toString(), entry.value);
          }
        }
        if (captureSafetySnapshot) {
          lastPreRestoreSnapshot = rollbackJson;
        }
        return BackupRestoreStatus.success;
      } catch (e, stack) {
        AppErrorReporter.reportNonFatal(e, stack, reason: 'backup_restore_rollback');
        if (rollbackJson != null) {
          await _applySnapshotRaw(rollbackJson);
        }
        return BackupRestoreStatus.ioError;
      }
    } on FormatException {
      return BackupRestoreStatus.invalidFormat;
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'backup_restore');
      return BackupRestoreStatus.ioError;
    }
  }

  /// Restores the safety snapshot taken right before the latest restore.
  static Future<BackupRestoreStatus> restoreLastSafetySnapshot() async {
    final snap = lastPreRestoreSnapshot;
    if (snap == null || snap.isEmpty) {
      return BackupRestoreStatus.invalidFormat;
    }
    final status = await restoreFromBackupJson(snap, captureSafetySnapshot: false);
    if (status == BackupRestoreStatus.success) {
      lastPreRestoreSnapshot = null;
    }
    return status;
  }

  static Future<void> _applySnapshotRaw(String raw) async {
    try {
      final wrapper = jsonDecode(raw) as Map<String, dynamic>;
      final payload = jsonDecode(wrapper['payload'] as String) as Map<String, dynamic>;
      final boxes = payload['boxes'] as Map;
      for (final name in _boxNames) {
        final rawEntries = boxes[name];
        if (rawEntries is! Map || !Hive.isBoxOpen(name)) continue;
        final box = Hive.box(name);
        await box.clear();
        for (final entry in rawEntries.entries) {
          await box.put(entry.key.toString(), entry.value);
        }
      }
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'backup_rollback_failed');
    }
  }

  /// Copies the full verified family backup JSON directly to the device clipboard.
  static Future<void> copyBackupToClipboard() async {
    await Clipboard.setData(ClipboardData(text: exportBackupJson()));
  }

  /// Attempts to restore a family backup from the device clipboard.
  static Future<BackupRestoreStatus> restoreFromClipboard() async {
    final data = await Clipboard.getData('text/plain');
    final text = data?.text;
    if (text == null || text.trim().isEmpty) {
      return BackupRestoreStatus.invalidFormat;
    }
    return restoreFromBackupJson(text);
  }
}
