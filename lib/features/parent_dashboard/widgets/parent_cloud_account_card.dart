import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:faseeh_kids/core/l10n/parent_strings.dart';
import 'package:faseeh_kids/core/services/backup_sync_service.dart';
import 'package:faseeh_kids/core/services/child_profiles_service.dart';
import 'package:faseeh_kids/core/services/parent_auth_service.dart';
import 'package:faseeh_kids/core/theme/app_semantic_colors.dart';

/// Optional parent-only Firebase Auth + Firestore cloud backup card.
/// Rendered strictly behind the Parent Gate inside `ParentDashboardScreen`.
class ParentCloudAccountCard extends ConsumerWidget {
  const ParentCloudAccountCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(parentStringsProvider);
    final auth = ref.watch(parentAuthProvider);
    final notifier = ref.read(parentAuthProvider.notifier);

    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppSemanticColors.slateSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: auth.isSignedIn
              ? AppSemanticColors.tealDeep.withValues(alpha: 0.45)
              : AppSemanticColors.slateBorder,
          width: 1.4,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                auth.isSignedIn ? Icons.cloud_done_rounded : Icons.cloud_outlined,
                color: auth.isSignedIn
                    ? AppSemanticColors.tealDeep
                    : AppSemanticColors.slateMuted,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  s.cloudTitle,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: AppSemanticColors.slateTitle,
                  ),
                ),
              ),
              if (auth.isBusy)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            auth.isSignedIn
                ? s.cloudSignedInAs(auth.email ?? auth.uid ?? '')
                : s.cloudOfflineSubtitle,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppSemanticColors.slateBody,
            ),
          ),
          if (auth.isSignedIn && auth.pendingCount > 0) ...[
            const SizedBox(height: 4),
            Text(
              s.cloudPendingCount(auth.pendingCount),
              style: const TextStyle(
                fontSize: 12,
                color: AppSemanticColors.amberDark,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 10),
          if (!auth.isSignedIn)
            ElevatedButton.icon(
              onPressed: auth.isBusy
                  ? null
                  : () => _showAuthDialog(context, ref, s),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppSemanticColors.tealDeep,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 44),
              ),
              icon: const Icon(Icons.login_rounded, size: 18),
              label: Text(
                s.cloudSignInBtn,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: auth.isBusy
                      ? null
                      : () async {
                          final ok = await notifier.syncNow();
                          if (context.mounted) {
                            final err = ref.read(parentAuthProvider).errorCode;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  ok
                                      ? s.cloudSyncedSnack
                                      : (err == 'backup-too-large'
                                          ? s.cloudAuthError(err!)
                                          : s.cloudSyncFailSnack),
                                ),
                              ),
                            );
                          }
                        },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppSemanticColors.tealDeep,
                    side: const BorderSide(color: AppSemanticColors.tealDeep),
                  ),
                  icon: const Icon(Icons.cloud_upload_outlined, size: 18),
                  label: Text(s.cloudSyncNowBtn),
                ),
                OutlinedButton.icon(
                  onPressed: auth.isBusy
                      ? null
                      : () async {
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => Directionality(
                              textDirection: s.isRtl ? TextDirection.rtl : TextDirection.ltr,
                              child: AlertDialog(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                title: Text(s.cloudRestoreConfirmTitle),
                                content: Text(s.cloudRestoreConfirmBody),
                                actions: [
                                  TextButton(
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppSemanticColors.slateTitle,
                                    ),
                                    onPressed: () => Navigator.of(ctx).pop(false),
                                    child: Text(s.cancel),
                                  ),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppSemanticColors.skyDeep,
                                      foregroundColor: Colors.white,
                                    ),
                                    onPressed: () => Navigator.of(ctx).pop(true),
                                    child: Text(s.cloudRestoreConfirmAction),
                                  ),
                                ],
                              ),
                            ),
                          );
                          if (confirmed != true) return;

                          final status = await notifier.restoreFromCloud();
                          if (status == BackupRestoreStatus.success) {
                            ref
                                .read(childProfilesManagerProvider.notifier)
                                .reloadAfterFullClear();
                            ref.invalidate(parentLocaleProvider);
                          }
                          if (context.mounted) {
                            final err = ref.read(parentAuthProvider).errorCode;
                            final canUndo = status == BackupRestoreStatus.success &&
                                BackupSyncService.lastPreRestoreSnapshot != null;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  status == BackupRestoreStatus.success
                                      ? s.backupRestoredSnack
                                      : (err != null
                                          ? s.cloudAuthError(err)
                                          : s.backupInvalidSnack),
                                ),
                                action: canUndo
                                    ? SnackBarAction(
                                        label: s.cloudRestoreUndo,
                                        onPressed: () async {
                                          final undoStatus = await BackupSyncService
                                              .restoreLastSafetySnapshot();
                                          if (undoStatus ==
                                              BackupRestoreStatus.success) {
                                            ref
                                                .read(childProfilesManagerProvider
                                                    .notifier)
                                                .reloadAfterFullClear();
                                            ref.invalidate(parentLocaleProvider);
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    s.cloudRestoreUndoneSnack,
                                                  ),
                                                ),
                                              );
                                            }
                                          }
                                        },
                                      )
                                    : null,
                              ),
                            );
                          }
                        },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppSemanticColors.skyDeep,
                    side: const BorderSide(color: AppSemanticColors.skyDeep),
                  ),
                  icon: const Icon(Icons.cloud_download_outlined, size: 18),
                  label: Text(s.cloudRestoreBtn),
                ),
                TextButton.icon(
                  onPressed: auth.isBusy ? null : () => notifier.signOut(),
                  style: TextButton.styleFrom(
                    foregroundColor: AppSemanticColors.redDeep,
                  ),
                  icon: const Icon(Icons.logout_rounded, size: 18),
                  label: Text(s.cloudSignOutBtn),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Future<void> _showAuthDialog(
    BuildContext context,
    WidgetRef ref,
    ParentStrings s,
  ) async {
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    bool isRegister = false;
    bool obscure = true;
    String? inlineError;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Directionality(
          textDirection: s.isRtl ? TextDirection.rtl : TextDirection.ltr,
          child: AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            title: Text(
              isRegister ? s.cloudTabRegister : s.cloudTabSignIn,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SegmentedButton<bool>(
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.resolveWith((states) {
                        if (states.contains(WidgetState.selected)) {
                          return AppSemanticColors.tealDeep;
                        }
                        return Colors.white;
                      }),
                      foregroundColor: WidgetStateProperty.resolveWith((states) {
                        if (states.contains(WidgetState.selected)) {
                          return Colors.white;
                        }
                        return AppSemanticColors.slateTitle;
                      }),
                    ),
                    segments: [
                      ButtonSegment<bool>(value: false, label: Text(s.cloudTabSignIn)),
                      ButtonSegment<bool>(value: true, label: Text(s.cloudTabRegister)),
                    ],
                    selected: {isRegister},
                    onSelectionChanged: (sel) =>
                        setState(() => isRegister = sel.first),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    s.cloudParentOnlyNote,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppSemanticColors.slateMuted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    decoration: InputDecoration(
                      labelText: s.cloudEmailLabel,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: passCtrl,
                    obscureText: obscure,
                    decoration: InputDecoration(
                      labelText: s.cloudPasswordLabel,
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
                  if (inlineError != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      inlineError!,
                      style: const TextStyle(
                        color: AppSemanticColors.redDeep,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  if (!isRegister)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: AppSemanticColors.tealDeep,
                        ),
                        onPressed: () async {
                          final email = emailCtrl.text.trim();
                          if (!email.contains('@')) {
                            setState(() => inlineError = s.cloudInvalidEmail);
                            return;
                          }
                          final ok = await ref
                              .read(parentAuthProvider.notifier)
                              .sendPasswordReset(email);
                          if (!ctx.mounted) return;
                          if (ok) {
                            Navigator.of(ctx).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(s.cloudResetSent)),
                            );
                          } else {
                            final code =
                                ref.read(parentAuthProvider).errorCode ?? 'unknown';
                            setState(() => inlineError = s.cloudAuthError(code));
                          }
                        },
                        child: Text(s.cloudForgotPw),
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: AppSemanticColors.slateTitle,
                ),
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(s.cancel),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppSemanticColors.tealDeep,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  final email = emailCtrl.text.trim();
                  final pass = passCtrl.text;
                  if (!email.contains('@')) {
                    setState(() => inlineError = s.cloudInvalidEmail);
                    return;
                  }
                  if (pass.length < 6) {
                    setState(() => inlineError = s.cloudShortPassword);
                    return;
                  }
                  final notifier = ref.read(parentAuthProvider.notifier);
                  final ok = isRegister
                      ? await notifier.register(email, pass)
                      : await notifier.signIn(email, pass);
                  if (!ctx.mounted) return;
                  if (ok) {
                    Navigator.of(ctx).pop();
                  } else {
                    final code =
                        ref.read(parentAuthProvider).errorCode ?? 'unknown';
                    setState(() => inlineError = s.cloudAuthError(code));
                  }
                },
                child: Text(isRegister ? s.cloudTabRegister : s.cloudTabSignIn),
              ),
            ],
          ),
        ),
      ),
    );

    emailCtrl.dispose();
    passCtrl.dispose();
  }
}
