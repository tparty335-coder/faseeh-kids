import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:faseeh_kids/core/l10n/parent_strings.dart';
import 'package:faseeh_kids/core/services/daily_usage_tracker.dart';
import 'package:faseeh_kids/core/theme/app_semantic_colors.dart';
import '../logic/parent_provider.dart';
import 'settings_toggle.dart';

/// Localized App Settings card (Parent UI language, daily time limit, audio,
/// dark mode, and free-browse toggle) extracted from `ParentDashboardScreen`.
class ParentSettingsCard extends ConsumerWidget {
  final ParentStrings s;

  const ParentSettingsCard({super.key, required this.s});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(parentSettingsProvider);
    final usage = ref.watch(dailyUsageProvider);
    final activeLocale = ref.watch(parentLocaleProvider);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.parentLanguageLabel,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 3),
            Text(
              s.parentLanguageHint,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppSemanticColors.slateMuted,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: ParentLocale.values.map((loc) {
                final selected = activeLocale == loc;
                return Semantics(
                  button: true,
                  selected: selected,
                  excludeSemantics: true,
                  label: loc.nativeLabel,
                  child: ChoiceChip(
                    label: Text(loc.nativeLabel),
                    selected: selected,
                    selectedColor: AppSemanticColors.tealDeep,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : AppSemanticColors.slateTitle,
                      fontWeight: FontWeight.w800,
                    ),
                    onSelected: (_) =>
                        ref.read(parentLocaleProvider.notifier).setLocale(loc),
                  ),
                );
              }).toList(),
            ),
            const Divider(height: 28),
            Text(
              s.dailyLimitTitle(settings.dailyTimeLimit),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: AppSemanticColors.amberDeep,
                inactiveTrackColor: Colors.grey.shade300,
                thumbColor: AppSemanticColors.amberDeep,
                activeTickMarkColor: Colors.white70,
                inactiveTickMarkColor: Colors.grey.shade500,
              ),
              child: Slider(
                value: settings.dailyTimeLimit.toDouble(),
                min: 10,
                max: 60,
                divisions: 5,
                label: s.minutes(settings.dailyTimeLimit),
                onChanged: (val) {
                  ref.read(parentSettingsProvider.notifier).updateSettings(
                        settings.copyWith(dailyTimeLimit: val.toInt()),
                      );
                },
              ),
            ),
            Text(
              s.usedToday(
                usage.usedMinutes,
                usage.effectiveLimitMinutes(settings.dailyTimeLimit),
                usage.bonusMinutes,
              ),
              style: TextStyle(
                fontSize: 13,
                color: usage.isLimitReached(settings.dailyTimeLimit)
                    ? AppSemanticColors.redDeep
                    : AppSemanticColors.slateBody,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    ref.read(dailyUsageProvider.notifier).grantBonusMinutes(15);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(s.added15Snack)),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppSemanticColors.amberDark,
                    side: const BorderSide(
                      color: AppSemanticColors.amberDark,
                      width: 1.5,
                    ),
                  ),
                  icon: const Icon(Icons.more_time_rounded, size: 18),
                  label: Text(s.add15Min),
                ),
                TextButton.icon(
                  onPressed: () {
                    ref.read(dailyUsageProvider.notifier).resetToday();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(s.resetTimerSnack)),
                    );
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: AppSemanticColors.slateTitle,
                  ),
                  icon: const Icon(Icons.restart_alt_rounded, size: 18),
                  label: Text(s.resetTimer),
                ),
              ],
            ),
            const Divider(),
            SettingsToggle(
              label: s.sfxTitle,
              description: s.sfxDesc,
              value: settings.soundEnabled,
              onChanged: (val) => ref
                  .read(parentSettingsProvider.notifier)
                  .updateSettings(settings.copyWith(soundEnabled: val)),
            ),
            const Divider(),
            SettingsToggle(
              label: s.musicTitle,
              description: s.musicDesc,
              value: settings.musicEnabled,
              onChanged: (val) => ref
                  .read(parentSettingsProvider.notifier)
                  .updateSettings(settings.copyWith(musicEnabled: val)),
            ),
            const Divider(),
            SettingsToggle(
              label: s.nightTitle,
              description: s.nightDesc,
              value: settings.nightMode,
              onChanged: (val) => ref
                  .read(parentSettingsProvider.notifier)
                  .updateSettings(settings.copyWith(nightMode: val)),
            ),
            const Divider(),
            SettingsToggle(
              label: s.unlockAllTitle,
              description: s.unlockAllDesc,
              value: settings.unlockAllLettersForReview,
              onChanged: (val) => ref
                  .read(parentSettingsProvider.notifier)
                  .updateSettings(
                    settings.copyWith(unlockAllLettersForReview: val),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
