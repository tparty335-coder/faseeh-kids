import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:faseeh_kids/core/l10n/parent_strings.dart';
import 'package:faseeh_kids/core/router/app_router.dart';
import 'package:faseeh_kids/core/theme/app_semantic_colors.dart';
import 'package:faseeh_kids/features/assessment/logic/assessment_provider.dart';

/// Localized Assessment & Remedial Clinic card inside `ParentDashboardScreen`.
class ParentAssessmentCard extends ConsumerWidget {
  final ParentStrings s;

  const ParentAssessmentCard({super.key, required this.s});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final diag = ref.watch(assessmentDiagnosticsProvider);
    final prescription = diag.buildPrescription();
    final summaryText = s.assessmentSummaryHint(
      hasWeaknesses: prescription.hasDiagnosedWeaknesses,
      hasQuestions: diag.totalQuestionsAnswered > 0,
      fallbackAr: prescription.summaryAr,
    );

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.school_rounded,
                  color: AppSemanticColors.skyDeep,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    s.assessmentTitle,
                    style: const TextStyle(
                      fontFamily: 'NotoNaskhArabic',
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  s.unitsDone(diag.unitResults.length),
                  style: const TextStyle(
                    fontFamily: 'NotoNaskhArabic',
                    fontWeight: FontWeight.bold,
                    color: AppSemanticColors.skyDeep,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              summaryText,
              style: const TextStyle(
                fontFamily: 'NotoNaskhArabic',
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton.icon(
                  onPressed: () => context.push(
                    AppRouter.assessmentHub,
                    extra: 0,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppSemanticColors.skyDeep,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.quiz_rounded, size: 18),
                  label: Text(
                    s.unitExams,
                    style: const TextStyle(fontFamily: 'NotoNaskhArabic'),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => context.push(
                    AppRouter.assessmentHub,
                    extra: 1,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppSemanticColors.orangeDeep,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.healing_rounded, size: 18),
                  label: Text(
                    s.remedialClinic,
                    style: const TextStyle(fontFamily: 'NotoNaskhArabic'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
