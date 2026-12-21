import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:faseeh_kids/core/services/backup_sync_service.dart';

/// Least-privilege Cloud Firestore implementation of [CloudSyncAdapter].
/// Stores one checksum-protected JSON snapshot strictly under `parent_backups/{uid}`
/// matching `firestore.rules`. Enforces a 900 KiB UTF-8 guard below Firestore's
/// 1 MiB document limit. Zero child email, zero ad IDs, zero cross-user access.
class FirestoreCloudSyncAdapter implements CloudSyncAdapter {
  static const String collectionName = 'parent_backups';

  /// Safe margin below Firestore's 1,048,576-byte document limit (including metadata).
  static const int maxPayloadBytes = 900 * 1024;

  static int measurePayloadBytes(String jsonPayload) =>
      utf8.encode(jsonPayload).length;

  final String uid;
  final FirebaseFirestore _firestore;

  FirestoreCloudSyncAdapter({
    required this.uid,
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> get _docRef =>
      _firestore.collection(collectionName).doc(uid);

  @override
  Future<void> pushSnapshot(String jsonPayload) async {
    final size = measurePayloadBytes(jsonPayload);
    if (size <= 0) {
      throw StateError('backup-empty');
    }
    if (size > maxPayloadBytes) {
      throw StateError('backup-too-large');
    }
    await _docRef.set(
      {
        'payload': jsonPayload,
        'schemaVersion': BackupSyncService.schemaVersion,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: false),
    );
  }

  @override
  Future<String?> pullSnapshot() async {
    final snap = await _docRef.get();
    if (!snap.exists) return null;
    final raw = snap.data()?['payload'];
    return raw is String && raw.isNotEmpty ? raw : null;
  }

  /// Deletes the parent's cloud backup document when deleting the account.
  Future<void> deleteSnapshot() async {
    await _docRef.delete();
  }
}
