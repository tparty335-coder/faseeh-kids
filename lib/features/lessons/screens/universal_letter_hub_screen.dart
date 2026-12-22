import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:faseeh_kids/core/router/app_router.dart';
import 'package:faseeh_kids/features/lessons/data/all_letter_manifests.dart';
import 'package:faseeh_kids/features/lessons/data/arabic_letters_data.dart';
import 'package:faseeh_kids/features/lessons/logic/lesson_provider.dart';
import 'package:faseeh_kids/features/lessons/screens/lesson_sequence_screen.dart';
import 'package:faseeh_kids/features/lessons/screens/universal/letter_lesson_shell_screen.dart';
import 'package:faseeh_kids/services/audio_manager.dart';
import 'package:faseeh_kids/services/audio_registry.dart';
import 'package:faseeh_kids/services/audio_service.dart';
import 'package:faseeh_kids/shared/widgets/faseeh_top_nav_bar.dart';
import 'package:faseeh_kids/core/services/pronunciation_coach_service.dart';
import 'package:faseeh_kids/features/lessons/widgets/pronunciation_coach_sheet.dart';
import 'package:faseeh_kids/features/lessons/screens/universal/widgets/universal_letter_hub_parts.dart';
import 'package:faseeh_kids/core/theme/app_semantic_colors.dart';
part 'universal_letter_hub_views.dart';

/// بوابة وحدة الحرف — تصميم تعليمي عالمي متجاوب لجميع الحروف الـ 28
/// يجمع بين هوية الحرف اللونية، والنطق التفاعلي للحرف وحركاته القصيرة،
/// وخريطة المحطات السبع الفعلية، وأزرار فعل لمسية عالية التباين (WCAG AA+).
class UniversalLetterHubScreen extends ConsumerStatefulWidget {
  final String? letterChar;
  const UniversalLetterHubScreen({super.key, this.letterChar});

  @override
  ConsumerState<UniversalLetterHubScreen> createState() =>
      _UniversalLetterHubScreenState();
}

