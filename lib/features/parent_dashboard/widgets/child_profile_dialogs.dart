import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:faseeh_kids/core/l10n/parent_strings.dart';
import 'package:faseeh_kids/core/router/app_router.dart';
import 'package:faseeh_kids/core/services/child_profiles_service.dart';
import 'package:faseeh_kids/core/services/daily_usage_tracker.dart';
import 'package:faseeh_kids/core/services/parent_auth_service.dart';
import 'package:faseeh_kids/core/theme/app_semantic_colors.dart';
import 'package:faseeh_kids/core/utils/app_error_reporter.dart';
import 'package:faseeh_kids/core/utils/constants.dart';
import 'package:faseeh_kids/features/home/logic/home_provider.dart';
import '../logic/parent_provider.dart';

/// Isolated sibling management & account reset dialogs extracted from
/// `ParentDashboardScreen` to keep screens focused and under 600 lines.
class ChildProfileDialogs {
  ChildProfileDialogs._();

  static Future<void> showProfileDialog(
    BuildContext context,
    WidgetRef ref, {
    required ParentStrings s,
    ManagedChildProfile? editing,
  }) async {
    final nameCtrl = TextEditingController(text: editing?.name ?? '');
    int age = editing?.age ?? 6;
    int avatarIdx = editing?.avatarIndex ?? 0;
    String? err;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Directionality(
          textDirection: s.isRtl ? TextDirection.rtl : TextDirection.ltr,
          child: AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            title: Text(
              editing == null ? s.addDialogTitle : s.editDialogTitle,
              style: const TextStyle(
                fontFamily: 'NotoNaskhArabic',
                fontWeight: FontWeight.bold,
              ),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: nameCtrl,
                    autofocus: true,
                    decoration: InputDecoration(
                      labelText: s.childName,
                      errorText: err,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    '${s.childAge}: $age ${s.years}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  SliderTheme(
                    data: SliderTheme.of(ctx).copyWith(
                      activeTrackColor: AppSemanticColors.amberDeep,
                      thumbColor: AppSemanticColors.amberDeep,
                    ),
                    child: Slider(
                      value: age.toDouble().clamp(3.0, 10.0),
                      min: 3,
                      max: 10,
                      divisions: 7,
                      onChanged: (v) => setState(() => age = v.round()),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    children: List.generate(5, (i) {
                      final selected = avatarIdx == i;
                      return ChoiceChip(
                        label: Text('${i + 1}'),
                        avatar: const Icon(Icons.face_rounded, size: 18),
                        selected: selected,
                        selectedColor: AppSemanticColors.amberDeep,
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : AppSemanticColors.slateTitle,
                          fontWeight: FontWeight.bold,
                        ),
                        onSelected: (_) => setState(() => avatarIdx = i),
                      );
                    }),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: Text(s.cancel),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppSemanticColors.blueDeep,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  if (nameCtrl.text.trim().length < 2) {
                    setState(() => err = s.nameTooShort);
                    return;
                  }
                  Navigator.of(ctx).pop(true);
                },
                child: Text(editing == null ? s.add : s.save),
              ),
            ],
          ),
        ),
      ),
    );

    if (saved == true) {
      final manager = ref.read(childProfilesManagerProvider.notifier);
      if (editing == null) {
        manager.addProfile(
          name: nameCtrl.text,
          age: age,
          avatarIndex: avatarIdx,
        );
      } else {
        manager.updateProfile(
          id: editing.id,
          name: nameCtrl.text,
          age: age,
          avatarIndex: avatarIdx,
        );
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(s.switchedProfileSnack(nameCtrl.text.trim()))),
        );
      }
    }
    nameCtrl.dispose();
  }

  static Future<void> confirmDeleteActiveChild(
    BuildContext context,
    WidgetRef ref,
    ParentStrings s,
    ManagedChildProfile active,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: s.isRtl ? TextDirection.rtl : TextDirection.ltr,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Text(s.confirmDeleteOneTitle),
          content: Text(s.confirmDeleteOneBody(active.name)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(s.cancel),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppSemanticColors.redDeep,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(s.delete),
            ),
          ],
        ),
      ),
    );
    if (ok == true) {
      ref.read(childProfilesManagerProvider.notifier).deleteProfile(active.id);
    }
  }

  static Future<void> confirmDeleteAccount(
    BuildContext context,
    WidgetRef ref,
    ParentStrings s,
  ) async {
    final isSignedIn = ref.read(parentAuthProvider).isSignedIn;
    final pwCtrl = TextEditingController();
    bool obscure = true;
    String? inlineError;

    final passwordResult = await showDialog<String?>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Directionality(
          textDirection: s.isRtl ? TextDirection.rtl : TextDirection.ltr,
          child: AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            title: Text(
              s.deleteDialogTitle,
              style: const TextStyle(
                fontFamily: 'NotoNaskhArabic',
                fontWeight: FontWeight.bold,
              ),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    s.deleteDialogBody,
                    style: const TextStyle(fontFamily: 'NotoNaskhArabic'),
                  ),
                  if (isSignedIn) ...[
                    const SizedBox(height: 12),
                    Text(
                      s.cloudDeleteReauthPrompt,
                      style: const TextStyle(
                        fontFamily: 'NotoNaskhArabic',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: pwCtrl,
                      obscureText: obscure,
                      decoration: InputDecoration(
                        labelText: s.cloudPasswordLabel,
                        errorText: inlineError,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            obscure
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () => setState(() => obscure = !obscure),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(null),
                child: Text(s.cancel),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppSemanticColors.redDeep,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  if (isSignedIn && pwCtrl.text.isEmpty) {
                    setState(() => inlineError = s.cloudShortPassword);
                    return;
                  }
                  Navigator.of(ctx).pop(isSignedIn ? pwCtrl.text : '');
                },
                child: Text(s.confirmDeleteAll),
              ),
            ],
          ),
        ),
      ),
    );
    pwCtrl.dispose();

    if (passwordResult == null) return;

    // Fail-closed: if a Firebase account is signed in, remote deletion MUST succeed
    // (after password re-auth) before local Hive data is cleared.
    final remoteErr = await ParentAuthNotifier.deleteRemoteAccountAndBackup(
      currentPassword: isSignedIn ? passwordResult : null,
    );
    if (remoteErr != null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(s.cloudAuthError(remoteErr))),
        );
      }
      return;
    }

    try {
      for (final boxName in [
        AppConstants.childProfileBox,
        AppConstants.lessonProgressBox,
        AppConstants.activityResultBox,
        AppConstants.masteryRecordBox,
        AppConstants.streakDataBox,
        AppConstants.storyProgressBox,
        AppConstants.parentSettingsBox,
        AppConstants.syncQueueBox,
      ]) {
        if (Hive.isBoxOpen(boxName)) {
          await Hive.box(boxName).clear();
        }
      }
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'delete_account_clear_hive');
    }

    ref.read(childProfilesManagerProvider.notifier).reloadAfterFullClear();
    ref.read(dailyUsageProvider.notifier).resetToday();
    ref.read(completedLettersProvider.notifier).reset();
    ref.read(parentSettingsProvider.notifier).updateSettings(const ParentSettings());
    ref.read(unlockedUnitsProvider.notifier).reset();

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.deletedAllSnack)),
      );
      context.go(AppRouter.onboarding);
    }
  }
}
