import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:faseeh_kids/core/l10n/parent_strings.dart';
import 'package:faseeh_kids/core/router/app_router.dart';
import 'package:faseeh_kids/core/services/analytics_service.dart';
import 'package:faseeh_kids/core/services/backup_sync_service.dart';
import 'package:faseeh_kids/core/services/child_profiles_service.dart';
import 'package:faseeh_kids/core/services/daily_usage_tracker.dart';
import 'package:faseeh_kids/core/theme/app_colors.dart';
import 'package:faseeh_kids/core/theme/app_semantic_colors.dart';
import 'package:faseeh_kids/core/utils/constants.dart';
import 'package:faseeh_kids/features/rewards/logic/rewards_provider.dart';
import 'package:faseeh_kids/shared/widgets/faseeh_top_nav_bar.dart';
import 'package:faseeh_kids/shared/widgets/legal_info_dialog.dart';
import '../widgets/child_profile_dialogs.dart';
import '../widgets/parent_assessment_card.dart';
import '../widgets/parent_cloud_account_card.dart';
import '../widgets/parent_pronunciation_card.dart';
import '../widgets/parent_settings_card.dart';

class ParentDashboardScreen extends ConsumerWidget {
  const ParentDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profilesState = ref.watch(childProfilesManagerProvider);
    final activeProfile = profilesState.activeProfile;
    final profiles = profilesState.profiles;
    final usage = ref.watch(dailyUsageProvider);
    final s = ref.watch(parentStringsProvider);
    final funnel = AnalyticsService.snapshotCounts();

