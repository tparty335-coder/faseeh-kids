import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:faseeh_kids/core/services/sync_queue_service.dart';
import 'package:faseeh_kids/core/utils/app_error_reporter.dart';
import 'package:faseeh_kids/core/utils/constants.dart';

/// بيانات طفل واحد ضمن حساب العائلة (حتى 5 أطفال معزولي البيانات كلياً).
class ManagedChildProfile {
  final String id;
  final String name;
  final int age;
  final int avatarIndex;

  const ManagedChildProfile({
    required this.id,
    required this.name,
    required this.age,
    required this.avatarIndex,
  });

  String get avatarFile => 'avatar_${avatarIndex + 1}.webp';

  ManagedChildProfile copyWith({
    String? id,
    String? name,
    int? age,
    int? avatarIndex,
  }) {
    return ManagedChildProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      age: age ?? this.age,
      avatarIndex: avatarIndex ?? this.avatarIndex,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'age': age,
        'avatarIndex': avatarIndex,
      };

  factory ManagedChildProfile.fromJson(Map<String, dynamic> json) {
    return ManagedChildProfile(
      id: json['id']?.toString() ?? ChildProfilesState.defaultProfileId,
      name: json['name']?.toString() ?? 'بطل فصيح',
      age: (json['age'] as num?)?.toInt() ?? 6,
      avatarIndex: (json['avatarIndex'] as num?)?.toInt() ?? 0,
    );
  }
}

class ChildProfilesState {
  static const String defaultProfileId = 'profile_1';

  final List<ManagedChildProfile> profiles;
  final String activeProfileId;

  const ChildProfilesState({
    required this.profiles,
    required this.activeProfileId,
  });

  ManagedChildProfile get activeProfile {
    return profiles.firstWhere(
      (p) => p.id == activeProfileId,
      orElse: () => profiles.first,
    );
  }

  bool get canAddMore => profiles.length < AppConstants.maxChildProfiles;

  /// يعزل مفاتيح Hive لكل طفل دون فقدان بيانات الطفل الأوّل القديمة:
  /// الطفل الافتراضي `profile_1` يقرأ المفاتيح الأصلية بدون بادئة.
  static String scopedKey(String baseKey, String profileId) {
    return profileId == defaultProfileId ? baseKey : '${profileId}_$baseKey';
  }
}

class ChildProfilesNotifier extends Notifier<ChildProfilesState> {
  static const String _profilesKey = 'profiles_list_v1';
  static const String _activeKey = 'active_profile_id_v1';

  @override
  ChildProfilesState build() => _load();

  ChildProfilesState _load() {
    try {
      if (Hive.isBoxOpen(AppConstants.childProfileBox)) {
        final box = Hive.box(AppConstants.childProfileBox);
        final rawList = box.get(_profilesKey);
        final savedActive = box.get(_activeKey)?.toString();

        if (rawList is String && rawList.isNotEmpty) {
          final decoded = jsonDecode(rawList);
          if (decoded is List && decoded.isNotEmpty) {
            final parsed = decoded
                .whereType<Map>()
                .map((m) => ManagedChildProfile.fromJson(Map<String, dynamic>.from(m)))
                .toList();
            if (parsed.isNotEmpty) {
              final active = parsed.any((p) => p.id == savedActive)
                  ? savedActive!
                  : parsed.first.id;
              return ChildProfilesState(profiles: parsed, activeProfileId: active);
            }
          }
        }

        // ترحيل شفاف من بيانات الطفل الوحيد القديمة دون فقدان أي معلومة
        final legacyName =
            (box.get('child_name', defaultValue: 'بطل فصيح') as String?) ?? 'بطل فصيح';
        final legacyAge = (box.get('child_age', defaultValue: 6) as int?) ?? 6;
        final legacyAvatar = (box.get('avatar_index', defaultValue: 0) as int?) ?? 0;
        final initial = ManagedChildProfile(
          id: ChildProfilesState.defaultProfileId,
          name: legacyName,
          age: legacyAge,
          avatarIndex: legacyAvatar,
        );
        return ChildProfilesState(
          profiles: [initial],
          activeProfileId: initial.id,
        );
      }
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'child_profiles_load');
    }

