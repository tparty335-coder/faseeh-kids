import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:faseeh_kids/core/router/app_router.dart';
import 'package:faseeh_kids/core/utils/responsive.dart';
import 'package:faseeh_kids/features/assessment/data/assessment_curriculum_data.dart';
import 'package:faseeh_kids/features/assessment/logic/assessment_provider.dart';
import 'package:faseeh_kids/features/assessment/models/assessment_models.dart';
import 'package:faseeh_kids/features/assessment/widgets/playful_design_kit.dart';
import 'package:faseeh_kids/shared/widgets/faseeh_top_nav_bar.dart';
import 'package:faseeh_kids/core/theme/app_semantic_colors.dart';
part 'assessment_hub_units_tab.dart';
part 'assessment_hub_clinic_tab.dart';
part 'assessment_hub_infinite_tab.dart';

/// مركز القياس والتقوية الذكي — ٣ أقسام متكاملة بتصميم قصصي طفولي عالمي (Duolingo ABC / Montessori)
/// متجاوب بدقة من أقدم الهواتف الصغيرة (320×533) حتى أكبر التابلت (960×1600):
/// 1) اختبارات قياس المستوى بعد كل ٧ حروف (٤ وحدات علمية)
/// 2) عيادة صقر للتقوية المخصوصة للتلاميذ الضعفاء (تشخيص آلي + ٦ مسارات علاجية علمية)
/// 3) مصنع التمارين اللانهائي الحر (٢٨ حرفاً × ١٣ نوع تمرين بلا حدود)
class AssessmentHubScreen extends ConsumerStatefulWidget {
  final int initialTab;
  const AssessmentHubScreen({super.key, this.initialTab = 0});

  @override
  ConsumerState<AssessmentHubScreen> createState() =>
      _AssessmentHubScreenState();
}

class _AssessmentHubScreenState extends ConsumerState<AssessmentHubScreen> {
  void _applyState(VoidCallback fn) => setState(fn);

