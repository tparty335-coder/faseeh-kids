import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:faseeh_kids/core/services/backup_sync_service.dart';
import 'package:faseeh_kids/core/services/firestore_cloud_sync_adapter.dart';
import 'package:faseeh_kids/core/services/sync_queue_service.dart';
import 'package:faseeh_kids/core/utils/app_error_reporter.dart';

/// Minimal testable seam wrapping Firebase Auth + Firestore backup deletion.
/// Allows thorough unit testing of re-auth ordering and failure handling with fakes.
abstract class CloudAccountBackend {
  String? get currentUid;
  String? get currentEmail;
  Future<void> reauthenticateWithPassword(String password);
  Future<void> deleteBackupDoc(String uid);
  Future<void> deleteAuthUser();
}

class _FirebaseCloudAccountBackend implements CloudAccountBackend {
  @override
  String? get currentUid =>
      Firebase.apps.isEmpty ? null : FirebaseAuth.instance.currentUser?.uid;

  @override
  String? get currentEmail =>
      Firebase.apps.isEmpty ? null : FirebaseAuth.instance.currentUser?.email;

  @override
  Future<void> reauthenticateWithPassword(String password) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.email == null) {
      throw FirebaseAuthException(code: 'user-not-found');
    }
    final cred = EmailAuthProvider.credential(
      email: user.email!,
      password: password,
    );
    await user.reauthenticateWithCredential(cred);
  }

  @override
  Future<void> deleteBackupDoc(String uid) =>
      FirestoreCloudSyncAdapter(uid: uid).deleteSnapshot();

  @override
  Future<void> deleteAuthUser() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw FirebaseAuthException(code: 'user-not-found');
    }
    await user.delete();
  }
}

class ParentAuthState {
  final String? uid;
  final String? email;
  final bool isBusy;
  final int pendingCount;
  final String? lastSyncedAtIso;
  final String? errorCode;

  const ParentAuthState({
    this.uid,
    this.email,
    this.isBusy = false,
    this.pendingCount = 0,
    this.lastSyncedAtIso,
    this.errorCode,
  });

  bool get isSignedIn => uid != null && uid!.isNotEmpty;

  ParentAuthState copyWith({
    String? uid,
    String? email,
    bool clearUser = false,
    bool? isBusy,
    int? pendingCount,
    String? lastSyncedAtIso,
    String? errorCode,
    bool clearError = false,
  }) {
    return ParentAuthState(
      uid: clearUser ? null : (uid ?? this.uid),
      email: clearUser ? null : (email ?? this.email),
      isBusy: isBusy ?? this.isBusy,
      pendingCount: pendingCount ?? this.pendingCount,
      lastSyncedAtIso: lastSyncedAtIso ?? this.lastSyncedAtIso,
      errorCode: clearError ? null : (errorCode ?? this.errorCode),
    );
  }
}

/// Optional parent-only Firebase Auth + Firestore cloud backup controller.
/// Strictly gated behind the Parent Gate — never used by children directly.
/// Gracefully stays offline/idle when Firebase is not initialized (e.g. unit tests).
class ParentAuthNotifier extends Notifier<ParentAuthState> {
  StreamSubscription<User?>? _authSub;

  static bool get _isFirebaseReady => Firebase.apps.isNotEmpty;

  /// Test seam for verifying fail-closed deletion without live Firebase.
  @visibleForTesting
  static CloudAccountBackend? debugBackendOverride;

  static CloudAccountBackend get _backend =>
      debugBackendOverride ?? _FirebaseCloudAccountBackend();

