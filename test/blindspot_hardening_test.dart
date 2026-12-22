import 'dart:convert';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:faseeh_kids/core/services/backup_sync_service.dart';
import 'package:faseeh_kids/core/services/firestore_cloud_sync_adapter.dart';
import 'package:faseeh_kids/core/services/parent_auth_service.dart';
import 'package:faseeh_kids/core/services/parent_gate_session.dart';
import 'package:faseeh_kids/core/utils/constants.dart';
import 'package:faseeh_kids/services/revenue_cat_service.dart';

class _FakeCloudAccountBackend implements CloudAccountBackend {
  final String? uid;
  final String? email;
  final List<String> calls = [];
  Exception? reauthError;
  Exception? deleteDocError;
  Exception? deleteUserError;

  _FakeCloudAccountBackend({this.uid, this.email});

  @override
  String? get currentUid => uid;

  @override
  String? get currentEmail => email;

  @override
  Future<void> reauthenticateWithPassword(String password) async {
    calls.add('reauth:$password');
    if (reauthError != null) throw reauthError!;
  }

  @override
  Future<void> deleteBackupDoc(String uid) async {
    calls.add('deleteDoc:$uid');
    if (deleteDocError != null) throw deleteDocError!;
  }

  @override
  Future<void> deleteAuthUser() async {
    calls.add('deleteUser');
    if (deleteUserError != null) throw deleteUserError!;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory hiveDir;

  setUpAll(() async {
    hiveDir = await Directory.systemTemp.createTemp('faseeh_blindspot_');
    Hive.init(hiveDir.path);
    await Hive.openBox(AppConstants.childProfileBox);
    await Hive.openBox(AppConstants.lessonProgressBox);
    await Hive.openBox(AppConstants.masteryRecordBox);
    await Hive.openBox(AppConstants.parentSettingsBox);
    await Hive.openBox(AppConstants.storyProgressBox);
  });

  setUp(() async {
    ParentAuthNotifier.debugBackendOverride = null;
    ParentGateSession.lock();
    ParentGateSession.clock = DateTime.now;
    BackupSyncService.lastPreRestoreSnapshot = null;
    for (final name in [
      AppConstants.childProfileBox,
      AppConstants.lessonProgressBox,
      AppConstants.masteryRecordBox,
      AppConstants.parentSettingsBox,
      AppConstants.storyProgressBox,
    ]) {
      await Hive.box(name).clear();
    }
  });

  tearDownAll(() async {
    ParentAuthNotifier.debugBackendOverride = null;
    try {
      await Hive.close().timeout(const Duration(milliseconds: 500));
    } catch (_) {}
    try {
      if (hiveDir.existsSync()) hiveDir.deleteSync(recursive: true);
    } catch (_) {}
  });

  group('ParentGateSession router guard', () {
    test('enforces unlock TTL and rejects open-redirect targets', () {
      var now = DateTime(2026, 12, 21, 12, 0);
      ParentGateSession.clock = () => now;

      expect(ParentGateSession.isUnlocked, isFalse);
      ParentGateSession.unlock();
      expect(ParentGateSession.isUnlocked, isTrue);

      now = now.add(const Duration(minutes: 9, seconds: 59));
      expect(ParentGateSession.isUnlocked, isTrue);

      now = now.add(const Duration(seconds: 2));
      expect(ParentGateSession.isUnlocked, isFalse);

      expect(
        ParentGateSession.sanitizeTarget('https://evil.com', fallback: '/parent-dashboard'),
        '/parent-dashboard',
      );
      expect(
        ParentGateSession.sanitizeTarget('//evil.com/x', fallback: '/parent-dashboard'),
        '/parent-dashboard',
      );
      expect(
        ParentGateSession.sanitizeTarget('/progress-report', fallback: '/parent-dashboard'),
        '/progress-report',
      );
    });
  });

  group('Fail-closed remote account deletion ordering', () {
    test('returns null cleanly when no Firebase user is signed in', () async {
      final fake = _FakeCloudAccountBackend(uid: null);
      ParentAuthNotifier.debugBackendOverride = fake;
      expect(await ParentAuthNotifier.deleteRemoteAccountAndBackup(), isNull);
      expect(fake.calls, isEmpty);
    });

    test('blocks deletion without password when signed in', () async {
      final fake = _FakeCloudAccountBackend(uid: 'u1', email: 'p@test.com');
      ParentAuthNotifier.debugBackendOverride = fake;
      expect(
        await ParentAuthNotifier.deleteRemoteAccountAndBackup(),
        'requires-recent-login',
      );
      expect(fake.calls, isEmpty);
    });

    test('never deletes Firestore backup if password re-auth fails', () async {
      final fake = _FakeCloudAccountBackend(uid: 'u1', email: 'p@test.com')
        ..reauthError = FirebaseAuthException(code: 'wrong-password');
      ParentAuthNotifier.debugBackendOverride = fake;
      expect(
        await ParentAuthNotifier.deleteRemoteAccountAndBackup(currentPassword: 'bad'),
        'wrong-password',
      );
      expect(fake.calls, ['reauth:bad']);
    });

    test('reports partial-delete-auth-failed so callers keep local data intact', () async {
      final fake = _FakeCloudAccountBackend(uid: 'u1', email: 'p@test.com')
        ..deleteUserError = FirebaseAuthException(code: 'network-request-failed');
      ParentAuthNotifier.debugBackendOverride = fake;
      expect(
        await ParentAuthNotifier.deleteRemoteAccountAndBackup(currentPassword: 'secret'),
        'partial-delete-auth-failed',
      );
      expect(fake.calls, ['reauth:secret', 'deleteDoc:u1', 'deleteUser']);
    });

    test('succeeds only after reauth -> deleteDoc -> deleteUser in exact order', () async {
      final fake = _FakeCloudAccountBackend(uid: 'u1', email: 'p@test.com');
      ParentAuthNotifier.debugBackendOverride = fake;
      expect(
        await ParentAuthNotifier.deleteRemoteAccountAndBackup(currentPassword: 'secret'),
        isNull,
      );
      expect(fake.calls, ['reauth:secret', 'deleteDoc:u1', 'deleteUser']);
    });
  });

  group('BackupSyncService safety snapshot & Firestore size guard', () {
    test('captures pre-restore safety snapshot and supports one-tap Undo', () async {
      final profileBox = Hive.box(AppConstants.childProfileBox);
      await profileBox.put('child_name', 'قديم');
      final olderBackup = BackupSyncService.exportBackupJson();

      await profileBox.put('child_name', 'أحدث');
      expect(BackupSyncService.isBackupValid(olderBackup), isTrue);

      final status = await BackupSyncService.restoreFromBackupJson(olderBackup);
      expect(status, BackupRestoreStatus.success);
      expect(profileBox.get('child_name'), 'قديم');
      expect(BackupSyncService.lastPreRestoreSnapshot, isNotNull);

      final undoStatus = await BackupSyncService.restoreLastSafetySnapshot();
      expect(undoStatus, BackupRestoreStatus.success);
      expect(profileBox.get('child_name'), 'أحدث');
      expect(BackupSyncService.lastPreRestoreSnapshot, isNull);
    });

    test('5-sibling full-progress snapshot stays well below Firestore 900 KiB guard', () async {
      final profiles = List.generate(
        5,
        (i) => {'id': 'child_$i', 'name': 'طفل $i', 'age': 5 + i, 'avatarIndex': i},
      );
      await Hive.box(AppConstants.childProfileBox)
          .put('profiles_list_v1', jsonEncode(profiles));
      final progressBox = Hive.box(AppConstants.lessonProgressBox);
      final letters = List.generate(28, (i) => 'ل$i');
      for (var i = 0; i < 5; i++) {
        await progressBox.put('completed_letters__child_$i', letters);
      }

      final payload = BackupSyncService.exportBackupJson();
      final bytes = FirestoreCloudSyncAdapter.measurePayloadBytes(payload);
      expect(bytes, greaterThan(100));
      expect(bytes, lessThan(FirestoreCloudSyncAdapter.maxPayloadBytes));
    });
  });

  group('Static hardening contracts', () {
    test('AndroidManifest and Info.plist disable Analytics auto-collection before consent', () {
      final manifest =
          File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      expect(manifest, contains('firebase_analytics_collection_enabled'));
      final plist = File('ios/Runner/Info.plist').readAsStringSync();
      expect(plist, contains('FIREBASE_ANALYTICS_COLLECTION_ENABLED'));
    });

    test('firestore.rules validates allowed keys, payload string type, and 950KB cap', () {
      final rules = File('firestore.rules').readAsStringSync();
      expect(rules, contains("hasOnly(['payload', 'schemaVersion', 'updatedAt'])"));
      expect(rules, contains('<= 950000'));
      expect(rules, contains('schemaVersion is int'));
    });

    test('web delete-account page exists and privacy policy links to it', () {
      final delPage = File('web/delete-account.html').readAsStringSync();
      expect(delPage, contains('com.faseeh.kids'));
      expect(delPage, contains('lingobanana0@gmail.com'));
      final policy = File('web/privacy_policy.html').readAsStringSync();
      expect(policy, contains('delete-account.html'));
    });

    test('all 28 letters remain free during growth phase matching Terms of Use', () {
      for (var i = 0; i < 28; i++) {
        expect(RevenueCatService.instance.isLetterAccessible(i), isTrue);
      }
    });

    test('AndroidManifest, Info.plist, router, and Cloud Function enforce surgical P0 contracts', () {
      final manifest =
          File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      expect(manifest, contains('android.hardware.microphone'));
      expect(manifest, contains('android:required="false"'));
      expect(manifest, contains('android:allowBackup="false"'));
      final plist = File('ios/Runner/Info.plist').readAsStringSync();
      expect(plist, contains('NSMicrophoneUsageDescription'));
      final fn = File('functions/src/index.ts').readAsStringSync();
      expect(fn, contains('thinkingBudget: 0'));
      expect(fn, contains('AbortController'));
      final router = File('lib/core/router/app_router.dart').readAsStringSync();
      expect(router, contains('paywall,'));
    });
  });
}
