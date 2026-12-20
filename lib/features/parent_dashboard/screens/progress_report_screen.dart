import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:faseeh_kids/core/l10n/parent_strings.dart';
import 'package:faseeh_kids/core/theme/app_colors.dart';
import 'package:faseeh_kids/core/router/app_router.dart';
import 'package:faseeh_kids/core/utils/responsive.dart';
import 'package:faseeh_kids/shared/widgets/faseeh_top_nav_bar.dart';
import 'package:faseeh_kids/features/rewards/logic/rewards_provider.dart';
import '../logic/parent_provider.dart';
import '../widgets/progress_chart.dart';
import 'package:faseeh_kids/core/theme/app_semantic_colors.dart';

class ProgressReportScreen extends ConsumerWidget {
  const ProgressReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weeklyStats = ref.watch(weeklyStatsProvider);
    final letterMastery = ref.watch(letterMasteryGridProvider);
    final streakDays = ref.watch(streakProvider);
    final s = ref.watch(parentStringsProvider);

    final strongLetters = letterMastery.entries
        .where((e) => e.value >= 0.85)
        .map((e) => e.key)
        .toList();
    final needsPracticeLetters = letterMastery.entries
        .where((e) => e.value > 0 && e.value < 0.80)
        .map((e) => e.key)
        .toList();

    return PopScope(
      canPop: GoRouter.maybeOf(context)?.canPop() ?? false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        context.go(AppRouter.parentDashboard);
      },
      child: Directionality(
        textDirection: s.isRtl ? TextDirection.rtl : TextDirection.ltr,
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Column(
              children: [
                FaseehTopNavBar(
                  titleAr: s.reportTitle,
                  backLabel: s.back,
                  homeLabel: s.home,
                  forceRtl: s.isRtl,
                  accentColor: AppSemanticColors.amberDeep,
                  onColoredBackground: true,
                  fallbackBackRoute: AppRouter.parentDashboard,
                ),
                Expanded(
                  child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.weeklyActivity,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ProgressChart(
                weeklyMinutes: weeklyStats,
                dayLabels: s.weekDaysShort,
              ),
              
              const SizedBox(height: 32),
              Text(
                s.letterMastery,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: context.screenWidth < 400 ? 5 : 7,
                      childAspectRatio: 1,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: letterMastery.length,
                    itemBuilder: (context, index) {
                      final letter = letterMastery.keys.elementAt(index);
                      final mastery = letterMastery[letter] ?? 0.0;
                      
                      Color bgColor;
                      if (mastery >= 1.0) {
                        bgColor = AppSemanticColors.greenDeep;
                      } else if (mastery > 0) {
                        bgColor = AppSemanticColors.amberDeep;
                      } else {
                        bgColor = Colors.grey.shade300;
                      }

                      return Semantics(
                        excludeSemantics: true,
                        label: '$letter ${(mastery * 100).round()}%',
                        child: Container(
                          decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            letter,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: mastery > 0 ? Colors.white : AppSemanticColors.slateBody,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              
              const SizedBox(height: 32),
              Text(
                s.strongPoints,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (strongLetters.isEmpty && streakDays == 0)
                ListTile(
                  leading: const Icon(Icons.info_outline, color: Colors.blueGrey),
                  title: Text(s.strongEmpty),
                )
              else ...[
                if (strongLetters.isNotEmpty)
                  ListTile(
                    leading: const Icon(Icons.thumb_up, color: AppSemanticColors.greenDeep),
                    title: Text(s.lettersMastered),
                    subtitle: Text(
                      strongLetters.take(10).join(' • '),
                    ),
                  ),
                if (streakDays > 0)
                  ListTile(
                    leading: const Icon(Icons.local_fire_department, color: AppSemanticColors.amberDeep),
                    title: Text(s.streakTitle),
                    subtitle: Text(s.streakDesc(streakDays)),
                  ),
              ],

              const SizedBox(height: 16),
              Text(
                s.needsPractice,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (needsPracticeLetters.isEmpty)
                ListTile(
                  leading: const Icon(Icons.check_circle_outline, color: AppSemanticColors.tealDeep),
                  title: Text(s.needsPracticeEmpty),
                )
              else
                ListTile(
                  leading: const Icon(Icons.trending_up, color: AppSemanticColors.amberDeep),
                  title: Text(s.needsPractice),
                  subtitle: Text(
                    needsPracticeLetters.take(10).join(' • '),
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
}
