import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:faseeh_kids/core/theme/app_colors.dart';
import 'package:faseeh_kids/core/router/app_router.dart';
import 'package:faseeh_kids/core/services/analytics_service.dart';
import 'package:faseeh_kids/core/utils/age_group.dart';
import 'package:faseeh_kids/core/utils/app_error_reporter.dart';
import 'package:faseeh_kids/core/utils/responsive.dart';
import 'package:faseeh_kids/features/home/logic/home_provider.dart';
import 'package:faseeh_kids/features/onboarding/logic/placement_algorithm.dart';
import 'package:faseeh_kids/services/audio_service.dart';
import 'package:faseeh_kids/shared/widgets/faseeh_top_nav_bar.dart';
part 'placement_test_views.dart';

/// شاشة تحديد المستوى المتكيّفة حسب العمر:
/// - فئة 3–5 سنوات (ما قبل المدرسة): تتخطى الاختبار نهائياً وتدخل على حرف الألف مباشرة.
/// - فئة 6–8 سنوات (المرحلة الناشئة): اختبار صوتي بالكامل (اسمع واختر الحرف/الصوت/الصورة) دون اشتراط القراءة.
/// - فئة 9–10 سنوات (المرحلة المستقلة): اختبار قرائي متدرج.
class PlacementTestScreen extends ConsumerStatefulWidget {
  final AgeGroup ageGroup;
  final int avatarIndex;
  final String childName;

  const PlacementTestScreen({
    super.key,
    required this.ageGroup,
    required this.avatarIndex,
    required this.childName,
  });

  @override
  ConsumerState<PlacementTestScreen> createState() => _PlacementTestScreenState();
}

class _PlacementTestScreenState extends ConsumerState<PlacementTestScreen> {
  int _currentQuestion = 0;
  final List<bool> _answers = [];
  bool _showResult = false;
  PlacementResult? _result;
  int _audioToken = 0;
  bool _isPlayingAudio = false;

  bool get _isAudioFirstMode => widget.ageGroup == AgeGroup.emerging6to8;

  List<_PlacementQuestion> get _activeQuestions =>
      _isAudioFirstMode ? _audioQuestions : _readingQuestions;

  // ── 1) أسئلة فئة 6–8 سنوات (صوتية 100% — اسمع الصوت واختر الحرف أو الحركة أو الصورة) ──
  static const List<_PlacementQuestion> _audioQuestions = [
    _PlacementQuestion(
      prompt: 'اسْمَعْ وَاخْتَرِ الْحَرْفَ',
      audioPath: 'audio/letters/core/alif_name.mp3',
      options: ['أ', 'ب', 'ت', 'ث'],
      correctIndex: 0,
      difficulty: 1,
    ),
    _PlacementQuestion(
      prompt: 'اسْمَعْ وَاخْتَرِ الْحَرْفَ',
      audioPath: 'audio/letters/core/baa_name.mp3',
      options: ['ج', 'ب', 'ن', 'ي'],
      correctIndex: 1,
      difficulty: 1,
    ),
    _PlacementQuestion(
      prompt: 'اسْمَعْ وَاخْتَرِ الشَّكْلَ الصَّحِيحَ',
      audioPath: 'audio/letters/core/seen_name.mp3',
      options: ['شـ', 'سـ', 'صـ', 'ضـ'],
      correctIndex: 1,
      difficulty: 2,
    ),
    _PlacementQuestion(
      prompt: 'اسْمَعْ وَاخْتَرِ الْحَرْفَ',
      audioPath: 'audio/letters/core/jeem_name.mp3',
      options: ['ـحـ', 'ـخـ', 'ـجـ', 'ـعـ'],
      correctIndex: 2,
      difficulty: 2,
    ),
    _PlacementQuestion(
      prompt: 'اسْمَعِ الْكَلِمَةَ وَاخْتَرِ الصُّورَةَ',
      audioPath: 'audio/words_game/alif_word_lion.mp3',
      options: ['🦁', '🐰', '🐪', '🐘'],
      correctIndex: 0,
      difficulty: 2,
      isEmojiOptions: true,
    ),
    _PlacementQuestion(
      prompt: 'اسْمَعِ الصَّوْتَ وَاخْتَرْهُ',
      audioPath: 'audio/letters/short_vowels/baa_fatha.mp3',
      options: ['بِ', 'بَ', 'بُ', 'بْ'],
      correctIndex: 1,
      difficulty: 3,
    ),
    _PlacementQuestion(
      prompt: 'اسْمَعِ الصَّوْتَ وَاخْتَرْهُ',
      audioPath: 'audio/letters/short_vowels/kaaf_damma.mp3',
      options: ['كَ', 'كِ', 'كُ', 'كْ'],
      correctIndex: 2,
      difficulty: 3,
    ),
    _PlacementQuestion(
      prompt: 'اسْمَعِ الصَّوْتَ وَاخْتَرْهُ',
      audioPath: 'audio/letters/short_vowels/jeem_kasra.mp3',
      options: ['جَ', 'جُ', 'جِ', 'جْ'],
      correctIndex: 2,
      difficulty: 3,
    ),
    _PlacementQuestion(
      prompt: 'اسْمَعْ صَوْتَ الْمَدِّ وَاخْتَرْهُ',
      audioPath: 'audio/letters/long_vowels/baa_madd_alif.mp3',
      options: ['بَا', 'بُو', 'بِي', 'بَ'],
      correctIndex: 0,
      difficulty: 4,
    ),
    _PlacementQuestion(
      prompt: 'اسْمَعْ صَوْتَ الْمَدِّ وَاخْتَرْهُ',
      audioPath: 'audio/letters/long_vowels/meem_waw.mp3',
      options: ['مَا', 'مُو', 'مِي', 'مُ'],
      correctIndex: 1,
      difficulty: 4,
    ),
  ];

