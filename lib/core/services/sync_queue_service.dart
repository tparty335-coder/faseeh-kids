import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:faseeh_kids/core/services/backup_sync_service.dart';
import 'package:faseeh_kids/core/utils/app_error_reporter.dart';
import 'package:faseeh_kids/core/utils/constants.dart';

/// Offline-first synchronization queue activating `AppConstants.syncQueueBox`.
/// Tracks anonymized dirty scopes (`profile`, `progress`, `mastery`, `mission`)
/// and flushes a checksummed snapshot whenever a [CloudSyncAdapter] is attached.
class SyncQueueService {
  SyncQueueService._();

  static const String _queueKey = 'dirty_scopes_v1';
  static const String _lastSyncedKey = 'last_synced_at_v1';

  /// Records a local mutation scope so future cloud sync knows state changed.
  static void markDirty(String scope) {
    try {
      if (!Hive.isBoxOpen(AppConstants.syncQueueBox)) return;
      final box = Hive.box(AppConstants.syncQueueBox);
      final scopes = _readScopes(box)..add(scope);
      box.put(_queueKey, jsonEncode(scopes.toList()));
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'sync_queue_mark_dirty');
    }
  }

  /// Current set of pending unsynced scopes.
  static Set<String> pendingScopes() {
    try {
      if (!Hive.isBoxOpen(AppConstants.syncQueueBox)) return const {};
      return _readScopes(Hive.box(AppConstants.syncQueueBox));
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'sync_queue_read');
      return const {};
    }
  }

  static int get pendingCount => pendingScopes().length;

  /// Flushes pending changes through [adapter] (or [BackupSyncService.cloudAdapter]).
  /// Returns `true` when synced, `false` if offline/no adapter/no pending items.
  static Future<bool> flushIfReady({CloudSyncAdapter? adapter}) async {
    final target = adapter ?? BackupSyncService.cloudAdapter;
    if (target == null || pendingCount == 0) return false;
    try {
      final snapshot = BackupSyncService.exportBackupJson();
      await target.pushSnapshot(snapshot);
      if (Hive.isBoxOpen(AppConstants.syncQueueBox)) {
        final box = Hive.box(AppConstants.syncQueueBox);
        await box.delete(_queueKey);
        await box.put(_lastSyncedKey, DateTime.now().toIso8601String());
      }
      return true;
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'sync_queue_flush');
      return false;
    }
  }

  static String? lastSyncedAtIso() {
    if (!Hive.isBoxOpen(AppConstants.syncQueueBox)) return null;
    final raw = Hive.box(AppConstants.syncQueueBox).get(_lastSyncedKey);
    return raw is String ? raw : null;
  }

  static Set<String> _readScopes(Box<dynamic> box) {
    final raw = box.get(_queueKey);
    if (raw is String && raw.isNotEmpty) {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.map((e) => e.toString()).toSet();
      }
    }
    return <String>{};
  }
}