    return PopScope(
      canPop: GoRouter.maybeOf(context)?.canPop() ?? false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        context.go(AppRouter.homeMap);
      },
      child: Directionality(
        textDirection: s.isRtl ? TextDirection.rtl : TextDirection.ltr,
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Column(
              children: [
                FaseehTopNavBar(
                  titleAr: s.dashboardTitle,
                  backLabel: s.back,
                  homeLabel: s.home,
                  forceRtl: s.isRtl,
                  accentColor: AppSemanticColors.amberDeep,
                  onColoredBackground: true,
                  trailingWidget: Semantics(
                    button: true,
                    excludeSemantics: true,
                    label: s.detailedReportTooltip,
                    child: Tooltip(
                      message: s.detailedReportTooltip,
                      child: Material(
                        color: Colors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => context.push(AppRouter.progressReport),
                          child: const Padding(
                            padding: EdgeInsets.all(10),
                            child: Icon(
                              Icons.show_chart_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Real Sibling Profile Switcher (1..5 isolated children) ──
                        Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16.0,
                              vertical: 8.0,
                            ),
                            child: Row(
                              children: [
                                const CircleAvatar(
                                  backgroundColor: AppSemanticColors.blueDeep,
                                  child: Icon(Icons.person, color: Colors.white),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        s.activeChildLabel,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          color: AppSemanticColors.slateMuted,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      DropdownButtonHideUnderline(
                                        child: DropdownButton<String>(
                                          value: activeProfile.id,
                                          isExpanded: true,
                                          isDense: true,
                                          items: profiles
                                              .map(
                                                (p) => DropdownMenuItem(
                                                  value: p.id,
                                                  child: Text(
                                                    '${p.name} (${p.age} ${s.years})',
                                                    style: const TextStyle(
                                                      fontSize: 16.5,
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              )
                                              .toList(),
                                          onChanged: (val) {
                                            if (val == null || val == activeProfile.id) {
                                              return;
                                            }
                                            ref
                                                .read(childProfilesManagerProvider.notifier)
                                                .switchProfile(val);
                                            final next = profiles.firstWhere((p) => p.id == val);
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  s.switchedProfileSnack(next.name),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: s.editChild,
                                  icon: const Icon(
                                    Icons.edit_rounded,
                                    color: AppSemanticColors.amberDark,
                                  ),
                                  onPressed: () => ChildProfileDialogs.showProfileDialog(
                                    context,
                                    ref,
                                    s: s,
                                    editing: activeProfile,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // ── Progress Report Card ──
                        Semantics(
                          button: true,
                          excludeSemantics: true,
                          label: s.progressReport,
                          child: GestureDetector(
                            onTap: () => context.push(AppRouter.progressReport),
                            child: Card(
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            s.progressReport,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        const Icon(
                                          Icons.arrow_forward_ios_rounded,
                                          size: 16,
                                          color: AppSemanticColors.slateMuted,
                                        ),
                                      ],
                                    ),
                                    const Divider(),
                                    ListTile(
                                      contentPadding: EdgeInsets.zero,
                                      leading: const Icon(
                                        Icons.star,
                                        color: AppSemanticColors.amberDeep,
                                      ),
                                      title: Text(s.lettersMastered),
                                      trailing: Text(
                                        s.outOf28(
                                          ref.watch(progressStatsProvider).lettersMastered,
                                        ),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                    LinearProgressIndicator(
                                      value: ref
                                          .watch(progressStatsProvider)
                                          .completionPercentage,
                                      backgroundColor: Colors.grey.shade200,
                                      color: AppSemanticColors.greenDeep,
                                      minHeight: 8,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    const SizedBox(height: 16),
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: _buildStatItem(
                                            s.timeToday,
                                            s.minutes(usage.usedMinutes),
                                            Icons.timer,
                                          ),
                                        ),
                                        Expanded(
                                          child: _buildStatItem(
                                            s.accuracy,
                                            '${(ref.watch(progressStatsProvider).completionPercentage * 100).toInt()}%',
                                            Icons.check_circle,
                                          ),
                                        ),
                                        Expanded(
                                          child: _buildStatItem(
                                            s.streak,
                                            s.formatDays(ref.watch(streakProvider)),
                                            Icons.local_fire_department,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // ── Assessment & Remedial Clinic Card ──
                        ParentAssessmentCard(s: s),
                        const SizedBox(height: 24),

                        Text(
                          s.appSettings,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        ParentSettingsCard(s: s),
                        const SizedBox(height: 24),

                        Text(
                          s.accountsPrivacy,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 14),
                        Card(
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            leading: const Icon(
                              Icons.analytics_outlined,
                              color: AppSemanticColors.tealDeep,
                            ),
                            title: Text(
                              s.localStatsTitle,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              s.localStatsBody(
                                funnel[AnalyticsEvent.letterCompleted.key] ?? 0,
                                funnel[AnalyticsEvent.dailyMissionCompleted.key] ?? 0,
                                funnel[AnalyticsEvent.placementDone.key] ?? 0,
                              ),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const ParentCloudAccountCard(),
                        const SizedBox(height: 12),
                        ParentPronunciationCard(s: s),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  await BackupSyncService.copyBackupToClipboard();
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(s.backupCopiedSnack)),
                                    );
                                  }
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppSemanticColors.skyDeep,
                                  side: const BorderSide(
                                    color: AppSemanticColors.skyDeep,
                                    width: 1.5,
                                  ),
                                ),
                                icon: const Icon(Icons.copy_all_rounded, size: 18),
                                label: Text(
                                  s.backupCopyBtn,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  final status =
                                      await BackupSyncService.restoreFromClipboard();
                                  if (status == BackupRestoreStatus.success) {
                                    ref
                                        .read(childProfilesManagerProvider.notifier)
                                        .reloadAfterFullClear();
                                    ref.invalidate(parentLocaleProvider);
                                  }
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          status == BackupRestoreStatus.success
                                              ? s.backupRestoredSnack
                                              : s.backupInvalidSnack,
                                        ),
                                      ),
                                    );
                                  }
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppSemanticColors.tealDeep,
                                  side: const BorderSide(
                                    color: AppSemanticColors.tealDeep,
                                    width: 1.5,
                                  ),
                                ),
                                icon: const Icon(Icons.restore_rounded, size: 18),
                                label: Text(
                                  s.backupRestoreBtn,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: profilesState.canAddMore
                              ? () => ChildProfileDialogs.showProfileDialog(
                                    context,
                                    ref,
                                    s: s,
                                  )
                              : () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(s.maxChildrenReached)),
                                  );
                                },
                          icon: const Icon(Icons.person_add_alt_1_rounded),
                          label: Text(
                            s.addChildCount(
                              profiles.length,
                              AppConstants.maxChildProfiles,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppSemanticColors.amberDark,
                            side: const BorderSide(
                              color: AppSemanticColors.amberDark,
                              width: 1.5,
                            ),
                            minimumSize: const Size(double.infinity, 50),
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () => ChildProfileDialogs.showProfileDialog(
                            context,
                            ref,
                            s: s,
                            editing: activeProfile,
                          ),
                          icon: const Icon(Icons.edit_rounded),
                          label: Text(s.editChild),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppSemanticColors.amberDark,
                            side: const BorderSide(
                              color: AppSemanticColors.amberDark,
                              width: 1.5,
                            ),
                            minimumSize: const Size(double.infinity, 50),
                          ),
                        ),
                        if (profiles.length > 1) ...[
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: () =>
                                ChildProfileDialogs.confirmDeleteActiveChild(
                              context,
                              ref,
                              s,
                              activeProfile,
                            ),
                            icon: const Icon(Icons.person_remove_rounded),
                            label: Text(s.deleteActiveChild),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppSemanticColors.redDeep,
                              side: const BorderSide(
                                color: AppSemanticColors.redDeep,
                                width: 1.5,
                              ),
                              minimumSize: const Size(double.infinity, 50),
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () => context.push(AppRouter.placementTest),
                          icon: const Icon(Icons.quiz_outlined),
                          label: Text(s.retakePlacement),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppSemanticColors.amberDark,
                            side: const BorderSide(
                              color: AppSemanticColors.amberDark,
                              width: 1.5,
                            ),
                            minimumSize: const Size(double.infinity, 50),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => LegalInfoDialog.show(
                                  context,
                                  isPrivacy: true,
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppSemanticColors.slateTitle,
                                  side: const BorderSide(
                                    color: AppSemanticColors.slateTextMuted,
                                    width: 1.5,
                                  ),
                                ),
                                icon: const Icon(Icons.privacy_tip_outlined, size: 18),
                                label: Text(s.privacyPolicy),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => LegalInfoDialog.show(
                                  context,
                                  isPrivacy: false,
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppSemanticColors.slateTitle,
                                  side: const BorderSide(
                                    color: AppSemanticColors.slateTextMuted,
                                    width: 1.5,
                                  ),
                                ),
                                icon: const Icon(Icons.description_outlined, size: 18),
                                label: Text(s.termsOfUse),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        TextButton.icon(
                          onPressed: () => ChildProfileDialogs.confirmDeleteAccount(
                            context,
                            ref,
                            s,
                          ),
                          icon: const Icon(Icons.delete, color: AppSemanticColors.redDeep),
                          label: Text(
                            s.deleteAccount,
                            style: const TextStyle(color: AppSemanticColors.redDeep),
                          ),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(double.infinity, 50),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Column(
        children: [
          Icon(icon, color: AppSemanticColors.amberDeep),
          const SizedBox(height: 4),
          Text(
            value,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppSemanticColors.slateMuted,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