  late int _selectedTab;
  int? _selectedUnitFilter; // null = جميع الحروف الـ ٢٨
  String? _selectedLetterFilter; // null = كل حروف الوحدة/الأبجدية
  ExerciseType? _selectedExerciseType; // null = مزيج ذكي من جميع الأنواع

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab.clamp(0, 2);
  }

  Color get _activeTabAccent {
    switch (_selectedTab) {
      case 1:
        return AppSemanticColors.orangeVivid;
      case 2:
        return PlayfulPalette.grape;
      default:
        return PlayfulPalette.ocean;
    }
  }

  FalconMood get _headerFalconMood {
    switch (_selectedTab) {
      case 1:
        return FalconMood.encouraging;
      case 2:
        return FalconMood.celebrating;
      default:
        return FalconMood.happy;
    }
  }

  void _launchUnitExam(AssessmentUnitSpec unit) {
    HapticFeedback.mediumImpact();
    context.push(
      AppRouter.assessmentSession,
      extra: AssessmentSessionArgs(
        mode: AssessmentSessionMode.unitExam,
        unitIndex: unit.unitIndex,
        targetLetters: unit.letters,
        questionCount: 10,
        titleAr: 'اخْتِبَارُ ${unit.titleAr}',
      ),
    );
  }

  void _launchRemedial({
    required List<String> letters,
    required List<SkillDomain> domains,
    required String titleAr,
  }) {
    HapticFeedback.mediumImpact();
    context.push(
      AppRouter.assessmentSession,
      extra: AssessmentSessionArgs(
        mode: AssessmentSessionMode.remedialClinic,
        targetLetters: letters,
        targetDomains: domains,
        questionCount: 8,
        titleAr: titleAr,
      ),
    );
  }

  void _launchInfinitePractice() {
    HapticFeedback.mediumImpact();
    final letters = _selectedLetterFilter != null
        ? [_selectedLetterFilter!]
        : (_selectedUnitFilter != null
            ? AssessmentCurriculumData.unitByIndex(_selectedUnitFilter!).letters
            : <String>[]);

    final title = _selectedExerciseType != null
        ? _selectedExerciseType!.titleAr
        : (_selectedLetterFilter != null
            ? 'تَدْرِيبٌ لَانِهَائِيٌّ: ${AssessmentCurriculumData.letterSpec(_selectedLetterFilter!).nameAr}'
            : 'التَّمَارِينُ اللَّانِهَائِيَّةُ');

    context.push(
      AppRouter.assessmentSession,
      extra: AssessmentSessionArgs(
        mode: AssessmentSessionMode.infinitePractice,
        unitIndex: _selectedUnitFilter,
        targetLetters: letters,
        specificExerciseType: _selectedExerciseType,
        questionCount: 8,
        titleAr: title,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final diag = ref.watch(assessmentDiagnosticsProvider);
    final isCompact = context.isUltraCompact || context.isSmallPhone;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: PlayfulPalette.skyMid,
        body: StorybookOasisBackground(
          tintAccent: _activeTabAccent,
          child: SafeArea(
            child: Column(
              children: [
                // ── الترويسة القصصية المبهجة مع رفيقنا صقر فصيح ──
                _buildHeader(context, diag, isCompact),

                // ── شريط التبويبات الـ ٣ اللمسي ثلاثي الأبعاد ──
                ResponsiveContentFrame(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.pagePaddingH,
                    vertical: isCompact ? 8 : 12,
                  ),
                  child: _buildSegmentedTabs(context, isCompact),
                ),

                // ── محتوى التبويب المختار ──
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.only(
                      top: isCompact ? 4 : 8,
                      bottom: 28,
                    ),
                    child: ResponsiveContentFrame(
                      child: _selectedTab == 0
                          ? _buildUnitsTab(context, diag)
                          : (_selectedTab == 1
                              ? _buildRemedialClinicTab(context, diag)
                              : _buildInfiniteGeneratorTab(context)),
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

  // ═══════════════════════════════════════════════════════════════════════════
  // الترويسة القصصية المنحنية مع شخصية «صقر فصيح» وشارة الإنجاز الذهبية
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildHeader(
    BuildContext context,
    AssessmentDiagnosticsState diag,
    bool isCompact,
  ) {
    final isTablet = context.isTablet;
    final accent = _activeTabAccent;
    final darkAccent = PlayfulPalette.darken(accent, 0.20);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [darkAccent, accent],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: darkAccent.withValues(alpha: 0.40),
            offset: const Offset(0, 5),
            blurRadius: 0,
          ),
          BoxShadow(
            color: accent.withValues(alpha: 0.22),
            offset: const Offset(0, 12),
            blurRadius: 20,
          ),
        ],
      ),
      padding: EdgeInsets.only(
        top: isCompact ? 4 : 8,
        bottom: isCompact ? 10 : (isTablet ? 16 : 12),
      ),
      child: ResponsiveContentFrame(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // صف التنقل العلوي الموحّد (رُجُوعٌ + العنوان + الرَّئِيسِيَّةُ)
            FaseehTopNavBar(
              titleAr: 'مَرْكَزُ الْقِيَاسِ وَالتَّقْوِيَةِ الذَّكِيُّ',
              accentColor: darkAccent,
              backgroundColor: Colors.transparent,
              onColoredBackground: true,
              showBackButton: true,
              showHomeButton: true,
              padding: const EdgeInsets.only(bottom: 8),
            ),

            // صف الصقر فصيح والوصف وشارة الوحدات
            Row(
              children: [
                Container(
                  width: isCompact ? 40 : (isTablet ? 56 : 46),
                  height: isCompact ? 40 : (isTablet ? 56 : 46),
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [AppSemanticColors.marigold, AppSemanticColors.apricot],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.18),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Container(
                      color: Colors.white,
                      child: Image.asset(
                        _headerFalconMood.assetPath,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: isCompact ? 8 : 12),
                Expanded(
                  child: Text(
                    'قِيَاسٌ بَعْدَ كُلِّ ٧ حُرُوفٍ • عِيَادَةُ تَقْوِيَةٍ • تَوْلِيدٌ لَانِهَائِيٌّ',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'NotoNaskhArabic',
                      fontSize: context.scaledFont(12.5, min: 10, max: 16),
                      fontWeight: FontWeight.w800,
                      color: Colors.white.withValues(alpha: 0.96),
                    ),
                  ),
                ),
                if (!isCompact) ...[
                  const SizedBox(width: 10),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: isTablet ? 14 : 11,
                      vertical: isTablet ? 7 : 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppSemanticColors.creamAmber,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppSemanticColors.goldenAmber,
                        width: 2,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: AppSemanticColors.amberMedium,
                          offset: Offset(0, 3),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.emoji_events_rounded,
                          color: AppSemanticColors.amberMedium,
                          size: 18,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${diag.unitResults.length}/4 وَحَدَاتٍ',
                          style: TextStyle(
                            fontFamily: 'NotoNaskhArabic',
                            fontSize:
                                context.scaledFont(13, min: 11.5, max: 15.5),
                            fontWeight: FontWeight.w900,
                            color: AppSemanticColors.amberDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // شريط التبويبات اللمسي ثلاثي الأبعاد
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildSegmentedTabs(BuildContext context, bool isCompact) {
    final tabs = const [
      (0, 'الْوَحَدَاتُ', Icons.verified_rounded, PlayfulPalette.ocean),
      (1, 'التَّقْوِيَةُ', Icons.healing_rounded, AppSemanticColors.orangeVivid),
      (2, 'لَانِهَائِيٌّ', Icons.all_inclusive_rounded, PlayfulPalette.grape),
    ];

    return Juicy3DCard(
      color: Colors.white,
      borderColor: AppSemanticColors.slateBorder,
      lipColor: AppSemanticColors.slateBorder,
      radius: 22,
      lipDepth: 4,
      padding: const EdgeInsets.all(5),
      child: Row(
        children: tabs.map((t) {
          final selected = _selectedTab == t.$1;
          final color = t.$4;
          return Expanded(
            child: Semantics(
              button: true,
              selected: selected,
              excludeSemantics: true,
              label: t.$2,
              child: GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _selectedTab = t.$1);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.symmetric(
                  horizontal: isCompact ? 4 : 10,
                  vertical: isCompact ? 9 : 12,
                ),
                decoration: BoxDecoration(
                  color: selected ? color : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: PlayfulPalette.darken(color, 0.18),
                            offset: const Offset(0, 3),
                            blurRadius: 0,
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      t.$3,
                      size: isCompact ? 16 : 20,
                      color: selected ? Colors.white : color,
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          t.$2,
                          maxLines: 1,
                          style: TextStyle(
                            fontFamily: 'NotoNaskhArabic',
                            fontSize:
                                context.scaledFont(14, min: 11.5, max: 17),
                            fontWeight: FontWeight.w900,
                            color: selected ? Colors.white : PlayfulPalette.ink,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ),
          );
        }).toList(),
      ),
    );
  }

}