  /// Attaches [FirestoreCloudSyncAdapter] automatically on app startup if a
  /// parent session already exists, and performs a best-effort dirty flush.
  static Future<void> bootstrapOnStartup() async {
    if (!_isFirebaseReady) return;
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        BackupSyncService.cloudAdapter =
            FirestoreCloudSyncAdapter(uid: user.uid);
        unawaited(SyncQueueService.flushIfReady());
      }
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'parent_auth_bootstrap');
    }
  }

  /// Safely deletes the signed-in parent's cloud backup and Firebase Auth account.
  ///
  /// Ordering (prevents orphaned Auth accounts or silently lost backups):
  /// 1. If a parent is signed in, requires [currentPassword] and re-authenticates
  ///    BEFORE deleting any Firestore document (eliminates `requires-recent-login`
  ///    after backup removal).
  /// 2. Deletes `parent_backups/{uid}`.
  /// 3. Deletes the Firebase Auth user and returns `null` ONLY on full success.
  ///    On ANY failure, returns a non-null error code so callers MUST keep local
  ///    data intact instead of falsely showing "deleted".
  static Future<String?> deleteRemoteAccountAndBackup({
    String? currentPassword,
  }) async {
    final backend = _backend;
    final uid = backend.currentUid;
    if (uid == null || uid.isEmpty) return null;

    if (currentPassword == null || currentPassword.isEmpty) {
      return 'requires-recent-login';
    }

    try {
      await backend.reauthenticateWithPassword(currentPassword);
    } on FirebaseAuthException catch (e) {
      return e.code;
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'parent_reauth_delete');
      return 'unknown';
    }

    bool backupDeleted = false;
    try {
      await backend.deleteBackupDoc(uid);
      backupDeleted = true;
      await backend.deleteAuthUser();
      BackupSyncService.cloudAdapter = null;
      return null;
    } on FirebaseAuthException catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'parent_auth_delete');
      return backupDeleted ? 'partial-delete-auth-failed' : e.code;
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'parent_auth_delete');
      return backupDeleted ? 'partial-delete-auth-failed' : 'unknown';
    }
  }

  @override
  ParentAuthState build() {
    ref.onDispose(() => _authSub?.cancel());
    if (!_isFirebaseReady) {
      return ParentAuthState(
        pendingCount: SyncQueueService.pendingCount,
        lastSyncedAtIso: SyncQueueService.lastSyncedAtIso(),
      );
    }

    try {
      final auth = FirebaseAuth.instance;
      final user = auth.currentUser;
      if (user != null) {
        BackupSyncService.cloudAdapter =
            FirestoreCloudSyncAdapter(uid: user.uid);
      }
      _authSub?.cancel();
      _authSub = auth.authStateChanges().listen((nextUser) {
        if (nextUser == null) {
          BackupSyncService.cloudAdapter = null;
          state = state.copyWith(
            clearUser: true,
            clearError: true,
            pendingCount: SyncQueueService.pendingCount,
            lastSyncedAtIso: SyncQueueService.lastSyncedAtIso(),
          );
        } else {
          BackupSyncService.cloudAdapter =
              FirestoreCloudSyncAdapter(uid: nextUser.uid);
          state = state.copyWith(
            uid: nextUser.uid,
            email: nextUser.email,
            clearError: true,
            pendingCount: SyncQueueService.pendingCount,
            lastSyncedAtIso: SyncQueueService.lastSyncedAtIso(),
          );
        }
      });
      return ParentAuthState(
        uid: user?.uid,
        email: user?.email,
        pendingCount: SyncQueueService.pendingCount,
        lastSyncedAtIso: SyncQueueService.lastSyncedAtIso(),
      );
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'parent_auth_init');
      return const ParentAuthState();
    }
  }

  void refreshSyncMeta() {
    state = state.copyWith(
      pendingCount: SyncQueueService.pendingCount,
      lastSyncedAtIso: SyncQueueService.lastSyncedAtIso(),
    );
  }

  Future<bool> signIn(String email, String password) async {
    if (!_isFirebaseReady) return false;
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user;
      if (user != null) {
        BackupSyncService.cloudAdapter =
            FirestoreCloudSyncAdapter(uid: user.uid);
      }
      state = state.copyWith(
        uid: user?.uid,
        email: user?.email,
        isBusy: false,
        clearError: true,
      );
      return user != null;
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(isBusy: false, errorCode: e.code);
      return false;
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'parent_sign_in');
      state = state.copyWith(isBusy: false, errorCode: 'unknown');
      return false;
    }
  }

  Future<bool> register(String email, String password) async {
    if (!_isFirebaseReady) return false;
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user;
      if (user != null) {
        final adapter = FirestoreCloudSyncAdapter(uid: user.uid);
        BackupSyncService.cloudAdapter = adapter;
        try {
          await SyncQueueService.flushIfReady(adapter: adapter);
          if (SyncQueueService.lastSyncedAtIso() == null) {
            await adapter.pushSnapshot(BackupSyncService.exportBackupJson());
          }
        } on StateError catch (e) {
          state = state.copyWith(
            uid: user.uid,
            email: user.email,
            isBusy: false,
            errorCode: e.message,
          );
          return true;
        }
      }
      state = state.copyWith(
        uid: user?.uid,
        email: user?.email,
        isBusy: false,
        pendingCount: SyncQueueService.pendingCount,
        lastSyncedAtIso: SyncQueueService.lastSyncedAtIso(),
        clearError: true,
      );
      return user != null;
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(isBusy: false, errorCode: e.code);
      return false;
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'parent_register');
      state = state.copyWith(isBusy: false, errorCode: 'unknown');
      return false;
    }
  }

  Future<bool> sendPasswordReset(String email) async {
    if (!_isFirebaseReady) return false;
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email.trim());
      state = state.copyWith(isBusy: false, clearError: true);
      return true;
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(isBusy: false, errorCode: e.code);
      return false;
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'parent_reset_pw');
      state = state.copyWith(isBusy: false, errorCode: 'unknown');
      return false;
    }
  }

  Future<bool> syncNow() async {
    if (!_isFirebaseReady || !state.isSignedIn) return false;
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      final adapter = FirestoreCloudSyncAdapter(uid: state.uid!);
      BackupSyncService.cloudAdapter = adapter;
      final payload = BackupSyncService.exportBackupJson();
      if (FirestoreCloudSyncAdapter.measurePayloadBytes(payload) >
          FirestoreCloudSyncAdapter.maxPayloadBytes) {
        state = state.copyWith(isBusy: false, errorCode: 'backup-too-large');
        return false;
      }
      if (SyncQueueService.pendingCount > 0) {
        final ok = await SyncQueueService.flushIfReady(adapter: adapter);
        state = state.copyWith(
          isBusy: false,
          pendingCount: SyncQueueService.pendingCount,
          lastSyncedAtIso: SyncQueueService.lastSyncedAtIso(),
          errorCode: ok ? null : 'sync-failed',
        );
        return ok;
      }
      await adapter.pushSnapshot(payload);
      state = state.copyWith(
        isBusy: false,
        pendingCount: 0,
        lastSyncedAtIso: DateTime.now().toIso8601String(),
        clearError: true,
      );
      return true;
    } on StateError catch (e) {
      state = state.copyWith(isBusy: false, errorCode: e.message);
      return false;
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'parent_sync_now');
      state = state.copyWith(isBusy: false, errorCode: 'sync-failed');
      return false;
    }
  }

  Future<BackupRestoreStatus> restoreFromCloud() async {
    if (!_isFirebaseReady || !state.isSignedIn) {
      return BackupRestoreStatus.ioError;
    }
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      final adapter = FirestoreCloudSyncAdapter(uid: state.uid!);
      final payload = await adapter.pullSnapshot();
      if (payload == null) {
        state = state.copyWith(isBusy: false, errorCode: 'no-backup');
        return BackupRestoreStatus.invalidFormat;
      }
      final status = await BackupSyncService.restoreFromBackupJson(
        payload,
        captureSafetySnapshot: true,
      );
      state = state.copyWith(
        isBusy: false,
        pendingCount: SyncQueueService.pendingCount,
        lastSyncedAtIso: SyncQueueService.lastSyncedAtIso(),
        clearError: true,
      );
      return status;
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'parent_cloud_restore');
      state = state.copyWith(isBusy: false, errorCode: 'sync-failed');
      return BackupRestoreStatus.ioError;
    }
  }

  Future<void> signOut() async {
    if (!_isFirebaseReady) return;
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      await FirebaseAuth.instance.signOut();
      BackupSyncService.cloudAdapter = null;
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'parent_sign_out');
    } finally {
      state = state.copyWith(clearUser: true, isBusy: false, clearError: true);
    }
  }
}

final parentAuthProvider =
    NotifierProvider<ParentAuthNotifier, ParentAuthState>(
  ParentAuthNotifier.new,
);