  // ── 2) أسئلة فئة 9–10 سنوات (مقروءة بالكامل لقياس الطلاقة القرائية والإملائية) ──
  static const List<_PlacementQuestion> _readingQuestions = [
    _PlacementQuestion(
      prompt: 'أين حرف الألف؟',
      options: ['أ', 'ب', 'ت', 'ث'],
      correctIndex: 0,
      difficulty: 1,
    ),
    _PlacementQuestion(
      prompt: 'أين حرف الباء؟',
      options: ['ج', 'ب', 'ن', 'ي'],
      correctIndex: 1,
      difficulty: 1,
    ),
    _PlacementQuestion(
      prompt: 'ما هذا الحرف: سـ ؟',
      options: ['شين', 'سين', 'صاد', 'ضاد'],
      correctIndex: 1,
      difficulty: 2,
    ),
    _PlacementQuestion(
      prompt: 'أي كلمة تبدأ بحرف الميم؟',
      options: ['نحلة', 'موز', 'ليمون', 'كلب'],
      correctIndex: 1,
      difficulty: 2,
    ),
    _PlacementQuestion(
      prompt: 'ما هو صوت الحرف بَ ؟',
      options: ['تاء', 'باء بفتحة', 'نون', 'لام'],
      correctIndex: 1,
      difficulty: 3,
    ),
    _PlacementQuestion(
      prompt: 'كم حرفاً في كلمة "بَيْت"؟',
      options: ['٢', '٣', '٤', '٥'],
      correctIndex: 1,
      difficulty: 3,
    ),
    _PlacementQuestion(
      prompt: 'أي حرف فيه نقطة واحدة تحته؟',
      options: ['ت', 'ث', 'ب', 'ن'],
      correctIndex: 2,
      difficulty: 2,
    ),
    _PlacementQuestion(
      prompt: 'ما الحركة في "كُ"؟',
      options: ['فتحة', 'كسرة', 'ضمة', 'سكون'],
      correctIndex: 2,
      difficulty: 4,
    ),
    _PlacementQuestion(
      prompt: 'أي كلمة فيها مد بالألف؟',
      options: ['كتب', 'باب', 'من', 'هل'],
      correctIndex: 1,
      difficulty: 4,
    ),
    _PlacementQuestion(
      prompt: 'ما هو الحرف الأخير في "كتاب"؟',
      options: ['ت', 'ا', 'ك', 'ب'],
      correctIndex: 3,
      difficulty: 3,
    ),
  ];

