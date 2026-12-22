import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:faseeh_kids/core/l10n/parent_strings.dart';
import 'package:faseeh_kids/core/services/pronunciation_consent_service.dart';
import 'package:faseeh_kids/core/theme/app_semantic_colors.dart';

/// Parent-controlled opt-in card for the optional Arabic Pronunciation Coach.
/// Stays disabled until a parent explicitly enables it behind the Parent Gate.
class ParentPronunciationCard extends ConsumerWidget {
  final ParentStrings s;
  const ParentPronunciationCard({super.key, required this.s});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(pronunciationConsentProvider);

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: SwitchListTile(
          contentPadding: EdgeInsets.zero,
          activeTrackColor: AppSemanticColors.tealDeep,
          secondary: const Icon(
            Icons.mic_rounded,
            color: AppSemanticColors.tealDeep,
          ),
          title: Text(
            s.pronunciationCoachTitle,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: Text(
            s.pronunciationCoachDisclosure,
            style: const TextStyle(fontSize: 12, height: 1.45),
          ),
          value: enabled,
          onChanged: (next) async {
            await ref
                .read(pronunciationConsentProvider.notifier)
                .setConsent(next);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    next
                        ? s.pronunciationCoachEnabledSnack
                        : s.pronunciationCoachDisabledSnack,
                  ),
                ),
              );
            }
          },
        ),
      ),
    );
  }
}
