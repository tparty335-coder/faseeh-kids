import 'dart:math' as math;
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:faseeh_kids/core/router/app_router.dart';
import 'package:faseeh_kids/core/utils/responsive.dart';
import 'package:faseeh_kids/features/assessment/data/assessment_curriculum_data.dart';
import 'package:faseeh_kids/features/assessment/engine/arabic_question_engine.dart';
import 'package:faseeh_kids/features/assessment/logic/assessment_provider.dart';
import 'package:faseeh_kids/features/assessment/models/assessment_models.dart';
import 'package:faseeh_kids/features/assessment/widgets/playful_design_kit.dart';
import 'package:faseeh_kids/features/assessment/widgets/question_renderer_widgets.dart';
import 'package:faseeh_kids/services/audio_manager.dart';
import 'package:faseeh_kids/services/audio_service.dart';
import 'package:faseeh_kids/shared/widgets/faseeh_top_nav_bar.dart';
import 'package:faseeh_kids/core/theme/app_semantic_colors.dart';
part 'assessment_session_active_view.dart';
part 'assessment_session_report_view.dart';

/// شاشة تنفيذ جلسة الاختبار أو العيادة العلاجية أو التمارين اللانهائية
/// بتصميم قصصي حيوي عالمي المستوى (Duolingo ABC / Montessori) متجاوب من 320×533 حتى 960×1600
class AssessmentSessionScreen extends ConsumerStatefulWidget {
  final AssessmentSessionArgs args;

  const AssessmentSessionScreen({super.key, required this.args});

  @override
  ConsumerState<AssessmentSessionScreen> createState() =>
      _AssessmentSessionScreenState();
}