  @override
  void initState() {
    super.initState();
    if (widget.ageGroup == AgeGroup.preschool3to5) {
      // حماية إضافية في حال الوصول المباشر للمسار: توجيه فوري للألف دون اختبار
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref.read(unlockedUnitsProvider.notifier).unlockUpTo(0);
        context.go(
          AppRouter.homeMap,
          extra: {
            'ageGroup': widget.ageGroup,
            'avatarIndex': widget.avatarIndex,
            'name': widget.childName,
            'startingUnit': 'unit_01_alif',
            'isNewProfile': true,
          },
        );
      });
      return;
    }

    if (_isAudioFirstMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _playCurrentQuestionAudio();
      });
    }
  }

  @override
  void dispose() {
    _audioToken++;
    AudioService.instance.stop();
    super.dispose();
  }

  Future<void> _playCurrentQuestionAudio() async {
    if (!_isAudioFirstMode || _showResult) return;
    final path = _activeQuestions[_currentQuestion].audioPath;
    if (path == null || path.isEmpty) return;

    final tk = ++_audioToken;
    if (mounted) setState(() => _isPlayingAudio = true);
    try {
      await AudioService.instance.playExclusiveAndWait(
        path,
        channel: AudioChannel.voice,
      );
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'placement_audio');
    } finally {
      if (mounted && tk == _audioToken) {
        setState(() => _isPlayingAudio = false);
      }
    }
  }

  void _answer(int selectedIndex) {
    HapticFeedback.selectionClick();
    final questions = _activeQuestions;
    final question = questions[_currentQuestion];
    final correct = selectedIndex == question.correctIndex;
    _answers.add(correct);

    if (_currentQuestion < questions.length - 1) {
      setState(() => _currentQuestion++);
      if (_isAudioFirstMode) {
        _playCurrentQuestionAudio();
      }
    } else {
      _audioToken++;
      AudioService.instance.stop();
      final result = PlacementAlgorithm.calculate(
        answers: _answers,
        ageGroup: widget.ageGroup,
      );
      setState(() {
        _showResult = true;
        _result = result;
        _isPlayingAudio = false;
      });
      AudioService.instance.playExclusive(
        'audio/feedback/wonderful.mp3',
        channel: AudioChannel.voice,
      );
    }
  }

  void _finishTest() {
    _audioToken++;
    AudioService.instance.stop();
    final unit = _result?.startingUnit ?? 'unit_01_alif';
    final match = RegExp(r'unit_(\d+)').firstMatch(unit);
    final unitIdx = match != null ? (int.tryParse(match.group(1)!) ?? 1) - 1 : 0;
    ref.read(unlockedUnitsProvider.notifier).unlockUpTo(unitIdx.clamp(0, 27));
    AnalyticsService.log(
      AnalyticsEvent.placementDone,
      params: {'unit': unit},
    );

    context.go(
      AppRouter.homeMap,
      extra: {
        'ageGroup': widget.ageGroup,
        'avatarIndex': widget.avatarIndex,
        'name': widget.childName,
        'startingUnit': unit,
        'isNewProfile': true,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.ageGroup == AgeGroup.preschool3to5) {
      return const Scaffold(
        backgroundColor: AppColors.backgroundDay,
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_showResult && _result != null) {
      return _buildResultScreen();
    }
    return _buildQuestionScreen();
  }

  Widget _buildQuestionScreen() {
    final questions = _activeQuestions;
    final question = questions[_currentQuestion];
    final progress = (_currentQuestion + 1) / questions.length;
    final isCompact = context.isUltraCompact || context.isShortScreen;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.backgroundDay,
        body: SafeArea(
          child: ResponsiveContentFrame(
            maxWidth: 620,
            padding: EdgeInsets.symmetric(horizontal: isCompact ? 16 : 24),
            child: Column(
              children: [
                const SizedBox(height: 8),
                FaseehTopNavBar(
                  titleAr: 'تَحْدِيدُ الْمُسْتَوَى (${_currentQuestion + 1}/${questions.length})',
                  emoji: _isAudioFirstMode ? '🔊' : '🧭',
                  accentColor: AppColors.primaryDay,
                  onColoredBackground: false,
                  showHomeButton: false,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  onBack: () {
                    _audioToken++;
                    AudioService.instance.stop();
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go(AppRouter.nameInput);
                    }
                  },
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 10,
                    backgroundColor: AppColors.disabledDay,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.primaryDay,
                    ),
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.symmetric(vertical: isCompact ? 16 : 28),
                    child: _isAudioFirstMode
                        ? _buildAudioFirstBody(question, isCompact)
                        : _buildReadingBody(question, isCompact),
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

class _PlacementQuestion {
  final String prompt;
  final String? audioPath;
  final List<String> options;
  final int correctIndex;
  final int difficulty;
  final bool isEmojiOptions;

  const _PlacementQuestion({
    required this.prompt,
    this.audioPath,
    required this.options,
    required this.correctIndex,
    required this.difficulty,
    this.isEmojiOptions = false,
  });
}