class _UniversalLetterHubScreenState
    extends ConsumerState<UniversalLetterHubScreen> {
  String? _activeAudioTag; // 'sound', 'name', 'fatha', 'damma', 'kasra'
  int _audioToken = 0;
  Timer? _initTimer;

  static const Map<String, String> _definiteNames = {
    'أ': 'الْأَلِفِ',
    'ب': 'الْبَاءِ',
    'ت': 'التَّاءِ',
    'ث': 'الثَّاءِ',
    'ج': 'الْجِيمِ',
    'ح': 'الْحَاءِ',
    'خ': 'الْخَاءِ',
    'د': 'الدَّالِ',
    'ذ': 'الذَّالِ',
    'ر': 'الرَّاءِ',
    'ز': 'الزَّايِ',
    'س': 'السِّينِ',
    'ش': 'الشِّينِ',
    'ص': 'الصَّادِ',
    'ض': 'الضَّادِ',
    'ط': 'الطَّاءِ',
    'ظ': 'الظَّاءِ',
    'ع': 'الْعَيْنِ',
    'غ': 'الْغَيْنِ',
    'ف': 'الْفَاءِ',
    'ق': 'الْقَافِ',
    'ك': 'الْكَافِ',
    'ل': 'اللَّامِ',
    'م': 'الْمِيمِ',
    'ن': 'النُّونِ',
    'ه': 'الْهَاءِ',
    'هـ': 'الْهَاءِ',
    'و': 'الْوَاوِ',
    'ي': 'الْيَاءِ',
  };

  static const List<String> _ordinalUnits = [
    'الْأُولَى',
    'الثَّانِيَةُ',
    'الثَّالِثَةُ',
    'الرَّابِعَةُ',
    'الْخَامِسَةُ',
    'السَّادِسَةُ',
    'السَّابِعَةُ',
    'الثَّامِنَةُ',
    'التَّاسِعَةُ',
    'الْعَاشِرَةُ',
    'الْحَادِيَةَ عَشْرَةَ',
    'الثَّانِيَةَ عَشْرَةَ',
    'الثَّالِثَةَ عَشْرَةَ',
    'الرَّابِعَةَ عَشْرَةَ',
    'الْخَامِسَةَ عَشْرَةَ',
    'السَّادِسَةَ عَشْرَةَ',
    'السَّابِعَةَ عَشْرَةَ',
    'الثَّامِنَةَ عَشْرَةَ',
    'التَّاسِعَةَ عَشْرَةَ',
    'الْعِشْرُونَ',
    'الْحَادِيَةُ وَالْعِشْرُونَ',
    'الثَّانِيَةُ وَالْعِشْرُونَ',
    'الثَّالِثَةُ وَالْعِشْرُونَ',
    'الرَّابِعَةُ وَالْعِشْرُونَ',
    'الْخَامِسَةُ وَالْعِشْرُونَ',
    'السَّادِسَةُ وَالْعِشْرُونَ',
    'السَّابِعَةُ وَالْعِشْرُونَ',
    'الثَّامِنَةُ وَالْعِشْرُونَ',
  ];

  static const List<LetterHubStationMeta> _stations = [
    LetterHubStationMeta(0, 'الْأَهْدَافُ', Icons.flag_rounded, AppSemanticColors.pumpkinOrange),
    LetterHubStationMeta(1, 'الْقِصَّةُ', Icons.auto_stories_rounded, AppSemanticColors.plumPurple),
    LetterHubStationMeta(2, 'الْأَصْوَاتُ', Icons.record_voice_over_rounded, AppSemanticColors.burntOrange),
    LetterHubStationMeta(3, 'الْمُدُودُ', Icons.text_fields_rounded, AppSemanticColors.blueDeep),
    LetterHubStationMeta(4, 'الْكِتَابَةُ', Icons.edit_rounded, AppSemanticColors.cyanDeep),
    LetterHubStationMeta(5, 'الْكَلِمَاتُ', Icons.menu_book_rounded, AppSemanticColors.forestGreen),
    LetterHubStationMeta(6, 'الْأَلْعَابُ', Icons.sports_esports_rounded, AppSemanticColors.berryPink),
  ];

  static String _safeDecode(String input) {
    try {
      return Uri.decodeComponent(input);
    } catch (_) {
      return input;
    }
  }

  static String _toArabicDigits(int value) {
    const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return value
        .toString()
        .split('')
        .map((c) => digits[int.tryParse(c) ?? 0])
        .join();
  }

  static Color _resolveAccentColor(String char) {
    final manifest = findManifestForLetter(char);
    if (manifest != null) return _ensureAccessibleAccent(manifest.topBarColor);
    if (char == 'أ') return const Color(0xFFC64718);
    if (char == 'ب') return AppSemanticColors.royalPurple;
    return AppSemanticColors.blueDeep;
  }

  /// يضمن تبايناً عالياً (WCAG AA+) للنص الأبيض فوق لون الحرف
  /// مع تحويل الأصفر الفاقع (مثل حرف الميم) إلى كهرماني دافئ غني بدلاً من الزيتوني الباهت
  static Color _ensureAccessibleAccent(Color raw) {
    final hsl = HSLColor.fromColor(raw);
    if (hsl.hue >= 36 && hsl.hue <= 64 && hsl.lightness > 0.42) {
      return AppSemanticColors.amberDeep; // Rich warm amber (WCAG AA+ with white)
    }
    if (hsl.lightness > 0.42) {
      return hsl.withLightness(0.36).toColor();
    }
    return raw;
  }

  static Color _darken(Color c, [double amount = 0.14]) {
    final hsl = HSLColor.fromColor(c);
    return hsl
        .withLightness((hsl.lightness - amount).clamp(0.0, 1.0))
        .toColor();
  }

  static String _resolveMascotEmoji(String char) {
    final manifest = findManifestForLetter(char);
    if (manifest != null) return manifest.mascotEmoji;
    if (char == 'أ') return '🦁';
    if (char == 'ب') return '🦆';
    return '⭐';
  }

  static List<LetterHubVowelPreview> _vowelsForLetter(String char) {
    final isAlif = char == 'أ';
    final isHaa = char == 'ه' || char == 'هـ';
    return [
      LetterHubVowelPreview(
        variant: 'fatha',
        display: isAlif ? 'أَ' : (isHaa ? 'هَـ' : '$charَ'),
        label: 'فَتْحَة',
        color: AppSemanticColors.burntOrange,
      ),
      LetterHubVowelPreview(
        variant: 'damma',
        display: isAlif ? 'أُ' : (isHaa ? 'هُـ' : '$charُ'),
        label: 'ضَمَّة',
        color: AppSemanticColors.blueDeep,
      ),
      LetterHubVowelPreview(
        variant: 'kasra',
        display: isAlif ? 'إِ' : (isHaa ? 'هِـ' : '$charِ'),
        label: 'كَسْرَة',
        color: AppSemanticColors.forestGreen,
      ),
    ];
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.letterChar != null) {
        final raw = widget.letterChar!;
        final decoded = _safeDecode(raw);
        final matches = arabicLetters
            .where((l) => l.letter == decoded || l.letter == raw);
        if (matches.isNotEmpty) {
          ref.read(currentLessonProvider.notifier).setLetter(matches.first);
        }
      }
      _initTimer?.cancel();
      _initTimer = Timer(const Duration(milliseconds: 300), () {
        if (mounted) {
          _playVariant('sound');
        }
      });
    });
  }

  @override
  void dispose() {
    _audioToken++;
    _initTimer?.cancel();
    try {
      AudioService.instance.stop();
    } catch (_) {
      // Best-effort cleanup during stop/dispose.
    }
    super.dispose();
  }

  ArabicLetter? _resolveLetter(ArabicLetter? providerLetter) {
    if (widget.letterChar != null && widget.letterChar!.isNotEmpty) {
      final raw = widget.letterChar!;
      final decoded = _safeDecode(raw);
      for (final l in arabicLetters) {
        if (l.letter == decoded ||
            l.letter == raw ||
            (decoded == 'هـ' && l.letter == 'ه')) {
          return l;
        }
      }
    }
    return providerLetter;
  }

  Future<void> _playVariant(String variant) async {
    final letter = _resolveLetter(ref.read(currentLessonProvider).letter);
    final char = letter?.letter ?? _safeDecode(widget.letterChar ?? 'ب');
    if (!mounted) return;

    final tk = ++_audioToken;
    setState(() => _activeAudioTag = variant);
    final key = AudioRegistry.letterKeyFromChar(char);

    try {
      HapticFeedback.selectionClick();
      await AudioManager.instance.playLetterAudio(
        key,
        variant,
        interruptCurrent: true,
        waitForCompletion: true,
      );
    } catch (e) {
      debugPrint('Hub audio [$variant] error: $e');
    } finally {
      if (mounted && tk == _audioToken) {
        setState(() => _activeAudioTag = null);
      }
    }
  }

  void _openPronunciationCoach(ArabicLetter letter, Color accent) {
    HapticFeedback.selectionClick();
    PronunciationCoachSheet.show(
      context,
      displayTarget: letter.letter == 'ه' ? 'هـ' : letter.letter,
      targetText: letter.sound,
      targetKind: PronunciationTargetKind.letter,
      accentColor: accent,
      onPlayHumanReference: () => _playVariant('sound'),
    );
  }

  void _openLessonAt(String letterChar, int stationIndex) {
    HapticFeedback.mediumImpact();
    _audioToken++;
    try {
      AudioService.instance.stop();
    } catch (_) {
      // Best-effort cleanup during stop/dispose.
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _buildLessonDestination(letterChar, stationIndex),
      ),
    );
  }

  Widget _buildLessonDestination(String char, int stationIndex) {
    // جميع الحروف الـ 28 (أ ← ي) تعمل الآن على محرك واحد موحّد بالكامل!
    final manifest = findManifestForLetter(char);
    if (manifest != null) {
      return LetterLessonShellScreen(
        manifest: manifest,
        initialStationIndex: stationIndex,
      );
    }
    return const LessonSequenceScreen();
  }

  @override
  Widget build(BuildContext context) {
    final lessonState = ref.watch(currentLessonProvider);
    final letter = _resolveLetter(lessonState.letter);

    if (letter == null) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                const FaseehTopNavBar(
                  titleAr: 'خَطَأٌ',
                  emoji: '⚠️',
                  onColoredBackground: false,
                ),
                const Expanded(
                  child: Center(
                    child: Text(
                      'لَمْ يَتِمَّ اخْتِيَارُ حَرْفٍ',
                      style: TextStyle(fontFamily: 'NotoNaskhArabic', fontSize: 18),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final size = MediaQuery.sizeOf(context);
    final isTablet = size.shortestSide >= 600;
    final isWide = size.width >= 600;

    final accent = _resolveAccentColor(letter.letter);
    final accentDark = _darken(accent, 0.14);
    final accentSoft = Color.lerp(Colors.white, accent, 0.10)!;
    final definiteName = _definiteNames[letter.letter] ?? 'الْ${letter.name}';
    final fullTitle = 'حَرْفُ $definiteName';

    final letterOrder =
        (arabicLetters.indexWhere((l) => l.letter == letter.letter) + 1)
            .clamp(1, arabicLetters.length);
    final unitOrdinal = _ordinalUnits[(letterOrder - 1).clamp(0, _ordinalUnits.length - 1)];
    final mascotEmoji = _resolveMascotEmoji(letter.letter);
    final vowels = _vowelsForLetter(letter.letter);

    final bgTop = Color.lerp(const Color(0xFFFFFDF8), accent, 0.05)!;
    final bgMid = const Color(0xFFFFFBF2);
    final bgBot = Color.lerp(const Color(0xFFFFF3E0), accent, 0.09)!;

    final router = GoRouter.maybeOf(context);
    final canPop = router?.canPop() ?? Navigator.of(context).canPop();

    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (router != null) {
          router.go(AppRouter.homeMap);
        } else {
          Navigator.of(context).maybePop();
        }
      },
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [bgTop, bgMid, bgBot],
              ),
            ),
            child: Stack(
              children: [
                // خلفية زخرفية ناعمة تعطي عمقاً دون تشتيت الطفل
                IgnorePointer(
                  child: Stack(
                    children: [
                      Positioned(
                        top: -70,
                        left: -60,
                        child: Container(
                          width: isTablet ? 280 : 180,
                          height: isTablet ? 280 : 180,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: accent.withValues(alpha: 0.07),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 110,
                        right: -80,
                        child: Container(
                          width: isTablet ? 320 : 210,
                          height: isTablet ? 320 : 210,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppSemanticColors.goldWarm.withValues(alpha: 0.09),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // المحتوى الرئيسي المتجاوب
                SafeArea(
                  child: Column(
                    children: [
                      // ─── 1. الشريط العلوي الواضح وعالي التباين ───
                      _buildTopBar(
                        context: context,
                        accent: accent,
                        unitLabel: 'الْوَحْدَةُ $unitOrdinal',
                        letterOrder: letterOrder,
                        totalLetters: arabicLetters.length,
                        isTablet: isTablet,
                      ),

                      // ─── 2. المساحة المركزية التعليمية (بطاقة الحرف + المحطات) ───
                      Expanded(
                        child: Center(
                          child: SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            padding: EdgeInsets.symmetric(
                              horizontal: isTablet ? 28 : 16,
                              vertical: isTablet ? 12 : 8,
                            ),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: isTablet ? 700 : 500,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _buildHeroCard(
                                    letter: letter,
                                    fullTitle: fullTitle,
                                    definiteName: definiteName,
                                    mascotEmoji: mascotEmoji,
                                    vowels: vowels,
                                    accent: accent,
                                    accentDark: accentDark,
                                    accentSoft: accentSoft,
                                    isTablet: isTablet,
                                  ),
                                  SizedBox(height: isTablet ? 26 : 14),
                                  _buildStationsSection(
                                    letterChar: letter.letter,
                                    accent: accent,
                                    isTablet: isTablet,
                                  ),
                                  SizedBox(height: isTablet ? 28 : 16),
                                  _buildActionButtons(
                                    letter: letter,
                                    definiteName: definiteName,
                                    accent: accent,
                                    accentDark: accentDark,
                                    isTablet: isTablet,
                                    isWide: isWide,
                                  ),
                                  SizedBox(height: isTablet ? 24 : 12),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar({
    required BuildContext context,
    required Color accent,
    required String unitLabel,
    required int letterOrder,
    required int totalLetters,
    required bool isTablet,
  }) {
    final screenW = MediaQuery.sizeOf(context).width;
    final showOrderBadge = screenW >= 460;

    return FaseehTopNavBar(
      accentColor: accent,
      onColoredBackground: false,
      showBackButton: true,
      showHomeButton: true,
      maxContentWidth: isTablet ? 820 : null,
      padding: EdgeInsets.fromLTRB(
        isTablet ? 20 : (screenW < 360 ? 8 : 12),
        isTablet ? 12 : 8,
        isTablet ? 20 : (screenW < 360 ? 8 : 12),
        6,
      ),
      centerWidget: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isTablet ? 16 : 10,
          vertical: isTablet ? 10 : 7,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: accent.withValues(alpha: 0.30),
            width: 1.8,
          ),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: 0.10),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.auto_awesome_rounded,
              color: AppSemanticColors.pumpkinOrange,
              size: isTablet ? 20 : 16,
            ),
            const SizedBox(width: 5),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  showOrderBadge
                      ? '$unitLabel  •  ${_toArabicDigits(_stations.length)} مَحَطَّاتٍ'
                      : '$unitLabel (${_toArabicDigits(letterOrder)}/${_toArabicDigits(totalLetters)})',
                  maxLines: 1,
                  style: TextStyle(
                    fontFamily: 'NotoNaskhArabic',
                    fontSize: isTablet ? 16 : 13,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF263238),
                  ),
                ),
              ),
            ),
            if (showOrderBadge) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '${_toArabicDigits(letterOrder)} / ${_toArabicDigits(totalLetters)}',
                  style: TextStyle(
                    fontFamily: 'NotoNaskhArabic',
                    fontSize: isTablet ? 14 : 12,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

}