    return const ChildProfilesState(
      profiles: [
        ManagedChildProfile(
          id: ChildProfilesState.defaultProfileId,
          name: 'بطل فصيح',
          age: 6,
          avatarIndex: 0,
        ),
      ],
      activeProfileId: ChildProfilesState.defaultProfileId,
    );
  }

  void _save(ChildProfilesState next) {
    try {
      if (Hive.isBoxOpen(AppConstants.childProfileBox)) {
        final box = Hive.box(AppConstants.childProfileBox);
        box.put(
          _profilesKey,
          jsonEncode(next.profiles.map((p) => p.toJson()).toList()),
        );
        box.put(_activeKey, next.activeProfileId);

        // إبقاء المفاتيح القديمة متزامنة مع الطفل النشط للتوافق مع شاشات الإعداد الأولي
        final active = next.activeProfile;
        box.put('child_name', active.name);
        box.put('child_age', active.age);
        box.put('avatar_index', active.avatarIndex);
      }
      SyncQueueService.markDirty('profiles');
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'child_profiles_save');
    }
  }

  void switchProfile(String id) {
    if (state.activeProfileId == id) return;
    if (!state.profiles.any((p) => p.id == id)) return;
    final next = ChildProfilesState(
      profiles: state.profiles,
      activeProfileId: id,
    );
    state = next;
    _save(next);
  }

  /// يضيف طفلاً جديداً (حتى 5 كحد أقصى) وينتقل لملفه المعزول فوراً.
  bool addProfile({
    required String name,
    required int age,
    int avatarIndex = 0,
  }) {
    final trimmed = name.trim();
    if (trimmed.length < 2 || !state.canAddMore) return false;

    final usedIds = state.profiles.map((p) => p.id).toSet();
    int seq = 2;
    while (usedIds.contains('profile_$seq')) {
      seq++;
    }
    final added = ManagedChildProfile(
      id: 'profile_$seq',
      name: trimmed,
      age: age.clamp(3, 12),
      avatarIndex: avatarIndex.clamp(0, 4),
    );
    final next = ChildProfilesState(
      profiles: [...state.profiles, added],
      activeProfileId: added.id,
    );
    state = next;
    _save(next);
    return true;
  }

  void updateProfile({
    required String id,
    required String name,
    required int age,
    required int avatarIndex,
  }) {
    final trimmed = name.trim();
    if (trimmed.length < 2) return;
    final updated = state.profiles.map((p) {
      if (p.id != id) return p;
      return p.copyWith(
        name: trimmed,
        age: age.clamp(3, 12),
        avatarIndex: avatarIndex.clamp(0, 4),
      );
    }).toList();
    final next = ChildProfilesState(
      profiles: updated,
      activeProfileId: state.activeProfileId,
    );
    state = next;
    _save(next);
  }

  /// يحذف ملف الطفل المحدد ومفاتيحه المعزولة فقط (يبقي طفلاً واحداً على الأقل).
  void deleteProfile(String id) {
    if (state.profiles.length <= 1) return;
    if (!state.profiles.any((p) => p.id == id)) return;

    _clearScopedKeysFor(id);
    final remaining = state.profiles.where((p) => p.id != id).toList();
    final nextActive = state.activeProfileId == id
        ? remaining.first.id
        : state.activeProfileId;
    final next = ChildProfilesState(
      profiles: remaining,
      activeProfileId: nextActive,
    );
    state = next;
    _save(next);
  }

  void _clearScopedKeysFor(String id) {
    final prefix = id == ChildProfilesState.defaultProfileId ? null : '${id}_';
    try {
      for (final boxName in [
        AppConstants.lessonProgressBox,
        AppConstants.masteryRecordBox,
        AppConstants.parentSettingsBox,
      ]) {
        if (!Hive.isBoxOpen(boxName)) continue;
        final box = Hive.box(boxName);
        if (prefix != null) {
          final keysToDelete = box.keys
              .whereType<String>()
              .where((k) => k.startsWith(prefix))
              .toList();
          for (final k in keysToDelete) {
            box.delete(k);
          }
        } else {
          const legacyKeys = [
            'unlocked_units',
            'completed_letters',
            'daily_mission_state_v1',
            'sm2_mastery_v1',
            'assessment_diagnostics_v1',
            'daily_usage_date',
            'daily_usage_seconds',
            'daily_bonus_date',
            'daily_bonus_minutes',
            'daily_usage_history',
          ];
          for (final k in legacyKeys) {
            box.delete(k);
          }
        }
      }
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'delete_sibling_scoped_keys');
    }
  }

  void reloadAfterFullClear() {
    state = _load();
  }
}

final childProfilesManagerProvider =
    NotifierProvider<ChildProfilesNotifier, ChildProfilesState>(
  ChildProfilesNotifier.new,
);

/// معرّف الطفل النشط حالياً — تتابعه كل مزوّدات التقدّم وSM-2 و«مهمة اليوم» لعزل البيانات.
final activeChildIdProvider = Provider<String>((ref) {
  return ref.watch(
    childProfilesManagerProvider.select((s) => s.activeProfileId),
  );
});