class _AssessmentSessionScreenState
    extends ConsumerState<AssessmentSessionScreen> {
  late List<GeneratedQuestion> _questions;
  late final ConfettiController _confettiController;
  int _currentIndex = 0;
  int _currentAttempts = 0;
  bool _currentHadWrong = false;
  bool _currentSolved = false;
  bool _showScaffoldHint = false;
  int _audioToken = 0;
  int _roundNumber = 1;
  int _starsEarned = 0;

  final List<QuestionAttemptRecord> _records = [];
  UnitAssessmentResult? _completedResult;

  void _applyState(VoidCallback fn) => setState(fn);

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(milliseconds: 900));
    _generateRound();
  }

  void _generateRound() {
    final engine = ArabicQuestionEngine.shared;
    final a = widget.args;

    switch (a.mode) {
      case AssessmentSessionMode.unitExam:
        _questions = engine.generateUnitExam(
          unitIndex: a.unitIndex ?? 1,
          questionCount: a.questionCount,
        );
        break;
      case AssessmentSessionMode.remedialClinic:
        _questions = engine.generateRemedialSession(
          weakLetters: a.targetLetters,
          weakDomains: a.targetDomains,
          questionCount: a.questionCount,
        );
        break;
      case AssessmentSessionMode.infinitePractice:
        _questions = engine.generateInfinitePractice(
          unitIndex: a.unitIndex,
          specificLetters: a.targetLetters.isEmpty ? null : a.targetLetters,
          domain: a.targetDomains.isEmpty ? null : a.targetDomains.first,
          exerciseType: a.specificExerciseType,
          count: a.questionCount,
          scaffolded: false,
        );
        break;
    }

    _currentIndex = 0;
    _currentAttempts = 0;
    _currentHadWrong = false;
    _currentSolved = false;
    _showScaffoldHint = a.mode == AssessmentSessionMode.remedialClinic;
    _starsEarned = 0;
    _records.clear();
    _completedResult = null;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _questions.isNotEmpty) {
        _playAudio(_questions.first.audioPath);
      }
    });
  }

  @override
  void dispose() {
    _audioToken++;
    _confettiController.dispose();
    AudioService.instance.stop();
    super.dispose();
  }

  String? _currentAudioKind; // 'prompt' | 'choice'

  Future<void> _playAudio(String? path) async {
    if (path == null || path.isEmpty) return;
    final tk = ++_audioToken;
    final currentPrompt = _currentIndex < _questions.length
        ? _questions[_currentIndex].audioPath
        : null;
    _currentAudioKind = (path == currentPrompt) ? 'prompt' : 'choice';
    try {
      await AudioService.instance.playExclusiveAndWait(
        path,
        channel: AudioChannel.voice,
      );
      if (mounted && tk == _audioToken) {
        _currentAudioKind = null;
      }
    } catch (_) {
      // Best-effort cleanup during stop/dispose.
    }
  }

  void _onAttempt({required bool isCorrect}) {
    _currentAttempts++;
    // إذا كان الطفل قد ضغط على خيار له ملف صوتي الآن، يَصطَفّ التقييم بعد انتهاء صوت الكلمة؛
    // أما إذا كان سؤال التوجيه القديم ما يزال يعمل بلا صوت خيار، فالتقييم يحل محله فوراً.
    final shouldInterruptPrompt =
        _currentAudioKind == 'prompt' && AudioService.instance.isForegroundBusy;
    if (isCorrect) {
      AudioManager.instance.playFeedback(
        'excellent',
        interruptCurrent: shouldInterruptPrompt,
      );
    } else {
      _currentHadWrong = true;
      AudioManager.instance.playFeedback(
        'try_again',
        interruptCurrent: shouldInterruptPrompt,
      );
      // في الجلسات العلاجية أو بعد أول خطأ، نُظهر التلميح التربوي تلقائياً لمساعدة الطفل
      if (mounted && !_showScaffoldHint) {
        setState(() => _showScaffoldHint = true);
      }
    }
  }

  void _onQuestionSolved() {
    if (_currentSolved) return;
    final q = _questions[_currentIndex];
    final firstTry = !_currentHadWrong;
    _records.add(
      QuestionAttemptRecord(
        letter: q.letter,
        domain: q.domain,
        exerciseType: q.type,
        isCorrectFirstTry: firstTry,
        attempts: _currentAttempts == 0 ? 1 : _currentAttempts,
      ),
    );
    _confettiController.play();
    setState(() {
      _currentSolved = true;
      _starsEarned += firstTry ? 2 : 1;
    });
  }

  void _goToNextQuestion() {
    HapticFeedback.lightImpact();
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _currentAttempts = 0;
        _currentHadWrong = false;
        _currentSolved = false;
        _showScaffoldHint =
            widget.args.mode == AssessmentSessionMode.remedialClinic;
      });
      _playAudio(_questions[_currentIndex].audioPath);
    } else {
      // إنهاء الجلسة وتسجيل التشخيص العلمي في Hive
      final result =
          ref.read(assessmentDiagnosticsProvider.notifier).recordSession(
                mode: widget.args.mode,
                records: _records,
                unitIndex: widget.args.unitIndex,
              );
      AudioManager.instance.playFeedback('champion');
      _confettiController.play();
      setState(() => _completedResult = result);
    }
  }

  void _startAnotherInfiniteRound() {
    HapticFeedback.mediumImpact();
    setState(() {
      _roundNumber++;
      _generateRound();
    });
  }

  void _launchAutoRemedial(UnitAssessmentResult res) {
    final weakDomains = res.weakDomains
        .map(SkillDomainMeta.fromId)
        .whereType<SkillDomain>()
        .toList();
    final weakLetters = res.weakLetters.isNotEmpty
        ? res.weakLetters
        : AssessmentCurriculumData.unitByIndex(res.unitIndex).letters;

    context.pushReplacement(
      AppRouter.assessmentSession,
      extra: AssessmentSessionArgs(
        mode: AssessmentSessionMode.remedialClinic,
        unitIndex: res.unitIndex,
        targetLetters: weakLetters,
        targetDomains: weakDomains,
        questionCount: 8,
        titleAr: 'خُطَّةُ التَّقْوِيَةِ الْعِلَاجِيَّةِ',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isRemedial = widget.args.mode == AssessmentSessionMode.remedialClinic;
    final isInfinite =
        widget.args.mode == AssessmentSessionMode.infinitePractice;
    final tint = _completedResult != null
        ? _completedResult!.masteryLevel.color
        : _questions[_currentIndex].accentColor;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: PlayfulPalette.skyMid,
        body: StorybookOasisBackground(
          tintAccent: tint,
          child: Stack(
            children: [
              SafeArea(
                child: _completedResult != null
                    ? _buildResultReport(context, _completedResult!)
                    : _buildActiveQuestionView(context, isRemedial, isInfinite),
              ),
              // قصاصات الاحتفال العلوية عند الإجابة الصحيحة أو إنهاء الجولة
              Align(
                alignment: Alignment.topCenter,
                child: IgnorePointer(
                  child: ConfettiWidget(
                    confettiController: _confettiController,
                    blastDirection: math.pi / 2,
                    blastDirectionality: BlastDirectionality.explosive,
                    emissionFrequency: 0.08,
                    numberOfParticles: 22,
                    maxBlastForce: 22,
                    minBlastForce: 8,
                    gravity: 0.25,
                    colors: const [
                      PlayfulPalette.sunny,
                      PlayfulPalette.emerald,
                      PlayfulPalette.ocean,
                      PlayfulPalette.grape,
                      PlayfulPalette.coral,
                      PlayfulPalette.berry,
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

}
